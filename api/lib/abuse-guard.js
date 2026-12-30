'use strict';

/**
 * Extracts a normalized client IP address from reverse-proxy headers (AIO-249).
 *
 * @param {Object} req Incoming HTTP request
 * @returns {string} Client IP identifier or `'unknown'`
 */
function extractClientIp(req) {
  const headers = (req && req.headers) || {};
  const forwarded = headers['x-forwarded-for'] || headers['X-Forwarded-For'];
  if (typeof forwarded === 'string' && forwarded.trim()) {
    return forwarded.split(',')[0].trim();
  }
  const realIp = headers['x-real-ip'] || headers['X-Real-IP'];
  if (typeof realIp === 'string' && realIp.trim()) {
    return realIp.trim();
  }
  return (req && req.socket && req.socket.remoteAddress) || 'unknown';
}

/**
 * Rejects oversized JSON/text payloads before expensive upstream AI processing.
 *
 * @param {unknown} payload Request body payload
 * @param {number} [maxBytes=1048576] Maximum serialized UTF-8 byte size
 * @returns {{ allowed: boolean, status?: number, byteLength: number, message?: string }}
 */
function enforcePayloadSizeLimit(payload, maxBytes = 1024 * 1024) {
  let serialized = '';
  if (typeof payload === 'string') {
    serialized = payload;
  } else if (payload !== undefined && payload !== null) {
    serialized = JSON.stringify(payload);
  }
  const byteLength = Buffer.byteLength(serialized, 'utf8');
  if (byteLength > maxBytes) {
    return {
      allowed: false,
      status: 413,
      byteLength,
      message: `Payload too large (${byteLength} bytes; max ${maxBytes} bytes).`,
    };
  }
  return { allowed: true, byteLength };
}

/**
 * Creates an in-memory sliding-window request rate limiter keyed by client IP.
 *
 * @param {Object} [options]
 * @param {number} [options.maxRequests=20] Maximum requests allowed per window
 * @param {number} [options.windowMs=60000] Sliding window duration in ms
 * @param {number} [options.maxClients=500] Bounded key map size to prevent OOM
 * @param {() => number} [options.now] Clock function for deterministic tests
 */
function createSlidingWindowLimiter({
  maxRequests = 20,
  windowMs = 60 * 1000,
  maxClients = 500,
  now = () => Date.now(),
} = {}) {
  const buckets = new Map();

  function pruneOld(key, ts) {
    const timestamps = buckets.get(key) || [];
    const cutoff = ts - windowMs;
    const active = timestamps.filter((t) => t > cutoff);
    if (active.length === 0) {
      buckets.delete(key);
    } else {
      buckets.set(key, active);
    }
    return active;
  }

  return {
    check(clientKey) {
      const key = String(clientKey || 'unknown').slice(0, 128);
      const ts = now();
      const active = pruneOld(key, ts);

      if (active.length >= maxRequests) {
        const oldestActive = active[0];
        const retryAfterSeconds = Math.max(1, Math.ceil((oldestActive + windowMs - ts) / 1000));
        return {
          allowed: false,
          status: 429,
          remaining: 0,
          retryAfterSeconds,
        };
      }

      if (!buckets.has(key) && buckets.size >= maxClients) {
        const firstKey = buckets.keys().next().value;
        if (firstKey !== undefined) buckets.delete(firstKey);
      }
      active.push(ts);
      buckets.set(key, active);

      return {
        allowed: true,
        status: 200,
        remaining: Math.max(0, maxRequests - active.length),
        retryAfterSeconds: 0,
      };
    },
    reset() {
      buckets.clear();
    },
    size() {
      return buckets.size;
    },
  };
}

module.exports = {
  extractClientIp,
  enforcePayloadSizeLimit,
  createSlidingWindowLimiter,
};
