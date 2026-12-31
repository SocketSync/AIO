const crypto = require('crypto');
const { extractClientIp } = require('./lib/abuse-guard');

const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const EXACT_ALLOWED_ORIGINS = new Set([
  'https://www.finwise-app.xyz',
  'https://finwise-app.xyz',
]);
const ALLOWED_ORIGIN_PATTERNS = [
  /^https:\/\/[a-z0-9-]+(?:\.[a-z0-9-]+)*\.vercel\.app$/i,
  /^http:\/\/(?:localhost|127\.0\.0\.1)(?::\d{1,5})?$/i,
];
const JWT_LIKE_REGEX = /^[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+$/;

const verifiedTokenCache = new Map();
const TOKEN_CACHE_MAX = 500;
const TOKEN_VALID_TTL_MS = 5 * 60 * 1000;
const TOKEN_INVALID_TTL_MS = 60 * 1000;

function _clearAuthCache() {
  verifiedTokenCache.clear();
}

function getSupabasePublicConfig() {
  let url = String(process.env.SUPABASE_URL || '').trim().replace(/\/+$/, '');
  let anonKey = String(process.env.SUPABASE_ANON_KEY || '').trim();
  if (!url || !anonKey) {
    try {
      const cfg = require('./config');
      let out = null;
      cfg(
        { method: 'GET', headers: {} },
        { status: () => ({ json: (b) => { out = b; } }), setHeader: () => {}, end: () => {} }
      );
      if (!url && out && out.supabaseUrl) url = String(out.supabaseUrl).trim().replace(/\/+$/, '');
      if (!anonKey && out && out.supabaseAnonKey) anonKey = String(out.supabaseAnonKey).trim();
    } catch (_) {}
  }
  return { url, anonKey };
}

function setTokenCache(key, entry) {
  if (verifiedTokenCache.size >= TOKEN_CACHE_MAX) {
    const oldest = verifiedTokenCache.keys().next().value;
    if (oldest !== undefined) verifiedTokenCache.delete(oldest);
  }
  verifiedTokenCache.set(key, entry);
}

function isAllowedOrigin(origin) {
  const clean = String(origin || '').trim();
  if (!clean) return false;
  if (EXACT_ALLOWED_ORIGINS.has(clean)) return true;
  return ALLOWED_ORIGIN_PATTERNS.some((re) => re.test(clean));
}

function hasBearerJwt(req) {
  const headers = (req && req.headers) || {};
  const raw = String(headers.authorization || headers.Authorization || '').trim();
  if (!raw.toLowerCase().startsWith('bearer ')) return false;
  const token = raw.slice(7).trim();
  return JWT_LIKE_REGEX.test(token);
}

function extractBearerJwt(req) {
  const headers = (req && req.headers) || {};
  const raw = String(headers.authorization || headers.Authorization || '').trim();
  if (!raw.toLowerCase().startsWith('bearer ')) return '';
  const token = raw.slice(7).trim();
  return JWT_LIKE_REGEX.test(token) ? token : '';
}

/**
 * Verifies a Supabase Bearer JWT against `/auth/v1/user` with a short bounded
 * SHA-256 cache. Fails closed (returns `{ verified: false, userId: null }`)
 * whenever the token is missing, forged, expired, or verification fails.
 */
async function verifySupabaseBearer(req) {
  const token = extractBearerJwt(req);
  if (!token) return { verified: false, userId: null };

  const key = crypto.createHash('sha256').update(token).digest('hex');
  const cached = verifiedTokenCache.get(key);
  if (cached) {
    if (Date.now() < cached.expiresAt) {
      return { verified: cached.verified, userId: cached.userId };
    }
    verifiedTokenCache.delete(key);
  }

  const { url, anonKey } = getSupabasePublicConfig();
  if (!url || !anonKey) return { verified: false, userId: null };

  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 2500);
  try {
    const res = await fetch(`${url}/auth/v1/user`, {
      method: 'GET',
      headers: {
        apikey: anonKey,
        Authorization: `Bearer ${token}`,
      },
      signal: controller.signal,
    });
    if (res && res.ok) {
      const data = await res.json();
      const userId = data && typeof data.id === 'string' && data.id.trim() ? data.id.trim() : null;
      if (userId) {
        setTokenCache(key, {
          verified: true,
          userId,
          expiresAt: Date.now() + TOKEN_VALID_TTL_MS,
        });
        return { verified: true, userId };
      }
    }
    if (res && (res.status === 401 || res.status === 403)) {
      setTokenCache(key, {
        verified: false,
        userId: null,
        expiresAt: Date.now() + TOKEN_INVALID_TTL_MS,
      });
    }
    return { verified: false, userId: null };
  } catch (_) {
    return { verified: false, userId: null };
  } finally {
    clearTimeout(timer);
  }
}

function constantTimeEquals(a, b) {
  const bufA = Buffer.from(String(a || ''), 'utf8');
  const bufB = Buffer.from(String(b || ''), 'utf8');
  if (bufA.length !== bufB.length) return false;
  return crypto.timingSafeEqual(bufA, bufB);
}

