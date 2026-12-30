# AIO-247: Web XSS Protection Review Report

## 1. Scope
Audited the FinWise Web Portal templates (`dashboard.html`, `transactions.html`, `insights.html`, `profile.html`, `login.html`, `summary.html`, and `public/` mirrors), shared JS modules (`account-picker.js`, `category-picker.js`, `split-bill.js`, `global-feedback.js`), and serverless API handlers (`api/scan-receipt.js`, `api/ai-chat.js`, `api/ai-purchase-insights.js`).

## 2. Existing Protections Observed
- **Template escaping:** Transaction rows and Smart Receipt AI banner filenames call `escapeHtml(...)` prior to `innerHTML` interpolation (e.g., `dashboard.html` receipt scanning banner).
- **API input sanitization:** `api/scan-receipt.js` strips `<` and `>` across merchant, category, account, and item strings via `sanitizeText(...)`.
- **MIME whitelist:** `api/scan-receipt.js` explicitly rejects `text/html` and non-image/non-PDF receipt payloads with HTTP `400`.
- **Prompt context isolation:** `api/ai-chat.js` strips internal `[[fw_acc:...]]` control tags and truncates history messages to 2,000 characters.

## 3. Hardening Delivered (`api/lib/xss-sanitizer.js`)
- **`escapeHtml(input)`**: Escapes `&`, `<`, `>`, `"`, `'`, and `` ` `` consistently across server and Node tests.
- **`sanitizeUrl(rawUrl)`**: Strips control characters and embedded whitespace before matching dangerous schemes (`javascript:`, `vbscript:`, `data:text/html`, `data:application/xhtml`), allowing only safe `http://`, `https://`, relative, or fragment URLs.
- **`sanitizePayloadObject(value, maxDepth)`**: Recursively strips inline `on*=` event handlers and escapes string values/keys inside nested JSON payloads with a recursion depth guard (`maxDepth = 8`).

## 4. Verification
- Automated Node suite: `test/web_xss_protection_test.js` covering `<script>` injection, `onerror=`/`onclick=` handler stripping, obfuscated `java\tscript:` URIs, `data:text/html`, safe HTTPS/relative URLs, and nested JSON payloads.
- Recommendation: Add a `Content-Security-Policy` response header in `vercel.json` restricting `script-src` and `object-src 'none'` after auditing inline event attributes in HTML templates.
