/**
 * AIO-313: Separate Quick AI Assistant (global OCR/logging) and multilingual Ask FinWise Assistant
 * Regression test ensuring Quick AI Assistant remains strictly global OCR/logging while
 * Ask FinWise Assistant stays dedicated to multilingual conversational insights (/api/ai-chat).
 */
'use strict';

const fs = require('fs');
const path = require('path');
const assert = require('assert');

const ROOT = path.resolve(__dirname, '..');
const dashboardHtml = fs.readFileSync(path.join(ROOT, 'dashboard.html'), 'utf8');
const summaryHtml = fs.readFileSync(path.join(ROOT, 'summary.html'), 'utf8');
const hubEngineJs = fs.readFileSync(path.join(ROOT, 'hub-insights-engine.js'), 'utf8');
const shellDart = fs.readFileSync(path.join(ROOT, 'lib', 'screens', 'main_navigation_shell.dart'), 'utf8');

// Global Quick AI Assistant FAB & OCR/logging modal
assert(dashboardHtml.includes('id="aiAssistantFAB"'), 'dashboard.html must provide global Quick AI Assistant FAB');
assert(dashboardHtml.includes('Quick AI Assistant'), 'dashboard.html must preserve Quick AI Assistant modal');
assert(summaryHtml.includes('id="hubAiFAB"') && summaryHtml.includes('openQuickAiGlobal()'), 'summary.html floating FAB must open global Quick AI Assistant');
assert(shellDart.includes("const Key('quick_ai_fab')") && shellDart.includes('Quick AI Assistant'), 'Flutter shell must provide global Quick AI Assistant FAB');

// Dedicated multilingual Ask FinWise Assistant strictly inside Insights
assert(summaryHtml.includes('Ask FinWise Assistant'), 'summary.html Insights tab must render dedicated Ask FinWise Assistant');
assert(hubEngineJs.includes('/api/ai-chat'), 'hub-insights-engine.js must wire Ask FinWise Assistant to /api/ai-chat');

console.log('AIO-313 Quick AI vs Ask FinWise separation regression tests passed!');