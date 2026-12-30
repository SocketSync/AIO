/* ==========================================================================
   AIO-267: FinWise Deterministic Malaysian (MYR) Demo Dataset & Safe Reset
   - Lightweight, zero heavy benchmark imports, zero [[fw_acc:...]] tag leakage
   - 3 months of realistic MYR transactions across Cash, Maybank, CIMB, TNG
   - 3 realistic Savings Goals + 1 TNG-style Split Bill (Paid + Pending mix)
   - Strictly guarded so Reset Demo Data NEVER touches real user accounts
   ========================================================================== */
(function (root, factory) {
  if (typeof module === 'object' && module.exports) {
    module.exports = factory();
  } else {
    root.FinWiseDemoDataset = factory();
  }
})(typeof window !== 'undefined' ? window : globalThis, function () {
  const DEMO_EMAIL = 'demo@finwise-app.xyz';
  const DEMO_USER_ID = '00000000-0000-4000-8000-000000000001';
  const DEMO_GOALS_KEY = 'finwise_demo_goals_v1';
  const SPLIT_RECORDS_KEY = 'finwise_split_records_v1';

  function pad2(n) {
    return String(n).padStart(2, '0');
  }

  function shiftMonthDate(refDate, monthOffset, dayOfMonth) {
    const base = new Date(refDate.getFullYear(), refDate.getMonth() + monthOffset, 1);
    const maxDay = new Date(base.getFullYear(), base.getMonth() + 1, 0).getDate();
    const clampedDay = Math.min(Math.max(1, dayOfMonth), maxDay);
    return `${base.getFullYear()}-${pad2(base.getMonth() + 1)}-${pad2(clampedDay)}`;
  }

  function futureMonthDate(refDate, monthOffset, dayOfMonth) {
    return shiftMonthDate(refDate, monthOffset, dayOfMonth);
  }

  function buildDemoTransactions(refDate = new Date()) {
    const today = refDate instanceof Date ? refDate : new Date();
    const d = (mOffset, day) => shiftMonthDate(today, mOffset, day);
    const currentDay = Math.min(today.getDate(), 26);

    const rows = [
      // ── Month 0 (Current Month) ──
      {
        id: 'demo-tx-m0-01',
        type: 'income',
        amount: 4800.00,
        category: 'Salary',
        category_id: 'salary',
        description: 'Monthly Salary — FinWise Tech Sdn Bhd',
        account_id: 'acc_maybank',
        account_name: 'Maybank',
        account_type: 'Bank',
        date: d(0, 1),
        notes: 'Monthly payroll credit',
        receipt_items: []
      },
      {
        id: 'demo-tx-m0-02',
        type: 'expense',
        amount: 168.40,
        category: 'Groceries',
        category_id: 'groceries',
        description: 'Jaya Grocer',
        account_id: 'acc_cimb',
        account_name: 'CIMB Bank',
        account_type: 'Bank',
        date: d(0, Math.max(2, currentDay - 4)),
        notes: 'Weekly fresh groceries & pantry restock',
        receipt_items: [
          { item_name: 'Fresh Milk 2L', quantity: 2, price: 17.80, category: 'Groceries' },
          { item_name: 'Chicken Breast 1kg', quantity: 2, price: 38.00, category: 'Groceries' },
          { item_name: 'Sourdough Bread & Eggs', quantity: 1, price: 24.60, category: 'Groceries' },
          { item_name: 'Organic Vegetables & Fruits', quantity: 1, price: 88.00, category: 'Groceries' }
        ]
      },
      {
        id: 'demo-tx-m0-03',
        type: 'expense',
        amount: 14.90,
        category: 'Food & Dining',
        category_id: 'food_dining',
        description: 'Zus Coffee',
        account_id: 'acc_tng',
        account_name: 'TNG eWallet',
        account_type: 'E-Wallet',
        date: d(0, Math.max(2, currentDay - 3)),
        notes: 'Iced Spanish Latte',
        receipt_items: [
          { item_name: 'Iced Spanish Latte', quantity: 1, price: 14.90, category: 'Food & Dining' }
        ]
      },
      {
        id: 'demo-tx-m0-04',
        type: 'expense',
        amount: 24.50,
        category: 'Transportation',
        category_id: 'transportation',
        description: 'Grab',
        account_id: 'acc_tng',
        account_name: 'TNG eWallet',
        account_type: 'E-Wallet',
        date: d(0, Math.max(2, currentDay - 2)),
        notes: 'GrabCar ride to office',
        receipt_items: []
      },
      {
        id: 'demo-tx-m0-05',
        type: 'expense',
        amount: 75.00,
        category: 'Transportation',
        category_id: 'transportation',
        description: 'Petronas',
        account_id: 'acc_maybank',
        account_name: 'Maybank',
        account_type: 'Bank',
        date: d(0, Math.max(3, currentDay - 5)),
        notes: 'RON95 full tank refill',
        receipt_items: []
      },
      {
        id: 'demo-tx-m0-06',
        type: 'expense',
        amount: 142.30,
        category: 'Bills & Utilities',
        category_id: 'bills_utilities',
        description: 'TNB',
        account_id: 'acc_maybank',
        account_name: 'Maybank',
        account_type: 'Bank',
        date: d(0, 5),
        notes: 'Monthly electricity bill auto-debit',
        receipt_items: []
      },
      {
        id: 'demo-tx-m0-07',
        type: 'expense',
        amount: 129.00,
        category: 'Bills & Utilities',
        category_id: 'bills_utilities',
        description: 'Unifi',
        account_id: 'acc_cimb',
        account_name: 'CIMB Bank',
        account_type: 'Bank',
        date: d(0, 6),
        notes: '300Mbps Home Fibre broadband',
        receipt_items: []
      },
      {
        id: 'demo-tx-m0-08',
        type: 'expense',
        amount: 58.60,
        category: 'Health & Wellness',
        category_id: 'health_wellness',
        description: 'Watsons',
        account_id: 'acc_cash',
        account_name: 'Cash',
        account_type: 'Cash',
        date: d(0, Math.max(4, currentDay - 1)),
        notes: 'Personal care & vitamins',
        receipt_items: [
          { item_name: 'Vitamin C Effervescent', quantity: 1, price: 32.90, category: 'Health & Wellness' },
          { item_name: 'Facial Cleanser', quantity: 1, price: 25.70, category: 'Health & Wellness' }
        ]
      },
      {
        id: 'demo-tx-m0-09',
        type: 'expense',
        amount: 48.00,
        category: 'Food & Dining',
        category_id: 'food_dining',
        description: 'UTM Arked Cengal',
        account_id: 'acc_cash',
        account_name: 'Cash',
        account_type: 'Cash',
        date: d(0, Math.max(1, currentDay)),
        notes: 'Group dinner with UTM Friends (Split Bill)',
        receipt_items: [
          { item_name: 'Nasi Ayam Penyet', quantity: 4, price: 32.00, category: 'Food & Dining' },
          { item_name: 'Teh Tarik Ais', quantity: 4, price: 10.00, category: 'Food & Dining' },
          { item_name: 'Kuih Seri Muka Platter', quantity: 1, price: 6.00, category: 'Food & Dining' }
        ]
      },

      // ── Month -1 (Last Month) ──
      {
        id: 'demo-tx-m1-01',
        type: 'income',
        amount: 4800.00,
        category: 'Salary',
        category_id: 'salary',
        description: 'Monthly Salary — FinWise Tech Sdn Bhd',
        account_id: 'acc_maybank',
        account_name: 'Maybank',
        account_type: 'Bank',
        date: d(-1, 1),
        notes: 'Monthly payroll credit',
        receipt_items: []
      },
      {
        id: 'demo-tx-m1-02',
        type: 'expense',
        amount: 215.80,
        category: 'Groceries',
        category_id: 'groceries',
        description: 'Jaya Grocer',
        account_id: 'acc_cimb',
        account_name: 'CIMB Bank',
        account_type: 'Bank',
        date: d(-1, 8),
        notes: 'Monthly household groceries',
        receipt_items: []
      },
      {
        id: 'demo-tx-m1-03',
        type: 'expense',
        amount: 138.50,
        category: 'Bills & Utilities',
        category_id: 'bills_utilities',
        description: 'TNB',
        account_id: 'acc_maybank',
        account_name: 'Maybank',
        account_type: 'Bank',
        date: d(-1, 5),
        notes: 'Monthly electricity bill',
        receipt_items: []
      },
      {
        id: 'demo-tx-m1-04',
        type: 'expense',
        amount: 129.00,
        category: 'Bills & Utilities',
        category_id: 'bills_utilities',
        description: 'Unifi',
        account_id: 'acc_cimb',
        account_name: 'CIMB Bank',
        account_type: 'Bank',
        date: d(-1, 6),
        notes: 'Home Fibre broadband',
        receipt_items: []
      },
      {
        id: 'demo-tx-m1-05',
        type: 'expense',
        amount: 80.00,
        category: 'Transportation',
        category_id: 'transportation',
        description: 'Petronas',
        account_id: 'acc_maybank',
        account_name: 'Maybank',
        account_type: 'Bank',
        date: d(-1, 14),
        notes: 'Fuel refill',
        receipt_items: []
      },
      {
        id: 'demo-tx-m1-06',
        type: 'expense',
        amount: 29.80,
        category: 'Food & Dining',
        category_id: 'food_dining',
        description: 'Zus Coffee',
        account_id: 'acc_tng',
        account_name: 'TNG eWallet',
        account_type: 'E-Wallet',
        date: d(-1, 17),
        notes: '2x Latte & pastry',
        receipt_items: []
      },
      {
        id: 'demo-tx-m1-07',
        type: 'expense',
        amount: 42.00,
        category: 'Transportation',
        category_id: 'transportation',
        description: 'Grab',
        account_id: 'acc_tng',
        account_name: 'TNG eWallet',
        account_type: 'E-Wallet',
        date: d(-1, 21),
        notes: 'Airport transfer',
        receipt_items: []
      },

      // ── Month -2 (Two Months Ago) ──
      {
        id: 'demo-tx-m2-01',
        type: 'income',
        amount: 4800.00,
        category: 'Salary',
        category_id: 'salary',
        description: 'Monthly Salary — FinWise Tech Sdn Bhd',
        account_id: 'acc_maybank',
        account_name: 'Maybank',
        account_type: 'Bank',
        date: d(-2, 1),
        notes: 'Monthly payroll credit',
        receipt_items: []
      },
      {
        id: 'demo-tx-m2-02',
        type: 'expense',
        amount: 192.40,
        category: 'Groceries',
        category_id: 'groceries',
        description: 'Jaya Grocer',
        account_id: 'acc_cimb',
        account_name: 'CIMB Bank',
        account_type: 'Bank',
        date: d(-2, 10),
        notes: 'Groceries & cooking essentials',
        receipt_items: []
      },
      {
        id: 'demo-tx-m2-03',
        type: 'expense',
        amount: 134.90,
        category: 'Bills & Utilities',
        category_id: 'bills_utilities',
        description: 'TNB',
        account_id: 'acc_maybank',
        account_name: 'Maybank',
        account_type: 'Bank',
        date: d(-2, 5),
        notes: 'Electricity bill',
        receipt_items: []
      },
      {
        id: 'demo-tx-m2-04',
        type: 'expense',
        amount: 129.00,
        category: 'Bills & Utilities',
        category_id: 'bills_utilities',
        description: 'Unifi',
        account_id: 'acc_cimb',
        account_name: 'CIMB Bank',
        account_type: 'Bank',
        date: d(-2, 6),
        notes: 'Home Fibre broadband',
        receipt_items: []
      },
      {
        id: 'demo-tx-m2-05',
        type: 'expense',
        amount: 64.50,
        category: 'Health & Wellness',
        category_id: 'health_wellness',
        description: 'Watsons',
        account_id: 'acc_cash',
        account_name: 'Cash',
        account_type: 'Cash',
        date: d(-2, 19),
        notes: 'Toiletries & sunscreen',
        receipt_items: []
      },
      {
        id: 'demo-tx-m2-06',
        type: 'expense',
        amount: 72.00,
        category: 'Transportation',
        category_id: 'transportation',
        description: 'Petronas',
        account_id: 'acc_maybank',
        account_name: 'Maybank',
        account_type: 'Bank',
        date: d(-2, 22),
        notes: 'RON95 fuel refill',
        receipt_items: []
      }
    ];

    return rows.map((r) => ({ ...r, user_id: DEMO_USER_ID }));
  }

  function buildDemoGoals(refDate = new Date()) {
    const today = refDate instanceof Date ? refDate : new Date();
    return [
      {
        id: 'demo-goal-emergency',
        user_id: DEMO_USER_ID,
        goal_name: 'Emergency Fund',
        target_amount: 5000.00,
        current_saved_amount: 3200.00,
        target_date: futureMonthDate(today, 6, 30)
      },
      {
        id: 'demo-goal-laptop',
        user_id: DEMO_USER_ID,
        goal_name: 'New Laptop',
        target_amount: 4500.00,
        current_saved_amount: 1850.00,
        target_date: futureMonthDate(today, 9, 15)
      },
      {
        id: 'demo-goal-penang',
        user_id: DEMO_USER_ID,
        goal_name: 'Penang Trip',
        target_amount: 1500.00,
        current_saved_amount: 900.00,
        target_date: futureMonthDate(today, 3, 20)
      }
    ];
  }

  function buildDemoSplitBills(refDate = new Date()) {
    const today = refDate instanceof Date ? refDate : new Date();
    const dateStr = shiftMonthDate(today, 0, Math.min(today.getDate(), 26));
    return [
      {
        id: 'split_demo_arked_cengal',
        merchant: 'UTM Arked Cengal',
        category: 'Food & Dining',
        date: dateStr,
        currency: 'RM',
        total: 48.00,
        tax: 0,
        mode: 'item',
        ledgerMode: 'full_bill',
        items: [
          { id: 'it_0', name: 'Nasi Ayam Penyet (x4)', price: 32.00, assignees: ['Me', 'Aiman', 'Mei Ling', 'Hafiz'] },
          { id: 'it_1', name: 'Teh Tarik Ais (x4)', price: 10.00, assignees: ['Me', 'Aiman', 'Mei Ling', 'Hafiz'] },
          { id: 'it_2', name: 'Kuih Seri Muka Platter', price: 6.00, assignees: ['Me', 'Aiman', 'Mei Ling', 'Hafiz'] }
        ],
        participants: [
          { name: 'Me', isMe: true, amount: 12.00, items: ['Nasi Ayam Penyet', 'Teh Tarik Ais', 'Kuih Seri Muka'], status: 'paid' },
          { name: 'Aiman', isMe: false, amount: 12.00, items: ['Nasi Ayam Penyet', 'Teh Tarik Ais', 'Kuih Seri Muka'], status: 'paid' },
          { name: 'Mei Ling', isMe: false, amount: 12.00, items: ['Nasi Ayam Penyet', 'Teh Tarik Ais', 'Kuih Seri Muka'], status: 'pending' },
          { name: 'Hafiz', isMe: false, amount: 12.00, items: ['Nasi Ayam Penyet', 'Teh Tarik Ais', 'Kuih Seri Muka'], status: 'pending' }
        ],
        createdAt: today.toISOString()
      }
    ];
  }

  function buildDemoDataset(refDate = new Date()) {
    return {
      user: {
        id: DEMO_USER_ID,
        email: DEMO_EMAIL,
        displayName: 'Demo Finwise',
        currency: 'RM',
        monthlyBudget: 2500.00
      },
      transactions: buildDemoTransactions(refDate),
      savingsGoals: buildDemoGoals(refDate),
      splitBills: buildDemoSplitBills(refDate)
    };
  }

  function isDemoSession() {
    if (typeof localStorage === 'undefined') return false;
    try {
      const email = (localStorage.getItem('finwise_user_email') || '').toLowerCase().trim();
      const uid = (localStorage.getItem('finwise_user_id') || '').trim();
      return email === DEMO_EMAIL || uid === DEMO_USER_ID;
    } catch (_) {
      return false;
    }
  }

  function getCachedDemoGoals() {
    if (typeof localStorage === 'undefined') return buildDemoGoals();
    try {
      const raw = localStorage.getItem(DEMO_GOALS_KEY);
      if (raw) {
        const parsed = JSON.parse(raw);
        if (Array.isArray(parsed) && parsed.length > 0) return parsed;
      }
    } catch (_) {}
    return buildDemoGoals();
  }

  function resetDemoData() {
    // STRICT SAFETY GUARD: never touch real signed-in user records
    if (!isDemoSession()) {
      return {
        ok: false,
        reason: 'Reset Demo Data is restricted strictly to the Demo account.'
      };
    }

    const dataset = buildDemoDataset(new Date());
    const storageKey = 'finwise_transactions_' + DEMO_EMAIL.replace(/[^a-z0-9]/g, '_');

    try {
      localStorage.setItem(storageKey, JSON.stringify(dataset.transactions));
      localStorage.setItem('finwise_transactions_v1', JSON.stringify(dataset.transactions));
      localStorage.setItem(DEMO_GOALS_KEY, JSON.stringify(dataset.savingsGoals));
      localStorage.setItem(SPLIT_RECORDS_KEY, JSON.stringify(dataset.splitBills));
      localStorage.setItem('finwise_monthly_budget', String(dataset.user.monthlyBudget));
      localStorage.setItem('finwise_currency', dataset.user.currency);
    } catch (err) {
      return { ok: false, reason: err.message || 'Storage write failed' };
    }

    return {
      ok: true,
      counts: {
        transactions: dataset.transactions.length,
        savingsGoals: dataset.savingsGoals.length,
        splitBills: dataset.splitBills.length
      },
      dataset
    };
  }

  return {
    DEMO_EMAIL,
    DEMO_USER_ID,
    DEMO_GOALS_KEY,
    buildDemoTransactions,
    buildDemoGoals,
    buildDemoSplitBills,
    buildDemoDataset,
    isDemoSession,
    getCachedDemoGoals,
    resetDemoData
  };
});
