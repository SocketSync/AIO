/**
 * AIO-307: Home Dashboard cleanup: 3 Core Modules & deduplicate Quick Services
 * Verification test for changes merged in PR #257 and PR #267 (plus commit cc50855).
 */
'use strict';

const fs = require('fs');
const path = require('path');
const assert = require('assert');

const ROOT = path.resolve(__dirname, '..');
const dashDart = fs.readFileSync(path.join(ROOT, 'lib', 'screens', 'dashboard_screen.dart'), 'utf8');
const dashHtml = fs.readFileSync(path.join(ROOT, 'dashboard.html'), 'utf8');

// Flutter Home Quick Services enforces balanced 3-module layout
assert(dashDart.includes('3 Core Modules'), 'dashboard_screen.dart must label Quick Services as 3 Core Modules');
assert(dashDart.includes("title: 'Card Wallet'"), 'dashboard_screen.dart must include Card Wallet in Quick Services');
assert(dashDart.includes("title: 'Simulator'"), 'dashboard_screen.dart must include Simulator in Quick Services');
assert(dashDart.includes("title: 'Investing'"), 'dashboard_screen.dart must include Investing in Quick Services');
assert(!dashDart.includes('5 Core Modules'), 'dashboard_screen.dart must not retain legacy 5 Core Modules count');

// Web Home Quick Services also deduplicated
assert(!dashHtml.includes('5 Core Modules'), 'dashboard.html must not retain legacy 5 Core Modules count');

console.log('AIO-307 Home Dashboard 3 Core Modules cleanup verification passed!');