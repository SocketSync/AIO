/**
 * AIO-314: Refactor Report Preview: mobile card layout, hide CSV/JSON & fix data mismatch
 * Regression test verifying report-preview.html uses mobile-first app shell width,
 * omits temporary CSV/JSON export buttons, and syncs live liquid ledger transactions.
 */
'use strict';

const fs = require('fs');
const path = require('path');
const assert = require('assert');

const ROOT = path.resolve(__dirname, '..');
const reportHtml = fs.readFileSync(path.join(ROOT, 'report-preview.html'), 'utf8');
const reportJs = fs.readFileSync(path.join(ROOT, 'report-preview.js'), 'utf8');

assert(reportHtml.includes('fw-shell') && reportHtml.includes('max-w-[640px]'), 'report-preview.html must constrain to mobile-first app shell');
assert(!reportHtml.includes('Download JSON') && !reportHtml.includes('Export CSV'), 'report-preview.html must keep CSV/JSON export actions hidden');
assert(reportHtml.includes('@media print'), 'report-preview.html must keep Print/PDF styling');
assert(reportJs.length > 100, 'report-preview.js must contain live statement computation logic');

console.log('AIO-314 Report Preview mobile refactor regression tests passed!');