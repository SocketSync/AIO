'use strict';

const HTML_ESCAPE_MAP = {
  '&': '&amp;',
  '<': '&lt;',
  '>': '&gt;',
  '"': '&quot;',
  "'": '&#39;',
  '`': '&#96;',
};

const DANGEROUS_SCHEME_REGEX = /^(javascript|vbscript|data\s*:\s*text\/html|data\s*:\s*application\/xhtml)/i;
const INLINE_EVENT_REGEX = /\bon[a-z]+\s*=/gi;

/**
 * Escapes HTML special characters to neutralize reflected and stored XSS (AIO-247).
 *
 * @param {unknown} input Raw user-controlled value
 * @returns {string} HTML-safe escaped string
 */
function escapeHtml(input) {
  if (input == null) return '';
  return String(input).replace(/[&<>"'`]/g, (ch) => HTML_ESCAPE_MAP[ch]);
}

/**
 * Validates and normalizes a URL string, blocking dangerous executable schemes
 * such as `javascript:`, `vbscript:`, and `data:text/html` (AIO-247).
 *
 * @param {unknown} rawUrl Candidate URL string
 * @returns {string} Safe URL string or empty string when blocked
 */
function sanitizeUrl(rawUrl) {
  if (typeof rawUrl !== 'string') return '';
  // Strip ASCII control chars & whitespace before scheme inspection to defeat obfuscation
  const stripped = rawUrl.replace(/[\u0000-\u001F\u007F\s]+/g, '').trim();
  if (!stripped) return '';
  if (DANGEROUS_SCHEME_REGEX.test(stripped)) return '';
  const trimmed = rawUrl.trim();
  if (/^(https?:\/\/|\/|\.\/|\.\.\/|#)/i.test(trimmed)) {
    return trimmed;
  }
  return '';
}

/**
 * Recursively strips inline event handlers and escapes string values inside
 * nested objects/arrays without mutating numeric, boolean, or null values.
 *
 * @param {unknown} value Arbitrary JSON payload
 * @param {number} [maxDepth=8] Recursion guard against cyclic/deep payloads
 * @returns {unknown} Sanitized copy
 */
function sanitizePayloadObject(value, maxDepth = 8) {
  if (maxDepth <= 0 || value == null) return value;
  if (typeof value === 'string') {
    return escapeHtml(value.replace(INLINE_EVENT_REGEX, ''));
  }
  if (Array.isArray(value)) {
    return value.map((item) => sanitizePayloadObject(item, maxDepth - 1));
  }
  if (typeof value === 'object') {
    const out = {};
    for (const [k, v] of Object.entries(value)) {
      const safeKey = escapeHtml(k);
      out[safeKey] = sanitizePayloadObject(v, maxDepth - 1);
    }
    return out;
  }
  return value;
}

module.exports = {
  escapeHtml,
  sanitizeUrl,
  sanitizePayloadObject,
};
