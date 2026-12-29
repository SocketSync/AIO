/* FinWise Smart Ledger Hub — Additive Web Module
 * Features:
 *   1. Trips / Event Budget Pull-Out (keep booking date intact, pull out of monthly view)
 *   2. Linked Reimbursement Offsets (e.g., Paid 40 - Recovered 29 = Net 11)
 *   3. Multi-Account Transfers (MAE <-> TNG <-> ShopeePay) + AI Balance Reconciliation
 *   4. Moomoo EOD Market Portfolio Sync (daily close updates isolated from expenses)
 */
(function (global) {
  const DEFAULT_ACCOUNTS = ['Cash', 'MAE', 'Maybank', 'TNG eWallet', 'ShopeePay', 'Wise', 'Moomoo Cash'];
  const DISCLAIMER = 'AI reconciliation clues are probabilistic estimates based on your FinWise records and may not be exact. Always verify against your official MAE / TNG / bank statement.';

  let transactions = [];
  let activeAssignTripId = null;
  let activeReconcileAccount = null;
  let activeReconcileLedgerBalance = 0;

  let state = {
    excludeTripsFromMonthly: true,
    usdToMyrRate: 4.45,
    lastEodSyncAt: null,
    trips: [],
    offsets: [],
    transfers: [],
    openingBalances: {},
    holdings: []
  };

  function escapeHtml(str) {
    return String(str == null ? '' : str)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#39;');
  }

  function fmt(num) {
    const n = Number(num);
    return (Number.isFinite(n) ? n : 0).toLocaleString('en-MY', {
      minimumFractionDigits: 2,
      maximumFractionDigits: 2
    });
  }

  function getActiveEmail() {
    try {
      return (localStorage.getItem('finwise_user_email') || 'guest').trim().toLowerCase();
    } catch (_) {
      return 'guest';
    }
  }

  function getCurrency() {
    try {
      return localStorage.getItem('finwise_currency') || 'RM';
    } catch (_) {
      return 'RM';
    }
  }

  function getStateKey() {
    return `finwise_smart_ledger_v1_${getActiveEmail()}`;
  }

  function loadState() {
    try {
      const raw = localStorage.getItem(getStateKey());
      if (raw) {
        const parsed = JSON.parse(raw);
        if (parsed && typeof parsed === 'object') {
          state = {
            excludeTripsFromMonthly: parsed.excludeTripsFromMonthly !== false,
            usdToMyrRate: Number(parsed.usdToMyrRate) > 0 ? Number(parsed.usdToMyrRate) : 4.45,
            lastEodSyncAt: parsed.lastEodSyncAt || null,
            trips: Array.isArray(parsed.trips) ? parsed.trips : [],
            offsets: Array.isArray(parsed.offsets) ? parsed.offsets : [],
            transfers: Array.isArray(parsed.transfers) ? parsed.transfers : [],
            openingBalances: parsed.openingBalances && typeof parsed.openingBalances === 'object' ? parsed.openingBalances : {},
            holdings: Array.isArray(parsed.holdings) ? parsed.holdings : []
          };
        }
      }
    } catch (_) {}
  }

  function saveState() {
    try {
      localStorage.setItem(getStateKey(), JSON.stringify(state));
    } catch (_) {}
  }

  function loadCachedTransactions() {
    const email = getActiveEmail();
    const candidates = [
      `finwise_transactions_${email}`,
      'finwise_transactions',
      'transactions'
    ];
    for (const key of candidates) {
      try {
        const raw = localStorage.getItem(key);
        if (!raw) continue;
        const parsed = JSON.parse(raw);
        if (Array.isArray(parsed) && parsed.length > 0) {
          return parsed.map(t => ({
            id: String(t.id || ''),
            title: String(t.title || t.description || 'Transaction'),
            amount: Number(t.amount || 0),
            type: t.type === 'income' ? 'income' : 'expense',
            date: String(t.date || t.transaction_date || '').slice(0, 10),
            accountName: String(t.accountName || t.account_name || 'Cash')
          }));
        }
      } catch (_) {}
    }
    return [];
  }

  async function hydrateLiveTransactions() {
    transactions = loadCachedTransactions();
    try {
      if (!global.supabase) return;
      const cfgRes = await fetch('/api/config');
      if (!cfgRes.ok) return;
      const cfg = await cfgRes.json();
      if (!cfg.supabaseUrl || !cfg.supabaseAnonKey) return;
      const client = global.supabase.createClient(cfg.supabaseUrl, cfg.supabaseAnonKey);
      const { data: sessionData } = await client.auth.getSession();
      const uid = sessionData?.session?.user?.id || localStorage.getItem('finwise_user_id');
      if (!uid) return;
      const { data, error } = await client
        .from('transactions')
        .select('id,title,amount,type,transaction_date,account_name')
        .eq('user_id', uid)
        .order('transaction_date', { ascending: false })
        .limit(250);
      if (!error && Array.isArray(data)) {
        transactions = data.map(t => ({
          id: String(t.id),
          title: String(t.title || 'Transaction'),
          amount: Number(t.amount || 0),
          type: t.type === 'income' ? 'income' : 'expense',
          date: String(t.transaction_date || '').slice(0, 10),
          accountName: String(t.account_name || 'Cash')
        }));
      }
    } catch (_) {}
  }

  function switchTab(tab) {
    ['trips', 'paybacks', 'accounts', 'moomoo'].forEach(name => {
      const panel = document.getElementById(`sl-panel-${name}`);
      if (panel) panel.classList.toggle('hidden', name !== tab);
      const btn = document.querySelector(`[data-sl-tab="${name}"]`);
      if (btn) {
        btn.className = name === tab
          ? 'sl-tab-btn py-2 rounded-xl text-[11px] font-bold transition-all bg-primary text-white'
          : 'sl-tab-btn py-2 rounded-xl text-[11px] font-bold transition-all bg-white dark:bg-[#131C31] text-text-muted dark:text-slate-300 border border-border-neutral dark:border-slate-700';
      }
    });
  }

  function renderTrips() {
    const curr = getCurrency();
    const now = new Date();
    const monthPrefix = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}`;
    const monthHeading = document.getElementById('slMonthHeading');
    if (monthHeading) {
      monthHeading.textContent = `${now.toLocaleString('en-MY', { month: 'long', year: 'numeric' })} Expense View`;
    }
    const toggle = document.getElementById('slExcludeTripsToggle');
    if (toggle) toggle.checked = state.excludeTripsFromMonthly;

    const excludedIds = new Set();
    if (state.excludeTripsFromMonthly) {
      state.trips.forEach(tr => {
        if (tr.excludeFromMonthlyBudget !== false) {
          (tr.transactionIds || []).forEach(id => excludedIds.add(String(id)));
        }
      });
    }

    const txById = {};
    let rawSpend = 0;
    let tripExcluded = 0;
    transactions.forEach(tx => {
      if (tx.type !== 'expense' || !Number.isFinite(tx.amount) || tx.amount <= 0) return;
      txById[tx.id] = tx;
      if (tx.date.startsWith(monthPrefix)) {
        rawSpend += tx.amount;
        if (excludedIds.has(tx.id)) tripExcluded += tx.amount;
      }
    });

    const dailyNet = Math.max(0, rawSpend - tripExcluded);
    document.getElementById('slRawSpend').textContent = `${curr} ${fmt(rawSpend)}`;
    document.getElementById('slTripExcluded').textContent = `-${curr} ${fmt(tripExcluded)}`;
    document.getElementById('slDailyNet').textContent = `${curr} ${fmt(dailyNet)}`;

    const listEl = document.getElementById('slTripsList');
    if (state.trips.length === 0) {
      listEl.innerHTML = `<div class="rounded-2xl bg-white dark:bg-[#131C31] border border-border-neutral dark:border-slate-800 p-6 text-center text-xs text-text-muted dark:text-slate-400">No trips yet. Book your flight normally today, then create a Trip to pull it out of monthly spending.</div>`;
      return;
    }

    listEl.innerHTML = state.trips.map(trip => {
      const ids = Array.isArray(trip.transactionIds) ? trip.transactionIds : [];
      const total = ids.reduce((s, id) => s + (txById[id] ? txById[id].amount : 0), 0);
      return `
        <div class="rounded-2xl bg-white dark:bg-[#131C31] border border-border-neutral dark:border-slate-800 p-4 shadow-sm space-y-2">
          <div class="flex items-center justify-between gap-2">
            <h4 class="text-sm font-bold truncate">${escapeHtml(trip.name)}</h4>
            <span class="text-sm font-extrabold text-primary dark:text-indigo-300 shrink-0">${curr} ${fmt(total)}</span>
          </div>
          <p class="text-[11px] text-text-muted dark:text-slate-400">${ids.length} tagged expense(s) • ${trip.excludeFromMonthlyBudget !== false ? 'Pulled out of monthly view' : 'Included in monthly view'}</p>
          <div class="flex flex-wrap gap-2 pt-1">
            <button type="button" onclick="SmartLedger.openAssignModal('${escapeHtml(trip.id)}')" class="px-3 py-1.5 rounded-lg border border-primary/30 text-primary dark:text-indigo-300 text-[11px] font-bold">Assign Expenses</button>
            <button type="button" onclick="SmartLedger.toggleTripExclude('${escapeHtml(trip.id)}')" class="px-3 py-1.5 rounded-lg bg-slate-100 dark:bg-slate-800 text-[11px] font-semibold">${trip.excludeFromMonthlyBudget !== false ? 'Include in Monthly' : 'Pull Out'}</button>
            <button type="button" onclick="SmartLedger.deleteTrip('${escapeHtml(trip.id)}')" class="px-3 py-1.5 rounded-lg text-alert-coral text-[11px] font-semibold ml-auto">Delete</button>
          </div>
        </div>
      `;
    }).join('');
  }

  function renderPaybacks() {
    const curr = getCurrency();
    const select = document.getElementById('slOffsetTxSelect');
    if (select) {
      const expenses = transactions.filter(t => t.type === 'expense').slice(0, 40);
      select.innerHTML = `<option value="">Manual / New Entry</option>` + expenses.map(t =>
        `<option value="${escapeHtml(t.id)}">${escapeHtml(t.title)} (${curr} ${fmt(t.amount)})</option>`
      ).join('');
    }

    let totalPaid = 0, totalRecovered = 0, totalNet = 0, totalOwed = 0;
    state.offsets.forEach(o => {
      const paid = Number(o.paidAmount || 0);
      const exp = Number(o.expectedRecovery || 0);
      const rec = (o.entries || []).reduce((s, e) => s + Number(e.amount || 0), 0);
      totalPaid += paid;
      totalRecovered += rec;
      totalNet += Math.max(0, paid - rec);
      totalOwed += Math.max(0, exp - rec);
    });

    document.getElementById('slPbPaid').textContent = `${curr} ${fmt(totalPaid)}`;
    document.getElementById('slPbRecovered').textContent = `${curr} ${fmt(totalRecovered)}`;
    document.getElementById('slPbNet').textContent = `${curr} ${fmt(totalNet)}`;
    document.getElementById('slPbOwed').textContent = `${curr} ${fmt(totalOwed)}`;

    const listEl = document.getElementById('slOffsetsList');
    if (state.offsets.length === 0) {
      listEl.innerHTML = `<div class="rounded-2xl bg-white dark:bg-[#131C31] border border-border-neutral dark:border-slate-800 p-6 text-center text-xs text-text-muted dark:text-slate-400">Example: Paid RM 40.00, recovered RM 29.00 → FinWise automatically calculates Net RM 11.00.</div>`;
      return;
    }

    listEl.innerHTML = state.offsets.map(o => {
      const paid = Number(o.paidAmount || 0);
      const exp = Number(o.expectedRecovery || 0);
      const entries = Array.isArray(o.entries) ? o.entries : [];
      const rec = entries.reduce((s, e) => s + Number(e.amount || 0), 0);
      const net = Math.max(0, paid - rec);
      const owed = Math.max(0, exp - rec);
      const settled = exp > 0 ? rec >= exp - 0.005 : rec > 0;
      return `
        <div class="rounded-2xl bg-white dark:bg-[#131C31] border border-border-neutral dark:border-slate-800 p-4 shadow-sm space-y-2">
          <div class="flex items-center justify-between gap-2">
            <h4 class="text-sm font-bold truncate">${escapeHtml(o.transactionTitle)}</h4>
            <span class="px-2 py-0.5 rounded-full text-[10px] font-bold ${settled ? 'bg-growth-mint-subtle text-secondary' : 'bg-alert-coral-subtle text-alert-coral'}">${settled ? 'Settled' : `Owed ${curr} ${fmt(owed)}`}</span>
          </div>
          <p class="text-xs font-extrabold text-primary dark:text-indigo-300">Paid ${curr} ${fmt(paid)} − Recovered ${curr} ${fmt(rec)} = Net ${curr} ${fmt(net)}</p>
          ${entries.map(e => `<p class="text-[11px] text-secondary">• ${escapeHtml(e.payerName)}: +${curr} ${fmt(e.amount)} → ${escapeHtml(e.accountName)}</p>`).join('')}
          <div class="flex gap-2 pt-1">
            <button type="button" onclick="SmartLedger.promptAddPayback('${escapeHtml(o.id)}')" class="px-3 py-1.5 rounded-lg border border-secondary/40 text-secondary text-[11px] font-bold">+ Add Received</button>
            <button type="button" onclick="SmartLedger.deleteOffset('${escapeHtml(o.id)}')" class="px-3 py-1.5 rounded-lg text-alert-coral text-[11px] font-semibold ml-auto">Delete</button>
          </div>
        </div>
      `;
    }).join('');
  }

  function computeAccountBalances() {
    const accounts = new Set([...DEFAULT_ACCOUNTS, ...Object.keys(state.openingBalances || {})]);
    transactions.forEach(t => { if (t.accountName) accounts.add(t.accountName); });
    state.transfers.forEach(tr => { accounts.add(tr.fromAccount); accounts.add(tr.toAccount); });
    state.offsets.forEach(o => (o.entries || []).forEach(e => { if (e.accountName) accounts.add(e.accountName); }));

    return Array.from(accounts).map(name => {
      const opening = Number(state.openingBalances[name] || 0);
      let inflow = 0, outflow = 0, trIn = 0, trOut = 0, reimIn = 0;
      transactions.forEach(t => {
        if ((t.accountName || 'Cash') !== name) return;
        if (t.type === 'income') inflow += Number(t.amount || 0);
        else outflow += Number(t.amount || 0);
      });
      state.transfers.forEach(tr => {
        if (tr.fromAccount === name) trOut += Number(tr.amount || 0);
        if (tr.toAccount === name) trIn += Number(tr.amount || 0);
      });
      state.offsets.forEach(o => (o.entries || []).forEach(e => {
        if (e.accountName === name) reimIn += Number(e.amount || 0);
      }));
      return {
        name,
        opening,
        inflow,
        outflow,
        trIn,
        trOut,
        reimIn,
        balance: opening + inflow - outflow + trIn - trOut + reimIn
      };
    });
  }

  function renderAccounts() {
    const curr = getCurrency();
    const balances = computeAccountBalances();
    const fromSel = document.getElementById('slTransferFrom');
    const toSel = document.getElementById('slTransferTo');
    if (fromSel && toSel && fromSel.options.length === 0) {
      const opts = balances.map(b => `<option value="${escapeHtml(b.name)}">${escapeHtml(b.name)}</option>`).join('');
      fromSel.innerHTML = opts;
      toSel.innerHTML = opts;
      if (balances.some(b => b.name === 'MAE')) fromSel.value = 'MAE';
      if (balances.some(b => b.name === 'TNG eWallet')) toSel.value = 'TNG eWallet';
    }

    const totalCash = balances.reduce((s, b) => s + b.balance, 0);
    document.getElementById('slTotalCash').textContent = `${curr} ${fmt(totalCash)}`;

    document.getElementById('slAccountsList').innerHTML = balances.map(b => `
      <div class="rounded-2xl bg-white dark:bg-[#131C31] border border-border-neutral dark:border-slate-800 p-3.5 shadow-sm space-y-1.5">
        <div class="flex items-center justify-between gap-2">
          <span class="text-sm font-bold">${escapeHtml(b.name)}</span>
          <span class="text-sm font-extrabold ${b.balance < 0 ? 'text-alert-coral' : 'text-secondary'}">${curr} ${fmt(b.balance)}</span>
        </div>
        <p class="text-[10.5px] text-text-muted dark:text-slate-400">Open ${fmt(b.opening)} • In +${fmt(b.inflow + b.reimIn)} • Out -${fmt(b.outflow)} • Trf ${(b.trIn - b.trOut) >= 0 ? '+' : ''}${fmt(b.trIn - b.trOut)}</p>
        <div class="flex gap-2 pt-1">
          <button type="button" onclick="SmartLedger.editOpening('${escapeHtml(b.name)}', ${b.opening})" class="px-2.5 py-1 rounded-lg bg-slate-100 dark:bg-slate-800 text-[11px] font-semibold">Set Opening</button>
          <button type="button" onclick="SmartLedger.openReconcileModal('${escapeHtml(b.name)}', ${b.balance})" class="px-2.5 py-1 rounded-lg border border-primary/30 text-primary dark:text-indigo-300 text-[11px] font-bold">Reconcile / Ask AI</button>
        </div>
      </div>
    `).join('');

    const trList = document.getElementById('slTransfersList');
    if (state.transfers.length === 0) {
      trList.innerHTML = '';
    } else {
      trList.innerHTML = `<h3 class="text-xs font-bold uppercase tracking-wider text-text-muted pt-2">Recent Transfers</h3>` +
        state.transfers.slice(0, 12).map(tr => `
          <div class="rounded-xl bg-white dark:bg-[#131C31] border border-border-neutral dark:border-slate-800 px-3 py-2 flex items-center justify-between gap-2 text-xs">
            <span class="font-semibold truncate">${escapeHtml(tr.fromAccount)} → ${escapeHtml(tr.toAccount)}</span>
            <span class="font-bold shrink-0">${curr} ${fmt(tr.amount)}</span>
            <button type="button" onclick="SmartLedger.deleteTransfer('${escapeHtml(tr.id)}')" class="text-alert-coral font-bold">×</button>
          </div>
        `).join('');
    }
  }

  function renderPortfolio() {
    const fx = Number(state.usdToMyrRate) || 4.45;
    let valueMyr = 0, costMyr = 0;
    state.holdings.forEach(h => {
      const price = Number(h.lastClosePrice ?? h.avgCost ?? 0);
      const mult = (h.currency || 'USD').toUpperCase() === 'USD' ? fx : 1;
      valueMyr += Number(h.shares || 0) * price * mult;
      costMyr += Number(h.shares || 0) * Number(h.avgCost || 0) * mult;
    });
    const pnl = valueMyr - costMyr;
    const pct = costMyr > 0 ? (pnl / costMyr) * 100 : 0;

    document.getElementById('slPortfolioValue').textContent = `RM ${fmt(valueMyr)}`;
    const pnlEl = document.getElementById('slPortfolioPnl');
    pnlEl.textContent = `Unrealized P&L: ${pnl >= 0 ? '+' : ''}RM ${fmt(pnl)} (${pct.toFixed(2)}%)`;
    pnlEl.className = `text-xs font-bold ${pnl >= 0 ? 'text-secondary' : 'text-alert-coral'}`;
    document.getElementById('slPortfolioMeta').textContent =
      `1 USD = RM ${fx.toFixed(2)} • ${state.lastEodSyncAt ? `Last EOD sync: ${new Date(state.lastEodSyncAt).toLocaleString('en-MY')}` : 'Not synced yet'}`;

    const listEl = document.getElementById('slHoldingsList');
    if (state.holdings.length === 0) {
      listEl.innerHTML = `<div class="rounded-2xl bg-white dark:bg-[#131C31] border border-border-neutral dark:border-slate-800 p-6 text-center text-xs text-text-muted dark:text-slate-400">Add US (AAPL, NVDA, VOO) or Bursa (1155.KL) stocks. Syncs once per daily market close.</div>`;
      return;
    }

    listEl.innerHTML = state.holdings.map(h => {
      const price = Number(h.lastClosePrice ?? h.avgCost ?? 0);
      const mv = Number(h.shares || 0) * price;
      const cost = Number(h.shares || 0) * Number(h.avgCost || 0);
      const hpnl = mv - cost;
      const hpct = cost > 0 ? (hpnl / cost) * 100 : 0;
      return `
        <div class="rounded-2xl bg-white dark:bg-[#131C31] border border-border-neutral dark:border-slate-800 p-3.5 shadow-sm flex items-center justify-between gap-2">
          <div class="min-w-0">
            <p class="text-sm font-bold truncate">${escapeHtml(h.symbol)} <span class="text-xs font-normal text-text-muted">${escapeHtml(h.name || '')}</span></p>
            <p class="text-[11px] text-text-muted">${h.shares} sh @ ${escapeHtml(h.currency)} ${fmt(h.avgCost)} • Close ${fmt(price)}</p>
          </div>
          <div class="text-right shrink-0">
            <p class="text-sm font-extrabold">${escapeHtml(h.currency)} ${fmt(mv)}</p>
            <p class="text-[11px] font-bold ${hpnl >= 0 ? 'text-secondary' : 'text-alert-coral'}">${hpnl >= 0 ? '+' : ''}${fmt(hpnl)} (${hpct.toFixed(1)}%)</p>
          </div>
          <button type="button" onclick="SmartLedger.deleteHolding('${escapeHtml(h.id)}')" class="text-alert-coral font-bold px-1">×</button>
        </div>
      `;
    }).join('');
  }

  function renderAll() {
    renderTrips();
    renderPaybacks();
    renderAccounts();
    renderPortfolio();
  }

  // Public API
  global.SmartLedger = {
    switchTab,
    toggleGlobalExclude(val) {
      state.excludeTripsFromMonthly = Boolean(val);
      saveState();
      renderTrips();
    },
    createTrip(e) {
      e.preventDefault();
      const input = document.getElementById('slTripName');
      const name = (input.value || '').trim();
      if (!name) return;
      state.trips.unshift({
        id: `trip_${Date.now()}`,
        name,
        excludeFromMonthlyBudget: true,
        transactionIds: []
      });
      input.value = '';
      saveState();
      renderTrips();
    },
    toggleTripExclude(id) {
      state.trips = state.trips.map(t => t.id === id ? { ...t, excludeFromMonthlyBudget: t.excludeFromMonthlyBudget === false } : t);
      saveState();
      renderTrips();
    },
    deleteTrip(id) {
      state.trips = state.trips.filter(t => t.id !== id);
      saveState();
      renderTrips();
    },
    openAssignModal(tripId) {
      activeAssignTripId = tripId;
      const trip = state.trips.find(t => t.id === tripId);
      if (!trip) return;
      document.getElementById('slAssignModalTitle').textContent = `Assign Expenses • ${trip.name}`;
      const expenses = transactions.filter(t => t.type === 'expense');
      const body = document.getElementById('slAssignModalBody');
      if (expenses.length === 0) {
        body.innerHTML = `<p class="text-xs text-text-muted py-4 text-center">No expenses found.</p>`;
      } else {
        body.innerHTML = expenses.map(tx => {
          const checked = (trip.transactionIds || []).includes(tx.id);
          return `
            <label class="flex items-center gap-2.5 p-2 rounded-xl border border-slate-200 dark:border-slate-700 cursor-pointer text-xs">
              <input type="checkbox" ${checked ? 'checked' : ''} onchange="SmartLedger.toggleTxInTrip('${escapeHtml(trip.id)}','${escapeHtml(tx.id)}')" class="accent-primary" />
              <span class="flex-1 min-w-0 truncate font-semibold">${escapeHtml(tx.title)} <span class="font-normal text-text-muted">(${escapeHtml(tx.date)})</span></span>
              <span class="font-bold shrink-0">${getCurrency()} ${fmt(tx.amount)}</span>
            </label>
          `;
        }).join('');
      }
      document.getElementById('slAssignModal').classList.remove('hidden');
    },
    toggleTxInTrip(tripId, txId) {
      state.trips = state.trips.map(t => {
        if (t.id !== tripId) return t;
        const set = new Set(t.transactionIds || []);
        if (set.has(txId)) set.delete(txId);
        else set.add(txId);
        return { ...t, transactionIds: Array.from(set) };
      });
      saveState();
      renderTrips();
    },
    closeAssignModal() {
      document.getElementById('slAssignModal').classList.add('hidden');
      activeAssignTripId = null;
    },
    prefillOffsetFromTx(txId) {
      const tx = transactions.find(t => t.id === txId);
      if (!tx) return;
      document.getElementById('slOffsetTitle').value = tx.title;
      document.getElementById('slOffsetPaid').value = tx.amount.toFixed(2);
    },
    createOffset(e) {
      e.preventDefault();
      const txId = document.getElementById('slOffsetTxSelect').value || null;
      const title = document.getElementById('slOffsetTitle').value.trim();
      const paid = Number(document.getElementById('slOffsetPaid').value);
      const expected = Number(document.getElementById('slOffsetExpected').value || 0);
      if (!title || !Number.isFinite(paid) || paid <= 0) return;
      state.offsets.unshift({
        id: `off_${Date.now()}`,
        transactionId: txId,
        transactionTitle: title,
        paidAmount: paid,
        expectedRecovery: Math.max(0, Number.isFinite(expected) ? expected : 0),
        entries: []
      });
      document.getElementById('slOffsetTitle').value = '';
      document.getElementById('slOffsetPaid').value = '';
      document.getElementById('slOffsetExpected').value = '0';
      saveState();
      renderPaybacks();
    },
    promptAddPayback(offsetId) {
      const payerName = window.prompt('Who paid you back?', 'Friend');
      if (payerName === null) return;
      const amtRaw = window.prompt('Amount received (RM):', '');
      const amount = Number(amtRaw);
      if (!Number.isFinite(amount) || amount <= 0) return;
      const accountName = window.prompt('Received into account (MAE / TNG eWallet / ShopeePay / Cash):', 'TNG eWallet') || 'TNG eWallet';
      state.offsets = state.offsets.map(o => {
        if (o.id !== offsetId) return o;
        return {
          ...o,
          entries: [...(o.entries || []), { payerName: payerName.trim() || 'Friend', amount, accountName: accountName.trim() || 'TNG eWallet', date: new Date().toISOString() }]
        };
      });
      saveState();
      renderPaybacks();
      renderAccounts();
    },
    deleteOffset(id) {
      state.offsets = state.offsets.filter(o => o.id !== id);
      saveState();
      renderPaybacks();
      renderAccounts();
    },
    createTransfer(e) {
      e.preventDefault();
      const fromAccount = document.getElementById('slTransferFrom').value;
      const toAccount = document.getElementById('slTransferTo').value;
      const amount = Number(document.getElementById('slTransferAmount').value);
      if (!fromAccount || !toAccount || fromAccount === toAccount || !Number.isFinite(amount) || amount <= 0) return;
      state.transfers.unshift({
        id: `tr_${Date.now()}`,
        fromAccount,
        toAccount,
        amount,
        date: new Date().toISOString().slice(0, 10)
      });
      document.getElementById('slTransferAmount').value = '';
      saveState();
      renderAccounts();
    },
    deleteTransfer(id) {
      state.transfers = state.transfers.filter(t => t.id !== id);
      saveState();
      renderAccounts();
    },
    editOpening(name, current) {
      const raw = window.prompt(`Opening balance for ${name} (${getCurrency()}):`, String(current));
      if (raw === null) return;
      const val = Number(raw);
      if (!Number.isFinite(val)) return;
      state.openingBalances[name] = val;
      saveState();
      renderAccounts();
    },
    openReconcileModal(name, ledgerBal) {
      activeReconcileAccount = name;
      activeReconcileLedgerBalance = Number(ledgerBal || 0);
      document.getElementById('slReconcileTitle').textContent = `Reconcile • ${name}`;
      document.getElementById('slReconcileLedgerInfo').textContent = `FinWise Ledger Balance: ${getCurrency()} ${fmt(activeReconcileLedgerBalance)}`;
      document.getElementById('slReconcileActualInput').value = activeReconcileLedgerBalance.toFixed(2);
      document.getElementById('slReconcileResult').classList.add('hidden');
      document.getElementById('slReconcileModal').classList.remove('hidden');
    },
    closeReconcileModal() {
      document.getElementById('slReconcileModal').classList.add('hidden');
    },
    async runReconcileAi() {
      const actual = Number(document.getElementById('slReconcileActualInput').value);
      if (!Number.isFinite(actual)) return;
      const btn = document.getElementById('slReconcileRunBtn');
      const resEl = document.getElementById('slReconcileResult');
      btn.disabled = true;
      btn.textContent = 'Checking...';
      resEl.className = 'rounded-xl p-3 text-xs space-y-2 border border-slate-200 dark:border-slate-700 bg-slate-50 dark:bg-[#0F172A]';
      resEl.textContent = 'Analyzing ledger, transfers, and unsettled paybacks...';
      try {
        const resp = await fetch('/api/reconcile-ai', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            accountName: activeReconcileAccount,
            ledgerBalance: activeReconcileLedgerBalance,
            actualBalance: actual,
            currency: getCurrency(),
            recentTransactions: transactions.slice(0, 60),
            transfers: state.transfers.slice(0, 40),
            pendingReimbursements: state.offsets.map(o => {
              const rec = (o.entries || []).reduce((s, e) => s + Number(e.amount || 0), 0);
              return { title: o.transactionTitle, pendingAmount: Math.max(0, Number(o.expectedRecovery || 0) - rec) };
            }).filter(x => x.pendingAmount > 0)
          })
        });
        const data = await resp.json();
        if (!resp.ok || !data.success) throw new Error(data.message || 'Check failed');
        resEl.className = `rounded-xl p-3 text-xs space-y-2 border ${data.matched ? 'bg-growth-mint-subtle/70 border-secondary/30 text-slate-900' : 'bg-alert-coral-subtle/70 border-alert-coral/30 text-slate-900'}`;
        resEl.innerHTML = `
          <p class="font-bold">${escapeHtml(data.summary)}</p>
          <ul class="space-y-1 list-disc pl-4">${(data.clues || []).map(c => `<li><strong>[${escapeHtml((c.confidence || '').toUpperCase())}]</strong> ${escapeHtml(c.title)} — ${escapeHtml(c.detail)}</li>`).join('')}</ul>
          <p class="text-[10.5px] italic text-slate-600">${escapeHtml(data.disclaimer || DISCLAIMER)}</p>
        `;
      } catch (err) {
        const diff = actual - activeReconcileLedgerBalance;
        resEl.innerHTML = `<p class="font-bold">Difference: ${diff >= 0 ? '+' : '-'}${getCurrency()} ${fmt(Math.abs(diff))}</p><p>${escapeHtml(err.message || 'Unable to reach AI endpoint right now.')}</p><p class="text-[10.5px] italic">${escapeHtml(DISCLAIMER)}</p>`;
      } finally {
        btn.disabled = false;
        btn.textContent = 'Ask AI';
      }
    },
    addHolding(e) {
      e.preventDefault();
      const symbol = document.getElementById('slStockSymbol').value.trim().toUpperCase();
      const currency = document.getElementById('slStockCurrency').value;
      const shares = Number(document.getElementById('slStockShares').value);
      const avgCost = Number(document.getElementById('slStockCost').value);
      if (!symbol || !Number.isFinite(shares) || shares < 0 || !Number.isFinite(avgCost) || avgCost < 0) return;
      const existing = state.holdings.find(h => h.symbol === symbol);
      if (existing) {
        existing.shares = shares;
        existing.avgCost = avgCost;
        existing.currency = currency;
      } else {
        state.holdings.unshift({ id: `stk_${Date.now()}`, symbol, name: symbol, shares, avgCost, currency, lastClosePrice: null });
      }
      document.getElementById('slStockSymbol').value = '';
      document.getElementById('slStockShares').value = '';
      document.getElementById('slStockCost').value = '';
      saveState();
      renderPortfolio();
    },
    deleteHolding(id) {
      state.holdings = state.holdings.filter(h => h.id !== id);
      saveState();
      renderPortfolio();
    },
    async syncEodPrices(force = false) {
      if (state.holdings.length === 0) return;
      const btn = document.getElementById('slSyncEodBtn');
      btn.disabled = true;
      btn.textContent = 'Syncing...';
      try {
        const resp = await fetch('/api/market-eod', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ symbols: state.holdings.map(h => h.symbol), force })
        });
        const data = await resp.json();
        if (resp.ok && data.success) {
          if (data.fxRates && Number(data.fxRates.USD_MYR) > 0) state.usdToMyrRate = Number(data.fxRates.USD_MYR);
          const map = {};
          (data.quotes || []).forEach(q => { if (q.ok) map[q.symbol] = q; });
          state.holdings = state.holdings.map(h => map[h.symbol]
            ? { ...h, name: map[h.symbol].name || h.name, currency: map[h.symbol].currency || h.currency, lastClosePrice: map[h.symbol].closePrice, previousClosePrice: map[h.symbol].previousClose }
            : h
          );
          state.lastEodSyncAt = new Date().toISOString();
          saveState();
          renderPortfolio();
        }
      } catch (_) {}
      btn.disabled = false;
      btn.textContent = 'Sync EOD';
    }
  };

  document.addEventListener('DOMContentLoaded', async () => {
    loadState();
    await hydrateLiveTransactions();
    renderAll();
    // Auto-sync EOD once per calendar day if holdings exist
    const today = new Date().toISOString().slice(0, 10);
    if (state.holdings.length > 0 && (!state.lastEodSyncAt || !state.lastEodSyncAt.startsWith(today))) {
      global.SmartLedger.syncEodPrices(false);
    }
  });
})(window);
