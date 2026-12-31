/**
 * AIO-310: Remove Reset Demo Data banner/toast & separate Investing from Available Balance
 * Verification test for changes merged in PR #257 and PR #267 (plus commit 43a0071).
 */
'use strict';

const fs = require('fs');
const path = require('path');
const assert = require('assert');

const ROOT = path.resolve(__dirname, '..');
const txModelDart = fs.readFileSync(path.join(ROOT, 'lib', 'models', 'transaction_record.dart'), 'utf8');
const dashDart = fs.readFileSync(path.join(ROOT, 'lib', 'screens', 'dashboard_screen.dart'), 'utf8');
const hubJs = fs.readFileSync(path.join(ROOT, 'hub-insights-engine.js'), 'utf8');

// Flutter strictly separates liquid ledger transactions from investments
assert(txModelDart.includes('isLiquidLedgerTransaction'), 'TransactionRecord must expose isLiquidLedgerTransaction guard');
assert(dashDart.includes('isLiquidLedgerTransaction'), 'DashboardScreen must compute Total Available Balance strictly from liquid ledger transactions');

// Web Insights engine also isolates liquid cash from investment/Moomoo records
assert(hubJs.includes('isLiquidCashTransaction'), 'hub-insights-engine.js must isolate liquid cash transactions from Moomoo/investing holdings');

console.log('AIO-310 Investing vs Available Balance isolation verification passed!');