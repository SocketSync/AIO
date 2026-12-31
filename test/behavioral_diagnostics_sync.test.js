/**
 * AIO-297: Sync Insights Behavioral Diagnostic cards with live monthly ledger data
 * Verifies hub-insights-engine.js and summary.html Behavioral Diagnostic cards
 * compute spending habits, recurring/cash buffers, category caps, and savings goals
 * strictly from live monthly ledger state with zero hardcoded placeholders.
 */
'use strict';

const fs = require('fs');
const path = require('path');
const vm = require('vm');
const assert = require('assert');

const ROOT = path.resolve(__dirname, '..');
const ENGINE_PATH = path.join(ROOT, 'hub-insights-engine.js');
const SUMMARY_HTML_PATH = path.join(ROOT, 'summary.html');

const engineSource = fs.readFileSync(ENGINE_PATH, 'utf8');
const summaryHtml = fs.readFileSync(SUMMARY_HTML_PATH, 'utf8');

function createMockElement(id) {
  const classes = new Set();
  const attrs = {};
  return {
    id,
    textContent: '',
    innerHTML: '',
    className: '',
    style: {},
    classList: {
      add: (...cls) => cls.forEach((c) => classes.add(c)),
      remove: (...cls) => cls.forEach((c) => classes.delete(c)),
      contains: (c) => classes.has(c),
      toggle: (c, force) => {
        if (force === true) {
          classes.add(c);
          return true;
        }
        if (force === false) {
          classes.delete(c);
          return false;
        }
        if (classes.has(c)) {
          classes.delete(c);
          return false;
        }
        classes.add(c);
        return true;
      }
    },
    setAttribute: (k, v) => {
      attrs[k] = String(v);
    },
    getAttribute: (k) => attrs[k] ?? null,
    getBoundingClientRect: () => ({ left: 0, top: 0, width: 100, height: 20 })
  };
}

function createHubSandbox() {
  const elements = {};
  const ids = [
    'habitBadge',
    'habitDescription',
    'habitFooterLabel',
    'habitActionBtn',
    'recurringBadge',
    'recurringDescription',
    'recurringAmount',
    'optimizationBadge',
    'optimizationDescription',
    'optimizationGoalName',
    'optimizationProgressLabel',
    'optimizationProgressBar',
    'optimizationProgressTrack',
    'optimizationNoGoalCta',
    'hubToastBanner',
    'hubToastText',
    'forecastDateRange',
    'forecastSurplusValue',
    'forecastConfidencePill',
    'forecastMonthLabels',
    'forecastSelectedReadout',
    'forecastAccessibleSummary',
    'forecastSvgChart'
  ];
  for (const id of ids) {
    elements[id] = createMockElement(id);
  }

  const store = new Map();
  const localStorage = {
    getItem: (k) => (store.has(k) ? store.get(k) : null),
    setItem: (k, v) => store.set(k, String(v)),
    removeItem: (k) => store.delete(k),
    clear: () => store.clear()
  };

  const document = {
    getElementById: (id) => elements[id] || null,
    querySelectorAll: () => []
  };

  const sandbox = {
    window: null,
    document,
    localStorage,
    Intl,
    Date,
    Math,
    Number,
    String,
    Array,
    Object,
    Set,
    Map,
    JSON,
    Boolean,
    parseFloat,
    parseInt,
    setTimeout: () => 0,
    clearTimeout: () => {},
    setInterval: () => 0,
    clearInterval: () => {},
    AbortController: function AbortController() {
      this.signal = {};
      this.abort = () => {};
    },
    fetch: async () => ({
      ok: true,
      status: 200,
      json: async () => ({
        success: true,
        narrative: { headline: 'Summary', summary: 'Live summary', actionTip: '' }
      })
    }),
    console
  };
  sandbox.window = sandbox;

  vm.runInNewContext(engineSource, sandbox, { filename: 'hub-insights-engine.js' });
  return {
    hub: sandbox.FinWiseHubInsights,
    elements,
    localStorage
  };
}

