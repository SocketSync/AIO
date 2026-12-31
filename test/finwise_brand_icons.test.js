/**
 * AIO-316: Restore FinWise brand logo/favicon across Web, PWA, Android & iOS launcher icons
 * Regression test verifying real FinWise icon assets exist and web/index.html + web/manifest.json
 * point to cache-busted FinWise icons with valid PNG signatures.
 */
'use strict';

const fs = require('fs');
const path = require('path');
const assert = require('assert');

const ROOT = path.resolve(__dirname, '..');
const webIndex = fs.readFileSync(path.join(ROOT, 'web', 'index.html'), 'utf8');
const webManifest = JSON.parse(fs.readFileSync(path.join(ROOT, 'web', 'manifest.json'), 'utf8'));

assert(webIndex.includes('favicon.png?v=2'), 'web/index.html must reference cache-busted favicon.png?v=2');
assert(webIndex.includes('icons/Icon-192.png?v=2'), 'web/index.html must reference apple-touch-icon Icon-192.png?v=2');
assert.strictEqual(webManifest.name, 'FinWise');
assert(Array.isArray(webManifest.icons) && webManifest.icons.length >= 4, 'web/manifest.json must declare 4 PWA icons');

const PNG_SIG = Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]);
const requiredPngs = [
  'web/favicon.png',
  'web/icons/Icon-192.png',
  'web/icons/Icon-512.png',
  'web/icons/Icon-maskable-192.png',
  'web/icons/Icon-maskable-512.png'
];
for (const rel of requiredPngs) {
  const buf = fs.readFileSync(path.join(ROOT, rel));
  assert(buf.length > 500, `${rel} must be a non-empty brand asset`);
  assert(buf.subarray(0, 8).equals(PNG_SIG), `${rel} must be a valid PNG image`);
}

console.log('AIO-316 FinWise brand favicon & PWA icon regression tests passed!');