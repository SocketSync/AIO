const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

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
  res.setHeader('Access-Control-Allow-Origin', '*');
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
  isPlainObject,
  measureJsonBytes,
  enforceBodySize,
  enforceMethod,
  validateNonEmptyString,
  validateArrayField
};
