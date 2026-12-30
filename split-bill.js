/* ==========================================================================
   FinWise TNG-Style Split Bills Module (Mobile-First, Soft Light & Dark Mode)
   Supports:
   - Shared Equally (sen-exact rounding) & Split by Item (multi-assignee + SST)
   - Participants & Saved Groups persisted in localStorage
   - Split Bill Records with Pending/Paid status toggles & "Owed to You" tracker
   - Shareable WhatsApp-ready Reminder generator (Copy / Web Share API)
   - Accurate Ledger integration ("Record my share only" vs "I paid full bill")
   ========================================================================== */
(function (global) {
  const GROUPS_STORAGE_KEY = 'finwise_split_groups_v1';
  const RECORDS_STORAGE_KEY = 'finwise_split_records_v1';

  const DEFAULT_GROUPS = [
    { id: 'grp_utm_friends', name: 'UTM Friends', members: ['Me', 'Aiman', 'Mei Ling', 'Hafiz'], builtin: true },
    { id: 'grp_housemates', name: 'Housemates', members: ['Me', 'Daniel', 'Siti'], builtin: true }
  ];

  let state = {
    merchant: '',
    category: 'Food & Dining',
    date: '',
    currency: 'RM',
    total: 0,
    tax: 0,
    mode: 'equal', // 'equal' | 'item'
    ledgerMode: 'my_share', // 'my_share' | 'full_bill'
    participants: ['Me', 'Aiman'],
    items: [], // [{ id, name, price, assignees: ['Me'] }]
    activeGroupId: null
  };

  function getCurrency() {
    try {
      return localStorage.getItem('finwise_currency') || 'RM';
    } catch (_) {
      return 'RM';
    }
  }

  function todayStr() {
    const d = new Date();
    const y = d.getFullYear();
    const m = String(d.getMonth() + 1).padStart(2, '0');
    const day = String(d.getDate()).padStart(2, '0');
    return `${y}-${m}-${day}`;
  }

  function escapeHtml(str) {
    return String(str == null ? '' : str)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#39;');
  }

  function formatMoney(val) {
    const n = Number(val);
    return (Number.isFinite(n) ? n : 0).toFixed(2);
  }

  function loadGroups() {
    try {
      const raw = localStorage.getItem(GROUPS_STORAGE_KEY);
      if (raw) {
        const parsed = JSON.parse(raw);
        if (Array.isArray(parsed) && parsed.length > 0) return parsed;
      }
    } catch (_) {}
    return DEFAULT_GROUPS.map(g => ({ ...g, members: [...g.members] }));
  }

  function saveGroups(groups) {
    try {
      localStorage.setItem(GROUPS_STORAGE_KEY, JSON.stringify(groups));
    } catch (_) {}
  }

  function loadRecords() {
    try {
      const raw = localStorage.getItem(RECORDS_STORAGE_KEY);
      if (raw) {
        const parsed = JSON.parse(raw);
        if (Array.isArray(parsed)) return parsed;
      }
    } catch (_) {}
    return [];
  }

  function saveRecords(records) {
    try {
      localStorage.setItem(RECORDS_STORAGE_KEY, JSON.stringify(records));
    } catch (_) {}
    updateSplitHistoryBadges();
  }

  function showToast(message, type = 'success') {
    if (global.FWFeedback && typeof global.FWFeedback.showToast === 'function') {
      global.FWFeedback.showToast({ message, type });
      return;
    }
    const existing = document.getElementById('fwSplitToast');
    if (existing) existing.remove();
    const el = document.createElement('div');
    el.id = 'fwSplitToast';
    el.className = `fixed bottom-24 left-1/2 -translate-x-1/2 z-[120] px-4 py-2.5 rounded-xl text-xs font-bold shadow-xl border flex items-center gap-2 transition-all ${
      type === 'error'
        ? 'bg-rose-600 text-white border-rose-500'
        : 'bg-emerald-600 text-white border-emerald-500'
    }`;
    el.textContent = message;
    document.body.appendChild(el);
    setTimeout(() => el.remove(), 2800);
  }

  // Exact sen-based equal division so shares ALWAYS add up to exact total
  function splitSenEqually(totalSen, count) {
    if (count <= 0) return [];
    const base = Math.floor(totalSen / count);
    let rem = totalSen - base * count;
    const out = [];
    for (let i = 0; i < count; i++) {
      const extra = rem > 0 ? 1 : 0;
      if (rem > 0) rem -= 1;
      out.push(base + extra);
    }
    return out;
  }

  function computeBreakdown() {
    const people = state.participants.length > 0 ? state.participants : ['Me'];
    const itemsSubSen = state.items.reduce((s, it) => s + Math.round((Number(it.price) || 0) * 100), 0);
    const taxSen = Math.max(0, Math.round((Number(state.tax) || 0) * 100));
    const totalSen = state.mode === 'item'
      ? itemsSubSen + taxSen
      : Math.max(0, Math.round((Number(state.total) || 0) * 100));

    const map = {};
    people.forEach(p => {
      map[p] = { name: p, isMe: p === 'Me', subSen: 0, taxSen: 0, totalSen: 0, items: [] };
    });

    if (state.mode === 'equal') {
      const shares = splitSenEqually(totalSen, people.length);
      people.forEach((p, idx) => {
        map[p].subSen = shares[idx];
        map[p].totalSen = shares[idx];
        if (state.items.length > 0) {
          map[p].items = state.items.map(it => it.name);
        }
      });
    } else {
      // Split by Item: divide each item evenly among its assigned people (if none assigned, split evenly across all)
      state.items.forEach(it => {
        const priceSen = Math.max(0, Math.round((Number(it.price) || 0) * 100));
        const validAssignees = (it.assignees || []).filter(a => people.includes(a));
        const targetPeople = validAssignees.length > 0 ? validAssignees : people;
        const parts = splitSenEqually(priceSen, targetPeople.length);
        targetPeople.forEach((p, idx) => {
          map[p].subSen += parts[idx];
          const label = targetPeople.length > 1
            ? `${it.name} (1/${targetPeople.length})`
            : it.name;
          map[p].items.push(label);
        });
      });

      // Proportionally distribute SST / service charge with exact sen reconciliation
      if (taxSen > 0) {
        const subTotalAll = people.reduce((s, p) => s + map[p].subSen, 0);
        if (subTotalAll > 0) {
          let allocatedTax = 0;
          const remainders = [];
          people.forEach(p => {
            const exact = (taxSen * map[p].subSen) / subTotalAll;
            const floored = Math.floor(exact);
            map[p].taxSen = floored;
            allocatedTax += floored;
            remainders.push({ p, frac: exact - floored });
          });
          let left = taxSen - allocatedTax;
          remainders.sort((a, b) => b.frac - a.frac);
          for (let i = 0; i < remainders.length && left > 0; i++) {
            map[remainders[i].p].taxSen += 1;
            left -= 1;
          }
        } else {
          const equalTax = splitSenEqually(taxSen, people.length);
          people.forEach((p, idx) => {
            map[p].taxSen = equalTax[idx];
          });
        }
      }

      people.forEach(p => {
        map[p].totalSen = map[p].subSen + map[p].taxSen;
      });
    }

    const list = people.map(p => ({
      name: p,
      isMe: p === 'Me',
      amount: map[p].totalSen / 100,
      subtotal: map[p].subSen / 100,
      tax: map[p].taxSen / 100,
      items: map[p].items
    }));

    const myEntry = list.find(x => x.isMe) || list[0];
    const owedToMe = list
      .filter(x => !x.isMe)
      .reduce((s, x) => s + Math.round(x.amount * 100), 0) / 100;

    return {
      total: totalSen / 100,
      itemsSubtotal: itemsSubSen / 100,
      tax: taxSen / 100,
      myShare: myEntry ? myEntry.amount : 0,
      owedToMe,
      shares: list
    };
  }

  function ensureModalRoot() {
    let modal = document.getElementById('fwSplitBillModal');
    if (modal) return modal;

    modal = document.createElement('div');
    modal.id = 'fwSplitBillModal';
    modal.className = 'hidden fixed inset-0 z-[95] bg-slate-950/65 backdrop-blur-sm flex items-end sm:items-center justify-center sm:p-4';
    modal.setAttribute('role', 'dialog');
    modal.setAttribute('aria-modal', 'true');
    modal.setAttribute('aria-labelledby', 'fwSplitModalTitle');
    modal.addEventListener('click', (e) => {
      if (e.target === modal) closeModal();
    });
    document.body.appendChild(modal);
    return modal;
  }

  function ensureHistoryRoot() {
    let modal = document.getElementById('fwSplitHistoryModal');
    if (modal) return modal;

    modal = document.createElement('div');
    modal.id = 'fwSplitHistoryModal';
    modal.className = 'hidden fixed inset-0 z-[95] bg-slate-950/65 backdrop-blur-sm flex items-end sm:items-center justify-center sm:p-4';
    modal.setAttribute('role', 'dialog');
    modal.setAttribute('aria-modal', 'true');
    modal.setAttribute('aria-labelledby', 'fwSplitHistoryTitle');
    modal.addEventListener('click', (e) => {
      if (e.target === modal) closeHistory();
    });
    document.body.appendChild(modal);
    return modal;
  }

  function open(config = {}) {
    const curr = config.currency || getCurrency();
    const rawItems = Array.isArray(config.items) && config.items.length > 0
      ? config.items
      : [{ name: config.merchant || 'Purchase', price: Number(config.total) || 0 }];

    const itemsSum = rawItems.reduce((s, it) => s + (Number(it.price) || 0), 0);
    const totalVal = Number(config.total) > 0 ? Number(config.total) : itemsSum;
    const inferredTax = config.tax != null
      ? Math.max(0, Number(config.tax) || 0)
      : (totalVal - itemsSum > 0.009 ? Number((totalVal - itemsSum).toFixed(2)) : 0);

    const groups = loadGroups();
    const defaultParticipants = state.participants && state.participants.length >= 2
      ? [...state.participants]
      : (groups[0] && groups[0].members.length >= 2 ? groups[0].members.slice(0, 3) : ['Me', 'Aiman']);

    state = {
      merchant: String(config.merchant || 'Shared Receipt').trim(),
      category: String(config.category || 'Food & Dining').trim(),
      date: config.date || todayStr(),
      currency: curr,
      total: Number(totalVal.toFixed(2)),
      tax: inferredTax,
      mode: rawItems.length > 1 ? 'item' : 'equal',
      ledgerMode: 'my_share',
      participants: defaultParticipants.includes('Me') ? defaultParticipants : ['Me', ...defaultParticipants],
      items: rawItems.map((it, idx) => ({
        id: 'it_' + idx,
        name: String(it.name || it.item_name || `Item ${idx + 1}`).trim(),
        price: Number(Number(it.price || 0).toFixed(2)),
        assignees: ['Me']
      })),
      activeGroupId: null
    };

    const modal = ensureModalRoot();
    modal.classList.remove('hidden');
    renderModal();
  }

  function closeModal() {
    const modal = document.getElementById('fwSplitBillModal');
    if (!modal || modal.classList.contains('hidden')) return;
    if (global.matchMedia && global.matchMedia('(prefers-reduced-motion: reduce)').matches) {
      modal.classList.add('hidden');
      return;
    }
    modal.classList.add('fw-modal-closing');
    setTimeout(() => {
      modal.classList.add('hidden');
      modal.classList.remove('fw-modal-closing');
    }, 150);
  }

  function setMode(mode) {
    state.mode = mode === 'item' ? 'item' : 'equal';
    if (state.mode === 'equal') {
      const itemsSub = state.items.reduce((s, it) => s + (Number(it.price) || 0), 0);
      if (itemsSub > 0) {
        state.total = Number((itemsSub + (Number(state.tax) || 0)).toFixed(2));
      }
    }
    renderModal();
  }

  function setLedgerMode(mode) {
    state.ledgerMode = mode === 'full_bill' ? 'full_bill' : 'my_share';
    renderModal();
  }

  function applyGroup(groupId) {
    const groups = loadGroups();
    const grp = groups.find(g => g.id === groupId);
    if (!grp) return;
    state.activeGroupId = groupId;
    const unique = [];
    ['Me', ...grp.members].forEach(m => {
      const clean = String(m || '').trim();
      if (clean && !unique.includes(clean)) unique.push(clean);
    });
    state.participants = unique;
    // Keep valid assignees only
    state.items.forEach(it => {
      it.assignees = it.assignees.filter(a => state.participants.includes(a));
      if (it.assignees.length === 0) it.assignees = ['Me'];
    });
    renderModal();
  }

  function addParticipant() {
    const input = document.getElementById('fwSplitAddFriendInput');
    if (!input) return;
    const name = input.value.replace(/[<>]/g, '').trim();
    if (!name) return;
    if (state.participants.some(p => p.toLowerCase() === name.toLowerCase())) {
      showToast(`${name} is already in this split`, 'error');
      return;
    }
    state.participants.push(name);
    state.activeGroupId = null;
    input.value = '';
    renderModal();
  }

  function removeParticipant(name) {
    if (name === 'Me') return;
    state.participants = state.participants.filter(p => p !== name);
    state.activeGroupId = null;
    state.items.forEach(it => {
      it.assignees = it.assignees.filter(a => a !== name);
    });
    renderModal();
  }

  function saveCurrentAsGroup() {
    if (state.participants.length < 2) {
      showToast('Add at least one friend before saving a group.', 'error');
      return;
    }
    const groupName = window.prompt('Save current participants as group name:', 'Dinner Crew');
    if (!groupName || !groupName.trim()) return;
    const cleanName = groupName.replace(/[<>]/g, '').trim().slice(0, 28);
    const groups = loadGroups();
    const newGrp = {
      id: 'grp_' + Date.now(),
      name: cleanName,
      members: [...state.participants],
      builtin: false
    };
    groups.push(newGrp);
    saveGroups(groups);
    state.activeGroupId = newGrp.id;
    showToast(`Saved group "${cleanName}"!`);
    renderModal();
  }

  function deleteGroup(groupId, evt) {
    if (evt) evt.stopPropagation();
    const groups = loadGroups().filter(g => g.id !== groupId);
    saveGroups(groups);
    if (state.activeGroupId === groupId) state.activeGroupId = null;
    renderModal();
  }

  function toggleItemAssignee(itemId, person) {
    const item = state.items.find(it => it.id === itemId);
    if (!item) return;
    if (item.assignees.includes(person)) {
      item.assignees = item.assignees.filter(a => a !== person);
    } else {
      item.assignees.push(person);
    }
    renderModal();
  }

  function assignAllToItem(itemId) {
    const item = state.items.find(it => it.id === itemId);
    if (!item) return;
    const allSelected = state.participants.every(p => item.assignees.includes(p));
    item.assignees = allSelected ? ['Me'] : [...state.participants];
    renderModal();
  }

  function updateTax(val) {
    const parsed = parseFloat(val);
    state.tax = Number.isFinite(parsed) && parsed >= 0 ? parsed : 0;
    const itemsSub = state.items.reduce((s, it) => s + (Number(it.price) || 0), 0);
    state.total = Number((itemsSub + state.tax).toFixed(2));
    renderModalSummaryOnly();
  }

  function renderModalSummaryOnly() {
    const bd = computeBreakdown();
    const curr = state.currency;
    const totalPill = document.getElementById('fwSplitHeaderTotal');
    if (totalPill) totalPill.textContent = `${curr} ${formatMoney(bd.total)}`;
    const listEl = document.getElementById('fwSplitSharesSummary');
    if (listEl) listEl.innerHTML = buildSharesSummaryHtml(bd, curr);
    const confirmBtn = document.getElementById('fwSplitConfirmBtn');
    if (confirmBtn) {
      const recAmt = state.ledgerMode === 'my_share' ? bd.myShare : bd.total;
      confirmBtn.innerHTML = `
        <span class="material-symbols-outlined text-[18px]">check_circle</span>
        <span>Confirm Split &amp; Record ${escapeHtml(curr)} ${formatMoney(recAmt)}</span>
      `;
    }
  }

  function buildSharesSummaryHtml(bd, curr) {
    return bd.shares.map(s => `
      <div class="flex items-center justify-between gap-2 py-2 border-b last:border-b-0 border-slate-100 dark:border-slate-800">
        <div class="min-w-0 flex-1">
          <div class="flex items-center gap-1.5">
            <span class="w-6 h-6 rounded-full text-[10px] font-bold flex items-center justify-center shrink-0 ${
              s.isMe
                ? 'bg-primary text-white dark:bg-blue-600'
                : 'bg-slate-200 dark:bg-slate-700 text-slate-700 dark:text-slate-200'
            }">${escapeHtml(s.name.charAt(0).toUpperCase())}</span>
            <span class="text-xs font-bold text-slate-900 dark:text-slate-100 truncate">${escapeHtml(s.name)}</span>
            ${s.isMe ? `<span class="px-1.5 py-0.5 rounded-full bg-emerald-100 dark:bg-emerald-950/60 text-emerald-700 dark:text-emerald-300 text-[9px] font-bold">You</span>` : ''}
          </div>
          ${state.mode === 'item' && s.items.length > 0
            ? `<p class="text-[10px] text-slate-500 dark:text-slate-400 truncate mt-0.5 pl-7">${escapeHtml(s.items.join(', '))}${s.tax > 0 ? ` + ${curr} ${formatMoney(s.tax)} tax` : ''}</p>`
            : ''}
        </div>
        <span class="text-xs font-extrabold tabular-nums text-primary dark:text-blue-300 shrink-0">${escapeHtml(curr)} ${formatMoney(s.amount)}</span>
      </div>
    `).join('');
  }

  function renderModal() {
    const modal = ensureModalRoot();
    const groups = loadGroups();
    const bd = computeBreakdown();
    const curr = state.currency;
    const recordAmount = state.ledgerMode === 'my_share' ? bd.myShare : bd.total;
    const unassignedCount = state.mode === 'item'
      ? state.items.filter(it => it.assignees.filter(a => state.participants.includes(a)).length === 0).length
      : 0;

    modal.innerHTML = `
      <div class="w-full max-w-md max-h-[90vh] bg-white dark:bg-[#0F172A] rounded-t-3xl sm:rounded-2xl border border-slate-200 dark:border-slate-700/80 shadow-2xl flex flex-col overflow-hidden"
        onclick="event.stopPropagation()">

        <!-- Solid Sticky Modal Header -->
        <div class="fw-modal-header shrink-0 px-4 py-3.5 bg-white dark:bg-[#0F172A] border-b border-slate-200 dark:border-slate-800 flex items-center justify-between gap-2">
          <div class="flex items-center gap-2.5 min-w-0">
            <div class="w-9 h-9 rounded-xl bg-primary/10 dark:bg-blue-600/20 text-primary dark:text-blue-300 flex items-center justify-center shrink-0">
              <span class="material-symbols-outlined text-[20px]">call_split</span>
            </div>
            <div class="min-w-0">
              <h3 id="fwSplitModalTitle" class="text-sm font-extrabold text-slate-900 dark:text-slate-100 leading-tight truncate">Split Bill</h3>
              <p class="text-[11px] text-slate-500 dark:text-slate-400 truncate">${escapeHtml(state.merchant)} · <span id="fwSplitHeaderTotal" class="font-bold text-primary dark:text-blue-300">${escapeHtml(curr)} ${formatMoney(bd.total)}</span></p>
            </div>
          </div>
          <button type="button" onclick="FinWiseSplitBill.close()" aria-label="Close Split Bill"
            class="w-8 h-8 rounded-full flex items-center justify-center text-slate-500 hover:text-slate-800 dark:text-slate-300 dark:hover:text-white hover:bg-slate-100 dark:hover:bg-slate-800 transition-colors shrink-0">
            <span class="material-symbols-outlined text-[20px]">close</span>
          </button>
        </div>

        <!-- Scrollable Body -->
        <div class="flex-1 min-h-0 overflow-y-auto fw-modal-scroll px-4 py-3.5 space-y-4">

          <!-- 1. Split Mode Toggle (Shared Equally | Split by Item) -->
          <div class="p-1 rounded-xl bg-slate-100 dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 grid grid-cols-2 gap-1">
            <button type="button" onclick="FinWiseSplitBill.setMode('equal')"
              class="py-2 px-3 rounded-lg text-xs font-bold transition-all flex items-center justify-center gap-1.5 ${
                state.mode === 'equal'
                  ? 'bg-primary dark:bg-blue-600 text-white shadow-xs'
                  : 'text-slate-600 dark:text-slate-300 hover:text-slate-900 dark:hover:text-white'
              }">
              <span class="material-symbols-outlined text-[15px]">balance</span>
              <span>Shared Equally</span>
            </button>
            <button type="button" onclick="FinWiseSplitBill.setMode('item')"
              class="py-2 px-3 rounded-lg text-xs font-bold transition-all flex items-center justify-center gap-1.5 ${
                state.mode === 'item'
                  ? 'bg-primary dark:bg-blue-600 text-white shadow-xs'
                  : 'text-slate-600 dark:text-slate-300 hover:text-slate-900 dark:hover:text-white'
              }">
              <span class="material-symbols-outlined text-[15px]">receipt_long</span>
              <span>Split by Item</span>
            </button>
          </div>

          <!-- 2. Saved Groups & Participants -->
          <div class="space-y-2.5 rounded-2xl bg-slate-50 dark:bg-[#131C31] border border-slate-200/80 dark:border-slate-800 p-3">
            <div class="flex items-center justify-between gap-2">
              <span class="text-[11px] font-extrabold uppercase tracking-wider text-slate-600 dark:text-slate-300">Participants (${state.participants.length})</span>
              <button type="button" onclick="FinWiseSplitBill.saveCurrentAsGroup()"
                class="text-[11px] font-bold text-primary dark:text-blue-400 hover:underline flex items-center gap-0.5">
                <span class="material-symbols-outlined text-[14px]">group_add</span>
                <span>Save Group</span>
              </button>
            </div>

            <!-- Saved Group Quick Pills -->
            <div class="flex items-center gap-1.5 overflow-x-auto scrollbar-none pb-0.5">
              ${groups.map(g => `
                <button type="button" onclick="FinWiseSplitBill.applyGroup('${escapeHtml(g.id)}')"
                  class="shrink-0 inline-flex items-center gap-1 px-2.5 py-1 rounded-full text-[11px] font-semibold border transition-colors ${
                    state.activeGroupId === g.id
                      ? 'bg-primary dark:bg-blue-600 text-white border-primary dark:border-blue-500'
                      : 'bg-white dark:bg-[#0F172A] text-slate-700 dark:text-slate-200 border-slate-200 dark:border-slate-700 hover:border-primary/50'
                  }">
                  <span class="material-symbols-outlined text-[13px]">groups</span>
                  <span>${escapeHtml(g.name)}</span>
                  ${!g.builtin ? `<span onclick="FinWiseSplitBill.deleteGroup('${escapeHtml(g.id)}', event)" class="ml-0.5 opacity-70 hover:opacity-100 font-bold" title="Remove group">×</span>` : ''}
                </button>
              `).join('')}
            </div>

            <!-- Active Participant Chips -->
            <div class="flex flex-wrap gap-1.5">
              ${state.participants.map(p => `
                <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-xs font-semibold ${
                  p === 'Me'
                    ? 'bg-primary/10 dark:bg-blue-600/25 text-primary dark:text-blue-300 border border-primary/25 dark:border-blue-500/40'
                    : 'bg-white dark:bg-[#0F172A] text-slate-800 dark:text-slate-100 border border-slate-200 dark:border-slate-700'
                }">
                  <span>${escapeHtml(p)}</span>
                  ${p !== 'Me'
                    ? `<button type="button" onclick="FinWiseSplitBill.removeParticipant('${escapeHtml(p).replace(/'/g, "\\'")}')" aria-label="Remove ${escapeHtml(p)}" class="text-slate-400 hover:text-rose-500 leading-none font-bold">×</button>`
                    : ''}
                </span>
              `).join('')}
            </div>

            <!-- Add Friend Input -->
            <div class="flex items-center gap-1.5">
              <input id="fwSplitAddFriendInput" type="text" placeholder="Add friend name (e.g. Sarah)..."
                onkeydown="if(event.key==='Enter'){event.preventDefault();FinWiseSplitBill.addParticipant();}"
                class="flex-1 min-w-0 h-9 px-3 rounded-xl bg-white dark:bg-[#0F172A] border border-slate-200 dark:border-slate-700 text-xs font-medium text-slate-900 dark:text-slate-100 outline-none focus:border-primary dark:focus:border-blue-400">
              <button type="button" onclick="FinWiseSplitBill.addParticipant()"
                class="h-9 px-3 rounded-xl bg-primary dark:bg-blue-600 text-white text-xs font-bold hover:bg-primary-container dark:hover:bg-blue-500 shrink-0 active:scale-95 transition-all">
                + Add
              </button>
            </div>
          </div>

          <!-- 3. Itemized Assignment Section (Split by Item Mode) -->
          ${state.mode === 'item' ? `
            <div class="space-y-2.5">
              <div class="flex items-center justify-between gap-2">
                <span class="text-[11px] font-extrabold uppercase tracking-wider text-slate-600 dark:text-slate-300">Assign Scanned Items</span>
                ${unassignedCount > 0
                  ? `<span class="text-[10px] font-bold text-amber-600 dark:text-amber-300">${unassignedCount} unassigned → split evenly</span>`
                  : `<span class="text-[10px] font-semibold text-emerald-600 dark:text-emerald-400">Tap names to share items</span>`}
              </div>
              <div class="space-y-2">
                ${state.items.map(it => {
                  const allSelected = state.participants.every(p => it.assignees.includes(p));
                  return `
                    <div class="rounded-xl bg-slate-50 dark:bg-[#131C31] border border-slate-200/80 dark:border-slate-800 p-2.5 space-y-2">
                      <div class="flex items-center justify-between gap-2">
                        <span class="text-xs font-bold text-slate-900 dark:text-slate-100 truncate">${escapeHtml(it.name)}</span>
                        <div class="flex items-center gap-2 shrink-0">
                          <span class="text-xs font-extrabold tabular-nums text-primary dark:text-blue-300">${escapeHtml(curr)} ${formatMoney(it.price)}</span>
                          <button type="button" onclick="FinWiseSplitBill.assignAllToItem('${escapeHtml(it.id)}')"
                            class="px-2 py-0.5 rounded-md text-[10px] font-bold border transition-colors ${
                              allSelected
                                ? 'bg-emerald-600 text-white border-emerald-600'
                                : 'bg-white dark:bg-[#0F172A] text-slate-600 dark:text-slate-300 border-slate-200 dark:border-slate-700'
                            }">All</button>
                        </div>
                      </div>
                      <div class="flex flex-wrap gap-1.5">
                        ${state.participants.map(p => {
                          const active = it.assignees.includes(p);
                          return `
                            <button type="button" onclick="FinWiseSplitBill.toggleItemAssignee('${escapeHtml(it.id)}', '${escapeHtml(p).replace(/'/g, "\\'")}')"
                              class="px-2.5 py-1 rounded-full text-[11px] font-semibold border transition-all active:scale-95 ${
                                active
                                  ? 'bg-primary dark:bg-blue-600 text-white border-primary dark:border-blue-500 shadow-2xs'
                                  : 'bg-white dark:bg-[#0F172A] text-slate-600 dark:text-slate-300 border-slate-200 dark:border-slate-700'
                              }">
                              ${active ? '✓ ' : ''}${escapeHtml(p)}
                            </button>
                          `;
                        }).join('')}
                      </div>
                    </div>
                  `;
                }).join('')}
              </div>

              <!-- Optional SST / Service Charge (Proportional Split) -->
              <div class="rounded-xl bg-slate-50 dark:bg-[#131C31] border border-slate-200/80 dark:border-slate-800 px-3 py-2 flex items-center justify-between gap-3">
                <div class="min-w-0">
                  <p class="text-xs font-bold text-slate-800 dark:text-slate-200">SST / Service Charge</p>
                  <p class="text-[10px] text-slate-500 dark:text-slate-400">Split proportionally by item subtotal</p>
                </div>
                <div class="flex items-center gap-1 shrink-0">
                  <span class="text-xs font-bold text-slate-500 dark:text-slate-400">${escapeHtml(curr)}</span>
                  <input type="number" step="0.01" min="0" value="${formatMoney(state.tax)}"
                    oninput="FinWiseSplitBill.updateTax(this.value)"
                    aria-label="SST or Service Charge amount"
                    class="w-20 h-8 px-2 rounded-lg bg-white dark:bg-[#0F172A] border border-slate-200 dark:border-slate-700 text-xs font-bold text-right tabular-nums text-slate-900 dark:text-slate-100 outline-none focus:border-primary">
                </div>
              </div>
            </div>
          ` : ''}

          <!-- 4. Live Per-Person Breakdown -->
          <div class="rounded-2xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 px-3.5 py-2.5">
            <div class="flex items-center justify-between gap-2 pb-1.5 border-b border-slate-100 dark:border-slate-800">
              <span class="text-[11px] font-extrabold uppercase tracking-wider text-slate-600 dark:text-slate-300">Exact Share Breakdown</span>
              <span class="text-[10px] font-bold text-emerald-600 dark:text-emerald-400">Sen-exact · ${escapeHtml(curr)} ${formatMoney(bd.total)}</span>
            </div>
            <div id="fwSplitSharesSummary">
              ${buildSharesSummaryHtml(bd, curr)}
            </div>
          </div>

          <!-- 5. Ledger & Balance Choice -->
          <div class="space-y-2">
            <span class="text-[11px] font-extrabold uppercase tracking-wider text-slate-600 dark:text-slate-300">Ledger &amp; Balance Integration</span>
            <div class="grid grid-cols-1 gap-2">
              <button type="button" onclick="FinWiseSplitBill.setLedgerMode('my_share')"
                class="w-full text-left p-3 rounded-xl border transition-all flex items-start gap-2.5 ${
                  state.ledgerMode === 'my_share'
                    ? 'bg-primary/5 dark:bg-blue-600/15 border-primary dark:border-blue-500'
                    : 'bg-white dark:bg-[#131C31] border-slate-200 dark:border-slate-800'
                }">
                <span class="mt-0.5 w-4 h-4 rounded-full border-2 flex items-center justify-center shrink-0 ${
                  state.ledgerMode === 'my_share'
                    ? 'border-primary dark:border-blue-400'
                    : 'border-slate-300 dark:border-slate-600'
                }">
                  ${state.ledgerMode === 'my_share' ? '<span class="w-2 h-2 rounded-full bg-primary dark:bg-blue-400"></span>' : ''}
                </span>
                <div class="min-w-0 flex-1">
                  <div class="flex items-center justify-between gap-2">
                    <span class="text-xs font-bold text-slate-900 dark:text-slate-100">Record my share only</span>
                    <span class="text-xs font-extrabold tabular-nums text-primary dark:text-blue-300">${escapeHtml(curr)} ${formatMoney(bd.myShare)}</span>
                  </div>
                  <p class="text-[10px] text-slate-500 dark:text-slate-400 mt-0.5">Logs only your share as an expense so your personal budget stays accurate.</p>
                </div>
              </button>

              <button type="button" onclick="FinWiseSplitBill.setLedgerMode('full_bill')"
                class="w-full text-left p-3 rounded-xl border transition-all flex items-start gap-2.5 ${
                  state.ledgerMode === 'full_bill'
                    ? 'bg-primary/5 dark:bg-blue-600/15 border-primary dark:border-blue-500'
                    : 'bg-white dark:bg-[#131C31] border-slate-200 dark:border-slate-800'
                }">
                <span class="mt-0.5 w-4 h-4 rounded-full border-2 flex items-center justify-center shrink-0 ${
                  state.ledgerMode === 'full_bill'
                    ? 'border-primary dark:border-blue-400'
                    : 'border-slate-300 dark:border-slate-600'
                }">
                  ${state.ledgerMode === 'full_bill' ? '<span class="w-2 h-2 rounded-full bg-primary dark:bg-blue-400"></span>' : ''}
                </span>
                <div class="min-w-0 flex-1">
                  <div class="flex items-center justify-between gap-2">
                    <span class="text-xs font-bold text-slate-900 dark:text-slate-100">I paid full bill (track owed)</span>
                    <span class="text-xs font-extrabold tabular-nums text-emerald-600 dark:text-emerald-400">${escapeHtml(curr)} ${formatMoney(bd.total)}</span>
                  </div>
                  <p class="text-[10px] text-slate-500 dark:text-slate-400 mt-0.5">Logs full bill and tracks <strong>${escapeHtml(curr)} ${formatMoney(bd.owedToMe)}</strong> as "Owed to You" until friends pay.</p>
                </div>
              </button>
            </div>
          </div>

        </div>

        <!-- Solid Sticky Footer (iOS Safari safe bottom clearance) -->
        <div class="fw-modal-footer shrink-0 px-4 pt-3 pb-[calc(0.875rem+env(safe-area-inset-bottom,16px))] sm:py-3 bg-white dark:bg-[#0F172A] border-t border-slate-200 dark:border-slate-800 flex items-center gap-2">
          <button type="button" onclick="FinWiseSplitBill.close()"
            class="px-4 py-2.5 rounded-xl bg-slate-100 dark:bg-slate-800 text-slate-700 dark:text-slate-200 text-xs font-bold hover:bg-slate-200 dark:hover:bg-slate-700 transition-colors">
            Cancel
          </button>
          <button id="fwSplitConfirmBtn" type="button" onclick="FinWiseSplitBill.confirmSplit()"
            class="flex-1 py-2.5 px-4 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white text-xs font-bold shadow-sm flex items-center justify-center gap-1.5 active:scale-[0.99] transition-all">
            <span class="material-symbols-outlined text-[18px]">check_circle</span>
            <span>Confirm Split &amp; Record ${escapeHtml(curr)} ${formatMoney(recordAmount)}</span>
          </button>
        </div>

      </div>
    `;
  }

  async function confirmSplit() {
    const bd = computeBreakdown();
    const recordId = 'split_' + Date.now();
    const record = {
      id: recordId,
      merchant: state.merchant,
      category: state.category,
      date: state.date || todayStr(),
      currency: state.currency,
      total: bd.total,
      tax: bd.tax,
      mode: state.mode,
      ledgerMode: state.ledgerMode,
      items: state.items.map(it => ({ ...it, assignees: [...it.assignees] })),
      participants: bd.shares.map(s => ({
        name: s.name,
        isMe: s.isMe,
        amount: s.amount,
        items: s.items,
        status: s.isMe ? 'paid' : 'pending'
      })),
      createdAt: new Date().toISOString()
    };

    const records = loadRecords();
    records.unshift(record);
    saveRecords(records);

    closeModal();

    // Record accurate expense in FinWise ledger
    const amountToLog = record.ledgerMode === 'my_share' ? bd.myShare : bd.total;
    const txLabel = record.ledgerMode === 'my_share'
      ? `${record.merchant} (My Split Share · ${record.participants.length} pax)`
      : `${record.merchant} (Split Bill Paid · ${record.participants.length} pax)`;

    if (typeof global.aiConfirmExpense === 'function') {
      try {
        await global.aiConfirmExpense(txLabel, amountToLog, record.category);
      } catch (e) {
        console.warn('Split bill ledger sync notice:', e);
      }
    }

    appendRecordCardToChat(record);
    showToast(`Split bill created! Recorded ${record.currency} ${formatMoney(amountToLog)} to ledger.`);
  }

  function computeRecordStats(record) {
    const friends = (record.participants || []).filter(p => !p.isMe);
    const pendingFriends = friends.filter(p => p.status !== 'paid');
    const pendingSen = pendingFriends.reduce((s, p) => s + Math.round((Number(p.amount) || 0) * 100), 0);
    const settledAll = pendingFriends.length === 0;
    return {
      owedPending: pendingSen / 100,
      pendingCount: pendingFriends.length,
      settledAll
    };
  }

  function buildRecordCardInnerHtml(record) {
    const curr = record.currency || getCurrency();
    const stats = computeRecordStats(record);
    const myEntry = (record.participants || []).find(p => p.isMe);
    const loggedAmt = record.ledgerMode === 'my_share' ? (myEntry ? myEntry.amount : record.total) : record.total;

    return `
      <div class="flex items-center justify-between gap-2 mb-2">
        <div class="flex items-center gap-1.5 min-w-0">
          <span class="material-symbols-outlined text-[16px] text-primary dark:text-blue-300 shrink-0">call_split</span>
          <span class="text-xs font-extrabold text-slate-900 dark:text-slate-100 truncate">Split Bill · ${escapeHtml(record.merchant)}</span>
        </div>
        <span class="px-2 py-0.5 rounded-full text-[9px] font-bold shrink-0 whitespace-nowrap ${
          stats.settledAll
            ? 'bg-emerald-100 dark:bg-emerald-950/60 text-emerald-700 dark:text-emerald-300'
            : 'bg-amber-100 dark:bg-amber-950/60 text-amber-800 dark:text-amber-300'
        }">
          ${stats.settledAll ? '✓ All Settled' : `${stats.pendingCount} Pending`}
        </span>
      </div>

      <div class="flex flex-wrap items-center justify-between gap-2 p-2 rounded-xl bg-slate-50 dark:bg-[#0F172A] border border-slate-100 dark:border-slate-800 mb-2.5 text-[11px]">
        <div>
          <span class="text-slate-500 dark:text-slate-400">Total:</span>
          <span class="font-extrabold text-slate-900 dark:text-slate-100 ml-1">${escapeHtml(curr)} ${formatMoney(record.total)}</span>
          <span class="text-slate-400 mx-1">·</span>
          <span class="text-slate-500 dark:text-slate-400">Logged:</span>
          <span class="font-bold text-primary dark:text-blue-300 ml-0.5">${escapeHtml(curr)} ${formatMoney(loggedAmt)}</span>
        </div>
        ${record.ledgerMode === 'full_bill' ? `
          <span class="px-2 py-0.5 rounded-full text-[10px] font-bold ${
            stats.owedPending > 0
              ? 'bg-amber-100 dark:bg-amber-950/70 text-amber-800 dark:text-amber-300'
              : 'bg-emerald-100 dark:bg-emerald-950/70 text-emerald-700 dark:text-emerald-300'
          }">
            Owed to You: ${escapeHtml(curr)} ${formatMoney(stats.owedPending)}
          </span>
        ` : ''}
      </div>

      <div class="space-y-1.5 mb-3">
        ${(record.participants || []).map(p => {
          const isPaid = p.status === 'paid';
          return `
            <div class="flex items-center justify-between gap-2 py-1.5 px-2 rounded-xl bg-slate-50/70 dark:bg-[#0F172A]/80 border border-slate-100 dark:border-slate-800">
              <div class="min-w-0 flex-1">
                <div class="flex items-center gap-1.5">
                  <span class="text-xs font-bold text-slate-900 dark:text-slate-100 truncate">${escapeHtml(p.name)}</span>
                  <span class="px-1.5 py-0.5 rounded-full text-[9px] font-bold ${
                    isPaid
                      ? 'bg-emerald-100 dark:bg-emerald-950/70 text-emerald-700 dark:text-emerald-300'
                      : 'bg-amber-100 dark:bg-amber-950/70 text-amber-800 dark:text-amber-300'
                  }">${isPaid ? 'Paid' : 'Pending'}</span>
                </div>
                ${Array.isArray(p.items) && p.items.length > 0 && record.mode === 'item'
                  ? `<p class="text-[10px] text-slate-500 dark:text-slate-400 truncate mt-0.5">${escapeHtml(p.items.join(', '))}</p>`
                  : ''}
              </div>
              <div class="flex items-center gap-2 shrink-0">
                <span class="text-xs font-extrabold tabular-nums text-slate-900 dark:text-slate-100">${escapeHtml(curr)} ${formatMoney(p.amount)}</span>
                ${!p.isMe ? `
                  <button type="button" onclick="FinWiseSplitBill.togglePaid('${escapeHtml(record.id)}', '${escapeHtml(p.name).replace(/'/g, "\\'")}')"
                    class="px-2 py-1 rounded-lg text-[10px] font-bold transition-colors active:scale-95 ${
                      isPaid
                        ? 'bg-slate-200 dark:bg-slate-700 text-slate-700 dark:text-slate-200 hover:bg-slate-300 dark:hover:bg-slate-600'
                        : 'bg-emerald-600 text-white hover:bg-emerald-500'
                    }">
                    ${isPaid ? 'Undo' : 'Mark as Paid'}
                  </button>
                ` : ''}
              </div>
            </div>
          `;
        }).join('')}
      </div>

      <div class="grid grid-cols-2 gap-1.5">
        <button type="button" onclick="FinWiseSplitBill.shareReminder('${escapeHtml(record.id)}')"
          class="py-2 px-2.5 rounded-xl bg-primary dark:bg-blue-600 text-white text-[11px] font-bold hover:bg-primary-container dark:hover:bg-blue-500 transition-colors flex items-center justify-center gap-1 active:scale-95">
          <span class="material-symbols-outlined text-[15px]">share</span>
          <span>Copy / Share Reminder</span>
        </button>
        <button type="button" onclick="FinWiseSplitBill.openHistory()"
          class="py-2 px-2.5 rounded-xl bg-slate-100 dark:bg-slate-800 text-slate-700 dark:text-slate-200 text-[11px] font-bold hover:bg-slate-200 dark:hover:bg-slate-700 transition-colors flex items-center justify-center gap-1 active:scale-95">
          <span class="material-symbols-outlined text-[15px]">receipt_long</span>
          <span>All Split Bills</span>
        </button>
      </div>
    `;
  }

  function appendRecordCardToChat(record) {
    const body = document.getElementById('aiChatBody');
    if (!body) return;
    const wrapper = document.createElement('div');
    wrapper.className = 'flex gap-2 items-start';
    wrapper.innerHTML = `
      <div class="w-8 h-8 rounded-full bg-gradient-to-br from-emerald-500 to-teal-600 flex items-center justify-center shrink-0 shadow-sm mt-0.5 text-white">
        <span class="material-symbols-outlined text-[16px]">call_split</span>
      </div>
      <div data-split-card="${escapeHtml(record.id)}" class="flex-1 max-w-[88%] bg-white dark:bg-[#131C31] rounded-2xl rounded-bl-md p-3.5 shadow-sm border border-slate-200 dark:border-slate-700/80">
        ${buildRecordCardInnerHtml(record)}
      </div>
    `;
    body.appendChild(wrapper);
    body.scrollTop = body.scrollHeight;
  }

  function togglePaid(recordId, personName) {
    const records = loadRecords();
    const rec = records.find(r => r.id === recordId);
    if (!rec) return;
    const p = (rec.participants || []).find(x => x.name === personName);
    if (!p || p.isMe) return;
    p.status = p.status === 'paid' ? 'pending' : 'paid';
    saveRecords(records);

    // Refresh any live cards in chat & history modal
    document.querySelectorAll(`[data-split-card="${recordId}"]`).forEach(el => {
      el.innerHTML = buildRecordCardInnerHtml(rec);
    });
    const histModal = document.getElementById('fwSplitHistoryModal');
    if (histModal && !histModal.classList.contains('hidden')) {
      renderHistoryModal();
    }
    showToast(p.status === 'paid' ? `Marked ${personName} as Paid ✓` : `Marked ${personName} as Pending`);
  }

  function buildReminderText(record) {
    const curr = record.currency || getCurrency();
    const lines = [
      `🧾 *FinWise Split Bill — ${record.merchant}*`,
      `📅 Date: ${record.date}`,
      `💰 Total: ${curr} ${formatMoney(record.total)} (${record.mode === 'item' ? 'Split by Item' : 'Shared Equally'})`,
      ''
    ];
    (record.participants || []).forEach(p => {
      const icon = p.status === 'paid' ? '✅ Paid' : '⏳ Pending';
      const itemNote = record.mode === 'item' && Array.isArray(p.items) && p.items.length > 0
        ? ` — ${p.items.join(', ')}`
        : '';
      lines.push(`• ${p.name}: *${curr} ${formatMoney(p.amount)}* (${icon})${itemNote}`);
    });
    const stats = computeRecordStats(record);
    if (stats.owedPending > 0) {
      lines.push('', `📌 Total still pending: *${curr} ${formatMoney(stats.owedPending)}*`, 'Please DuitNow / TNG when free. Thanks! 🙏');
    } else {
      lines.push('', '🎉 All settled — thank you everyone!');
    }
    return lines.join('\n');
  }

  async function shareReminder(recordId) {
    const rec = loadRecords().find(r => r.id === recordId);
    if (!rec) return;
    const text = buildReminderText(rec);
    try {
      if (navigator.share) {
        await navigator.share({
          title: `FinWise Split Bill — ${rec.merchant}`,
          text
        });
        return;
      }
    } catch (_) {
      // Fallback to clipboard copy if user dismissed native share or unsupported
    }
    try {
      if (navigator.clipboard && navigator.clipboard.writeText) {
        await navigator.clipboard.writeText(text);
        showToast('WhatsApp-ready split reminder copied to clipboard!');
        return;
      }
    } catch (_) {}

    // Legacy clipboard fallback
    const ta = document.createElement('textarea');
    ta.value = text;
    ta.style.position = 'fixed';
    ta.style.opacity = '0';
    document.body.appendChild(ta);
    ta.select();
    try {
      document.execCommand('copy');
      showToast('WhatsApp-ready split reminder copied!');
    } catch (_) {
      window.prompt('Copy your split bill reminder:', text);
    }
    ta.remove();
  }

  function deleteRecord(recordId) {
    const records = loadRecords().filter(r => r.id !== recordId);
    saveRecords(records);
    renderHistoryModal();
    showToast('Split bill record removed.');
  }

  function openHistory() {
    const modal = ensureHistoryRoot();
    modal.classList.remove('hidden');
    renderHistoryModal();
  }

  function closeHistory() {
    const modal = document.getElementById('fwSplitHistoryModal');
    if (!modal || modal.classList.contains('hidden')) return;
    if (global.matchMedia && global.matchMedia('(prefers-reduced-motion: reduce)').matches) {
      modal.classList.add('hidden');
      return;
    }
    modal.classList.add('fw-modal-closing');
    setTimeout(() => {
      modal.classList.add('hidden');
      modal.classList.remove('fw-modal-closing');
    }, 150);
  }

  function renderHistoryModal() {
    const modal = ensureHistoryRoot();
    const records = loadRecords();
    const curr = getCurrency();
    const totalOwed = records.reduce((sum, rec) => {
      if (rec.ledgerMode !== 'full_bill') return sum;
      return sum + Math.round(computeRecordStats(rec).owedPending * 100);
    }, 0) / 100;

    modal.innerHTML = `
      <div class="w-full max-w-md max-h-[88vh] bg-white dark:bg-[#0F172A] rounded-t-3xl sm:rounded-2xl border border-slate-200 dark:border-slate-700/80 shadow-2xl flex flex-col overflow-hidden"
        onclick="event.stopPropagation()">
        <div class="fw-modal-header shrink-0 px-4 py-3.5 bg-white dark:bg-[#0F172A] border-b border-slate-200 dark:border-slate-800 flex items-center justify-between gap-2">
          <div class="flex items-center gap-2.5 min-w-0">
            <div class="w-9 h-9 rounded-xl bg-emerald-500/15 text-emerald-600 dark:text-emerald-400 flex items-center justify-center shrink-0">
              <span class="material-symbols-outlined text-[20px]">call_split</span>
            </div>
            <div class="min-w-0">
              <h3 id="fwSplitHistoryTitle" class="text-sm font-extrabold text-slate-900 dark:text-slate-100 truncate">Split Bills Tracker</h3>
              <p class="text-[11px] text-slate-500 dark:text-slate-400 truncate">Owed to You: <strong class="text-emerald-600 dark:text-emerald-400">${escapeHtml(curr)} ${formatMoney(totalOwed)}</strong></p>
            </div>
          </div>
          <button type="button" onclick="FinWiseSplitBill.closeHistory()" aria-label="Close Split Bills Tracker"
            class="w-8 h-8 rounded-full flex items-center justify-center text-slate-500 hover:text-slate-800 dark:text-slate-300 dark:hover:text-white hover:bg-slate-100 dark:hover:bg-slate-800 transition-colors shrink-0">
            <span class="material-symbols-outlined text-[20px]">close</span>
          </button>
        </div>

        <div class="flex-1 min-h-0 overflow-y-auto fw-modal-scroll p-4 space-y-3">
          ${records.length === 0 ? `
            <div class="rounded-2xl bg-slate-50 dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 p-6 text-center space-y-2">
              <span class="material-symbols-outlined text-[36px] text-slate-400">call_split</span>
              <p class="text-xs font-bold text-slate-700 dark:text-slate-200">No split bills recorded yet</p>
              <p class="text-[11px] text-slate-500 dark:text-slate-400">Tap <strong>Split</strong> or <strong>Split Bill</strong> on any parsed receipt card in Quick AI Assistant to divide equally or by item.</p>
            </div>
          ` : records.map(rec => `
            <div class="rounded-2xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 p-3.5 shadow-2xs relative">
              <button type="button" onclick="FinWiseSplitBill.deleteRecord('${escapeHtml(rec.id)}')" aria-label="Delete split record" title="Remove record"
                class="absolute top-3 right-3 text-slate-400 hover:text-rose-500 transition-colors">
                <span class="material-symbols-outlined text-[16px]">delete_outline</span>
              </button>
              <div data-split-card="${escapeHtml(rec.id)}" class="pr-5">
                ${buildRecordCardInnerHtml(rec)}
              </div>
            </div>
          `).join('')}
        </div>

        <div class="fw-modal-footer shrink-0 px-4 pt-3 pb-[calc(0.875rem+env(safe-area-inset-bottom,16px))] sm:py-3 bg-white dark:bg-[#0F172A] border-t border-slate-200 dark:border-slate-800 flex justify-end">
          <button type="button" onclick="FinWiseSplitBill.closeHistory()"
            class="px-5 py-2 rounded-xl bg-primary dark:bg-blue-600 text-white text-xs font-bold hover:bg-primary-container dark:hover:bg-blue-500 transition-colors">
            ✓ Done
          </button>
        </div>
      </div>
    `;
  }

  function updateSplitHistoryBadges() {
    const records = loadRecords();
    const pendingCount = records.reduce((sum, r) => sum + computeRecordStats(r).pendingCount, 0);
    document.querySelectorAll('[data-split-count-badge]').forEach(el => {
      el.textContent = pendingCount > 0 ? `Split Bills (${pendingCount})` : `Split Bills${records.length ? ` (${records.length})` : ''}`;
    });
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', updateSplitHistoryBadges);
  } else {
    updateSplitHistoryBadges();
  }

  global.FinWiseSplitBill = {
    open,
    close: closeModal,
    setMode,
    setLedgerMode,
    applyGroup,
    addParticipant,
    removeParticipant,
    saveCurrentAsGroup,
    deleteGroup,
    toggleItemAssignee,
    assignAllToItem,
    updateTax,
    confirmSplit,
    togglePaid,
    shareReminder,
    deleteRecord,
    openHistory,
    closeHistory,
    loadRecords,
    computeBreakdown
  };
})(window);