function runTests() {
  // 1. Static HTML & JS integrity: required diagnostic hooks exist and zero hardcoded placeholders
  const requiredDomIds = [
    'habitBadge',
    'habitDescription',
    'habitFooterLabel',
    'habitActionBtn',
    'recurringBadge',
    'recurringDescription',
    'recurringAmount',
    'optimizationBadge',
    'optimizationDescription',
    'optimizationGoalName',
    'optimizationProgressLabel',
    'optimizationProgressBar',
    'optimizationProgressTrack',
    'optimizationNoGoalCta'
  ];
  for (const id of requiredDomIds) {
    assert(
      summaryHtml.includes(`id="${id}"`),
      `summary.html must contain diagnostic element id="${id}"`
    );
  }
  assert(!/RM\s*2,880/.test(summaryHtml), 'summary.html must not contain hardcoded RM 2,880 placeholder');
  assert(!/RM\s*4,500/.test(summaryHtml), 'summary.html must not contain hardcoded RM 4,500 placeholder');
  assert(!/RM\s*2,880/.test(engineSource), 'hub-insights-engine.js must not contain hardcoded RM 2,880 placeholder');
  assert(!/RM\s*4,500/.test(engineSource), 'hub-insights-engine.js must not contain hardcoded RM 4,500 placeholder');

  // 2. Live monthly ledger sync: top category, recurring bill (with [[fw_acc:...]] sanitized),
  //    investment exclusion, and active savings goal progress
  {
    const { hub, elements, localStorage } = createHubSandbox();
    const transactions = [
      {
        id: 'tx_inc',
        type: 'income',
        amount: 4000,
        category: 'Salary',
        description: 'Monthly Salary',
        date: '2026-11-01',
        account_type: 'Bank'
      },
      {
        id: 'tx_food',
        type: 'expense',
        amount: 300,
        category: 'Food & Dining',
        description: 'Nasi Lemak & Kopi [[fw_acc:{"id":"acc_cash","name":"Cash","type":"Cash"}]]',
        date: '2026-11-08',
        account_type: 'Cash'
      },
      {
        id: 'tx_bill',
        type: 'expense',
        amount: 100,
        category: 'Bills & Utilities',
        description: 'Unifi Broadband Bill [[fw_acc:{"id":"acc_mbb","name":"Maybank","type":"Bank"}]]',
        date: '2026-11-10',
        account_type: 'Bank'
      },
      {
        id: 'tx_invest',
        type: 'expense',
        amount: 9500,
        category: 'Investments',
        description: 'Moomoo NVDA Purchase',
        date: '2026-11-12',
        account_type: 'Investment',
        is_investment: true
      }
    ];
    const goals = [
      {
        id: 'g_emergency',
        goal_name: 'Emergency Fund',
        current_saved_amount: 1500,
        target_amount: 5000
      }
    ];

    hub.configure({
      getTransactions: () => transactions,
      getGoals: () => goals,
      getCurrency: () => 'RM',
      getMonthlyBudget: () => 2500,
      getSelectedMonth: () => '2026-11'
    });
    hub.renderAll();

    // Food & Dining = 300 / (300 + 100) = 75% (Investment 9500 excluded!)
    assert.strictEqual(elements.habitBadge.textContent, '75% of Spend');
    assert(
      elements.habitDescription.textContent.includes('Food & Dining') &&
      elements.habitDescription.textContent.includes('RM 300.00'),
      `Expected Food & Dining RM 300.00 in habitDescription, got: ${elements.habitDescription.textContent}`
    );
    assert.strictEqual(elements.habitFooterLabel.textContent, 'Top Category · Food & Dining');
    assert.strictEqual(elements.habitActionBtn.textContent, 'Set Category Cap');

    // Apply category cap persists in localStorage and toggles label to "✓ Cap Applied"
    hub.applyCategoryCap();
    assert.strictEqual(elements.habitActionBtn.textContent, '✓ Cap Applied');
    assert(
      localStorage.getItem('finwise_category_cap_food___dining') !== null,
      'Category cap key must be saved in localStorage'
    );
    // Second toggle clears cap cleanly
    hub.applyCategoryCap();
    assert.strictEqual(elements.habitActionBtn.textContent, 'Set Category Cap');
    assert.strictEqual(localStorage.getItem('finwise_category_cap_food___dining'), null);

    // Recurring expense detected & raw [[fw_acc:...]] metadata stripped
    assert.strictEqual(elements.recurringBadge.textContent, 'Detected');
    assert(
      elements.recurringDescription.textContent.includes('Unifi Broadband Bill'),
      'Recurring card must surface real recurring bill from monthly ledger'
    );
    assert(
      !elements.recurringDescription.textContent.includes('[[fw_acc:'),
      'Recurring card must strip [[fw_acc:...]] metadata tags'
    );
    assert.strictEqual(elements.recurringAmount.textContent, 'RM 100.00');

    // Savings goal progress reflects live 1500 / 5000 = 30%
    assert.strictEqual(elements.optimizationBadge.textContent, '30% Funded');
    assert(
      elements.optimizationDescription.textContent.includes('Emergency Fund') &&
      elements.optimizationDescription.textContent.includes('RM 3,500.00'),
      `Expected remaining RM 3,500.00 for Emergency Fund, got: ${elements.optimizationDescription.textContent}`
    );
    assert.strictEqual(elements.optimizationProgressBar.style.width, '30%');
    assert.strictEqual(elements.optimizationNoGoalCta.classList.contains('hidden'), true);
  }

  // 3. Empty-state live sync: 0 expenses & 0 goals show honest zero states
  {
    const { hub, elements } = createHubSandbox();
    hub.configure({
      getTransactions: () => [
        {
          id: 'tx_open',
          type: 'income',
          amount: 5230,
          category: 'Salary',
          description: 'Opening Balance',
          date: '2026-12-01',
          account_type: 'Cash'
        }
      ],
      getGoals: () => [],
      getCurrency: () => 'RM',
      getMonthlyBudget: () => 2000,
      getSelectedMonth: () => '2026-12'
    });
    hub.renderAll();

    assert.strictEqual(elements.habitBadge.textContent, 'Healthy Start');
    assert.strictEqual(elements.recurringBadge.textContent, 'Healthy');
    assert.strictEqual(elements.recurringAmount.textContent, 'RM 5,230.00');
    assert.strictEqual(elements.optimizationBadge.textContent, '0 Goals');
    assert.strictEqual(elements.optimizationProgressBar.style.width, '0%');
    assert.strictEqual(elements.optimizationProgressTrack.classList.contains('hidden'), true);
    assert.strictEqual(elements.optimizationNoGoalCta.classList.contains('hidden'), false);
  }

  console.log('AIO-297 Behavioral Diagnostics sync tests passed!');
}

runTests();
