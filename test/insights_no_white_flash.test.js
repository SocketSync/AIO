/**
 * AIO-311: Fix Insights route blank/white flash & preserve persistent shell/nav
 * Regression test verifying both Web (summary.html + theme-manager.js + finwise-theme.css)
 * and Flutter (MainNavigationShell IndexedStack + theme-matched ColoredBox) prevent white flashes.
 */
'use strict';

const fs = require('fs');
const path = require('path');
const assert = require('assert');

const ROOT = path.resolve(__dirname, '..');
const summaryHtml = fs.readFileSync(path.join(ROOT, 'summary.html'), 'utf8');
const themeCss = fs.readFileSync(path.join(ROOT, 'css', 'finwise-theme.css'), 'utf8');
const shellDart = fs.readFileSync(path.join(ROOT, 'lib', 'screens', 'main_navigation_shell.dart'), 'utf8');
const themeDart = fs.readFileSync(path.join(ROOT, 'lib', 'theme', 'app_theme.dart'), 'utf8');

// Web: theme-manager.js & theme CSS loaded before body paint
assert(summaryHtml.includes('theme-manager.js'), 'summary.html must preload theme-manager.js in <head>');
assert(summaryHtml.includes('css/finwise-theme.css'), 'summary.html must include finwise-theme.css');
assert(/html\.dark\b/.test(themeCss), 'finwise-theme.css must style html.dark root canvas to prevent white flash');

// Flutter: MainNavigationShell preserves tabs in IndexedStack inside theme-matched ColoredBox
assert(shellDart.includes('IndexedStack('), 'MainNavigationShell must preserve primary tabs in IndexedStack');
assert(shellDart.includes('ColoredBox(\n        color: scaffoldBg,') || shellDart.includes('ColoredBox(\r\n        color: scaffoldBg,'), 'MainNavigationShell must paint scaffoldBg behind IndexedStack');
assert(themeDart.includes('scaffoldBackgroundColor: darkCanvas'), 'AppTheme.darkTheme must bind darkCanvas to scaffoldBackgroundColor');

console.log('AIO-311 Insights anti-white-flash and persistent shell tests passed!');