'use strict';

/**
 * Standardized JSON error envelope helper for Vercel Serverless endpoints
 * under `api/` so client callers receive consistent schema fields across
 * every route (AIO-208).
 *
 * Schema: `{ success: false, code, message, retryable, [details] }`
 */
function buildErrorEnvelope(code, message, options = {}) {
  const payload = {
    success: false,
    code: String(code || 'INTERNAL_ERROR'),
    message: String(message || 'An unexpected server error occurred.'),
    retryable: Boolean(options.retryable),
  };

  if (options.retryAfterSeconds != null && Number.isFinite(Number(options.retryAfterSeconds))) {
    payload.retryAfterSeconds = Math.max(1, Math.round(Number(options.retryAfterSeconds)));
  }
  if (options.details && typeof options.details === 'object') {
    payload.details = options.details;
  }

  return payload;
}

/**
 * Sends a standardized JSON error HTTP response without exposing raw stack
 * traces or environment credentials.
 */
function sendApiError(res, statusCode, code, message, options = {}) {
  const status = Number.isInteger(statusCode) ? statusCode : 500;
  const retryable =
    typeof options.retryable === 'boolean'
      ? options.retryable
      : status === 429 || status >= 500;

  if (res && typeof res.setHeader === 'function') {
    res.setHeader('Content-Type', 'application/json');
    if (options.retryAfterSeconds != null) {
      res.setHeader('Retry-After', String(options.retryAfterSeconds));
    }
  }

  const envelope = buildErrorEnvelope(code, message, { ...options, retryable });
  return res.status(status).json(envelope);
}

module.exports = {
  buildErrorEnvelope,
  sendApiError,
};