function enforceRateLimit(
  req,
  res,
  { authLimiter, anonLimiter, endpointName = 'api', verifiedUserId = null } = {}
) {
  const isVerified = typeof verifiedUserId === 'string' && verifiedUserId.trim().length > 0;
  const limiter = isVerified ? authLimiter : anonLimiter;
  if (!limiter || typeof limiter.check !== 'function') return true;
  const clientKey = isVerified ? verifiedUserId.trim() : extractClientIp(req);
  const tier = isVerified ? 'auth' : 'anon';
  const result = limiter.check(`${endpointName}:${tier}:${clientKey}`);
  if (!result.allowed) {
    res.setHeader('Retry-After', String(result.retryAfterSeconds || 10));
    res.status(429).json({
      success: false,
      code: 'RATE_LIMITED',
      retryAfterSeconds: result.retryAfterSeconds || 10,
      message: 'Too many requests. Please wait a moment and try again.',
    });
    return false;
  }
  return true;
}

async function enforceVerifiedRateLimit(
  req,
  res,
  { authLimiter, anonLimiter, endpointName = 'api' } = {}
) {
  const auth = await verifySupabaseBearer(req);
  if (process.env.FINWISE_STRICT_AUTH === '1' && !auth.verified) {
    res.status(401).json({
      success: false,
      code: 'AUTH_REQUIRED',
      message: 'Authentication required.',
    });
    return false;
  }
  return enforceRateLimit(req, res, {
    authLimiter,
    anonLimiter,
    endpointName,
    verifiedUserId: auth.verified ? auth.userId : null,
  });
}

function isPlainObject(value) {
  return value !== null && typeof value === 'object' && !Array.isArray(value);
}

function measureJsonBytes(value) {
  try {
    return Buffer.byteLength(JSON.stringify(value ?? {}), 'utf8');
  } catch (_) {
    return Number.POSITIVE_INFINITY;
  }
}

function enforceBodySize(body, maxBytes) {
  const bytes = measureJsonBytes(body);
  if (!Number.isFinite(bytes) || bytes > maxBytes) {
    return {
      ok: false,
      status: 413,
      code: 'PAYLOAD_TOO_LARGE',
      message: `Request body exceeds maximum allowed size (${maxBytes} bytes).`
    };
  }
  return { ok: true, bytes };
}

function enforceMethod(req, res, allowedMethods = ['GET']) {
  res.setHeader('Content-Type', 'application/json');
  const headers = (req && req.headers) || {};
  const origin = String(headers.origin || headers.Origin || '').trim();
  if (origin) {
    res.setHeader(
      'Access-Control-Allow-Origin',
      isAllowedOrigin(origin) ? origin : 'https://www.finwise-app.xyz'
    );
    res.setHeader('Vary', 'Origin');
  } else {
    // Native iOS/Android clients and server-to-server calls send no Origin header
    res.setHeader('Access-Control-Allow-Origin', '*');
  }
  res.setHeader('Access-Control-Allow-Methods', [...allowedMethods, 'OPTIONS'].join(', '));
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');

  if (req.method === 'OPTIONS') {
    res.status(200).end();
    return false;
  }
  if (req.method && !allowedMethods.includes(req.method)) {
    res.status(405).json({
      success: false,
      code: 'METHOD_NOT_ALLOWED',
      message: `Method ${req.method} not allowed. Allowed: ${allowedMethods.join(', ')}.`
    });
    return false;
  }
  return true;
}

function validateNonEmptyString(value, field, { maxLen = 200, pattern = null } = {}) {
  if (typeof value !== 'string') {
    return { ok: false, message: `Field "${field}" must be a non-empty string.` };
  }
  const trimmed = value.trim();
  if (!trimmed) {
    return { ok: false, message: `Field "${field}" is required.` };
  }
  if (trimmed.length > maxLen) {
    return { ok: false, message: `Field "${field}" exceeds maximum length of ${maxLen}.` };
  }
  if (pattern && !pattern.test(trimmed)) {
    return { ok: false, message: `Field "${field}" has an invalid format.` };
  }
  return { ok: true, value: trimmed };
}

function validateArrayField(value, field, { maxItems = 100, required = false } = {}) {
  if (value === undefined || value === null) {
    if (required) {
      return { ok: false, message: `Field "${field}" must be a non-empty array.` };
    }
    return { ok: true, value: [] };
  }
  if (!Array.isArray(value)) {
    return { ok: false, message: `Field "${field}" must be an array.` };
  }
  if (required && value.length === 0) {
    return { ok: false, message: `Field "${field}" must contain at least one item.` };
  }
  if (value.length > maxItems) {
    return { ok: false, message: `Field "${field}" exceeds maximum of ${maxItems} items.` };
  }
  return { ok: true, value };
}

module.exports = {
  EMAIL_REGEX,
  isAllowedOrigin,
  hasBearerJwt,
  verifySupabaseBearer,
  constantTimeEquals,
  enforceRateLimit,
  enforceVerifiedRateLimit,
  _clearAuthCache,
  isPlainObject,
  measureJsonBytes,
  enforceBodySize,
  enforceMethod,
  validateNonEmptyString,
  validateArrayField
};
