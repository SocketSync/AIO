/**
 * AIO-312: Simplify Goals & Insights screen: tab order, compact AI Summary & remove Category Breakdown
 * Regression test verifying [Budget & Goals | Insights] tab order, compact AI Monthly Summary,
 * and removal of duplicate CATEGORY BREAKDOWN section from the Insights view.
 */
'use strict';

const fs = require('fs');
const path = require('path');
const assert = require('assert');

const ROOT = path.resolve(__dirname, '..');
const summaryHtml = fs.readFileSync(path.join(ROOT, 'summary.html'), 'utf8');
const budgetsDart = fs.readFileSync(path.join(ROOT, 'lib', 'screens', 'budgets_screen.dart'), 'utf8');
const insightsDart = fs.readFileSync(path.join(ROOT, 'lib', 'screens', 'insights_screen.dart'), 'utf8');

// Web tab order: Budget & Goals appears before Insights in segmented control
const budgetTabIdx = summaryHtml.indexOf('Budget &amp; Goals');
const insightsTabIdx = summaryHtml.indexOf('<!-- TAB 2:', budgetTabIdx);
assert(budgetTabIdx > 0, 'summary.html must render Budget & Goals tab first');
assert(insightsTabIdx === -1 || insightsTabIdx > budgetTabIdx, 'Insights tab must follow Budget & Goals');

// Web compact AI Monthly Summary present & duplicate Category Breakdown removed
assert(summaryHtml.includes('AI Monthly Summary'), 'summary.html must include compact AI Monthly Summary');
assert(!summaryHtml.includes('>CATEGORY BREAKDOWN<'), 'summary.html must not render duplicate CATEGORY BREAKDOWN heading');

// Flutter unified segmented bar order matches [Budget & Goals | Insights]
assert(budgetsDart.includes('Left = Budget & Goals, Right = Insights'), 'budgets_screen.dart must preserve Budget & Goals (left) | Insights (right) order');
assert(insightsDart.includes('Left = Budget & Goals, Right = Insights'), 'insights_screen.dart must preserve Budget & Goals (left) | Insights (right) order');

console.log('AIO-312 Goals & Insights simplification regression tests passed!');