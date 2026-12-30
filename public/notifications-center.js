/**
 * FinWise Dynamic Notification Center
 * - Computes real-time notifications from live user state (Budget/Category caps, Credit Card due dates,
 *   Pending Split Bills, Savings Goal milestones, and Offline sync status) — zero fake hardcoded alerts.
 * - Anchored dropdown popover below the bell icon on desktop; sleek slide-up bottom sheet on mobile.
 * - Click-outside & Esc to close, All / Unread filter tabs, Mark all as read, per-user localStorage persistence.
 * - Full Light / Dark / System contrast support using FinWise design tokens.
 */
(function (global) {
  'use strict';

  const READ_KEY_PREFIX = 'finwise_notif_read_v1_';
  const DISMISSED_KEY_PREFIX = 'finwise_notif_dismissed_v1_';
  const GOALS_CACHE_PREFIX = 'finwise_goals_cache_v1_';

  let rootEl = null;
  let isOpen = false;
  let activeTab = 'all'; // 'all' | 'unread'
  let anchorEl = null;
  let liveProvider = null;

  function esc(str) {
    return String(str == null ? '' : str)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;');
  }

  function getActiveEmail() {
    try {
      const direct = (localStorage.getItem('finwise_user_email') || '').toLowerCase().trim();
      if (direct) return direct;
      const raw = localStorage.getItem('finwise_session');
      if (raw) {
        const parsed = JSON.parse(raw);
        if (parsed && parsed.email) return String(parsed.email).toLowerCase().trim();
        if (parsed && parsed.user && parsed.user.email) return String(parsed.user.email).toLowerCase().trim();
      }
    } catch (_) {}
    return 'guest';
  }

  function getUserSuffix() {
    return getActiveEmail().replace(/[^a-z0-9]/g, '_') || 'guest';
  }

  function getCurrency() {
    return localStorage.getItem('finwise_currency') || 'RM';
  }

  function fmtMoney(amount) {
    const n = Number(amount);
    const safe = Number.isFinite(n) ? n : 0;
    const curr = getCurrency();
    if (global.FinWiseCurrency && typeof global.FinWiseCurrency.formatCurrency === 'function') {
      return global.FinWiseCurrency.formatCurrency(safe, curr);
    }
    return curr + ' ' + safe.toLocaleString('en-MY', {
      minimumFractionDigits: 2,
      maximumFractionDigits: 2
    });
  }

  function loadIdSet(prefix) {
    try {
      const raw = localStorage.getItem(prefix + getUserSuffix());
      if (raw) {
        const arr = JSON.parse(raw);
        if (Array.isArray(arr)) return new Set(arr.map(String));
      }
    } catch (_) {}
    return new Set();
  }

  function saveIdSet(prefix, setObj) {
    try {
      localStorage.setItem(prefix + getUserSuffix(), JSON.stringify(Array.from(setObj).slice(-120)));
    } catch (_) {}
  }

  function cacheGoalsForUser(goals) {
    if (!Array.isArray(goals)) return;
    try {
      localStorage.setItem(GOALS_CACHE_PREFIX + getUserSuffix(), JSON.stringify(goals));
    } catch (_) {}
    refreshBadge();
  }

  function loadCachedGoals() {
    if (liveProvider && typeof liveProvider.getGoals === 'function') {
      const live = liveProvider.getGoals();
      if (Array.isArray(live)) return live;
    }
    try {
      const raw = localStorage.getItem(GOALS_CACHE_PREFIX + getUserSuffix());
      if (raw) {
        const parsed = JSON.parse(raw);
        if (Array.isArray(parsed)) return parsed;
      }
    } catch (_) {}
    return [];
  }

  function loadLiveTransactions() {
    if (liveProvider && typeof liveProvider.getTransactions === 'function') {
      const live = liveProvider.getTransactions();
      if (Array.isArray(live)) return live;
    }
    try {
      const raw = localStorage.getItem('finwise_transactions_' + getUserSuffix());
      if (raw) {
        const parsed = JSON.parse(raw);
        if (Array.isArray(parsed)) return parsed;
      }
    } catch (_) {}
    return [];
  }

  function loadWalletCards() {
    if (global.FinWiseCardWallet && typeof global.FinWiseCardWallet.loadCards === 'function') {
      try { return global.FinWiseCardWallet.loadCards(); } catch (_) {}
    }
    try {
      const raw = localStorage.getItem('finwise_card_wallet_v1_' + getUserSuffix());
      if (raw) {
        const parsed = JSON.parse(raw);
        if (Array.isArray(parsed)) return parsed;
      }
    } catch (_) {}
    return [];
  }

  function loadSplitRecords() {
    try {
      const raw = localStorage.getItem('finwise_split_records_v1');
      if (raw) {
        const parsed = JSON.parse(raw);
        if (Array.isArray(parsed)) return parsed;
      }
    } catch (_) {}
    return [];
  }

  function nextDayOccurrence(dayOfMonth, now) {
    const today = new Date(now.getFullYear(), now.getMonth(), now.getDate());
    const d = Math.max(1, Math.min(31, parseInt(dayOfMonth, 10) || 1));
    const clamped = (y, m, day) => new Date(y, m, Math.min(day, new Date(y, m + 1, 0).getDate()));
    let candidate = clamped(today.getFullYear(), today.getMonth(), d);
    if (candidate < today) {
      candidate = clamped(today.getFullYear(), today.getMonth() + 1, d);
    }
    const daysUntil = Math.round((candidate.getTime() - today.getTime()) / 86400000);
    const label = candidate.toLocaleDateString('en-MY', { month: 'short', day: 'numeric' });
    return { date: candidate, daysUntil, label };
  }

  /**
   * Computes real, dynamic notifications strictly from live user state (zero fake bills/strings).
   */
  function buildNotifications() {
    const items = [];
    const now = new Date();
    const currentMonthKey = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}`;
    const readIds = loadIdSet(READ_KEY_PREFIX);
    const dismissedIds = loadIdSet(DISMISSED_KEY_PREFIX);

    // 1. Budget & Category Spending Alerts (>=80% or >=100%)
    const txList = loadLiveTransactions();
    const monthExpenses = txList.filter(t => {
      if (!t || t.type !== 'expense') return false;
      const d = String(t.date || t.transaction_date || '').slice(0, 7);
      return d === currentMonthKey;
    });

    const monthlySpent = monthExpenses.reduce((sum, t) => sum + (Number(t.amount) || 0), 0);
    const monthlyBudget = Number(localStorage.getItem('finwise_monthly_budget')) || 0;

    if (monthlyBudget > 0 && monthlySpent > 0) {
      const pct = Math.round((monthlySpent / monthlyBudget) * 100);
      if (pct >= 100) {
        items.push({
          id: `budget_over_${currentMonthKey}_${Math.floor(pct / 10) * 10}`,
          category: 'budget',
          severity: 'danger',
          icon: 'warning',
          title: `Monthly budget exceeded (${pct}%)`,
          body: `You've spent ${fmtMoney(monthlySpent)} of your ${fmtMoney(monthlyBudget)} budget this month.`,
          timeLabel: 'This month',
          href: 'summary.html',
          priority: 100
        });
      } else if (pct >= 80) {
        items.push({
          id: `budget_warn_${currentMonthKey}_80`,
          category: 'budget',
          severity: 'warning',
          icon: 'account_balance_wallet',
          title: `Monthly budget at ${pct}%`,
          body: `${fmtMoney(monthlySpent)} spent of ${fmtMoney(monthlyBudget)} (${fmtMoney(Math.max(0, monthlyBudget - monthlySpent))} left).`,
          timeLabel: 'This month',
          href: 'summary.html',
          priority: 85
        });
      }
    }

    // Category cap checks (finwise_category_cap_*)
    const catTotals = {};
    for (const t of monthExpenses) {
      const c = String(t.category || 'Other Expenses');
      catTotals[c] = (catTotals[c] || 0) + (Number(t.amount) || 0);
    }
    for (const [catName, spent] of Object.entries(catTotals)) {
      const capKey = 'finwise_category_cap_' + catName.toLowerCase().replace(/[^a-z0-9]/g, '_');
      const capVal = Number(localStorage.getItem(capKey)) || 0;
      if (capVal > 0 && spent > 0) {
        const pct = Math.round((spent / capVal) * 100);
        if (pct >= 100) {
          items.push({
            id: `cat_cap_over_${currentMonthKey}_${catName.toLowerCase().replace(/[^a-z0-9]/g, '_')}`,
            category: 'budget',
            severity: 'danger',
            icon: 'trending_up',
            title: `${catName} cap exceeded (${pct}%)`,
            body: `${fmtMoney(spent)} spent vs your ${fmtMoney(capVal)} category limit.`,
            timeLabel: 'Category cap',
            href: 'insights.html',
            priority: 92
          });
        } else if (pct >= 80) {
          items.push({
            id: `cat_cap_warn_${currentMonthKey}_${catName.toLowerCase().replace(/[^a-z0-9]/g, '_')}`,
            category: 'budget',
            severity: 'warning',
            icon: 'tune',
            title: `${catName} reached ${pct}% of cap`,
            body: `${fmtMoney(spent)} spent of your ${fmtMoney(capVal)} cap this month.`,
            timeLabel: 'Category cap',
            href: 'insights.html',
            priority: 76
          });
        }
      }
    }

    // 2. Credit Card Due / Statement Reminders (within 7 days, ONLY when balance > 0)
    const cards = loadWalletCards();
    for (const card of cards) {
      if (!card || card.cardType !== 'credit') continue;
      const debt = Number(card.currentBalance) || 0;
      if (debt <= 0) continue; // Suppressed automatically when Paid Off
      const due = nextDayOccurrence(card.dueDay || 5, now);
      if (due.daysUntil <= 7) {
        const whenTxt = due.daysUntil === 0 ? 'due today' : `due in ${due.daysUntil}d (${due.label})`;
        items.push({
          id: `card_due_${card.id}_${due.date.toISOString().slice(0, 10)}`,
          category: 'card',
          severity: due.daysUntil <= 3 ? 'danger' : 'warning',
          icon: 'credit_card',
          title: `${card.nickname || card.bankName} ${whenTxt}`,
          body: `Current balance ${fmtMoney(debt)} on •••• ${String(card.last4 || '0000').slice(-4)}.`,
          timeLabel: due.label,
          href: 'cards.html',
          priority: due.daysUntil <= 3 ? 96 : 82
        });
      }
    }

    // 3. Pending TNG-Style Split Bill Reminders
    const splits = loadSplitRecords();
    for (const rec of splits) {
      if (!rec || !Array.isArray(rec.participants)) continue;
      const pendingFriends = rec.participants.filter(p => p && !p.isMe && !p.paid && (Number(p.amount) || 0) > 0);
      if (pendingFriends.length === 0) continue;
      const pendingTotal = pendingFriends.reduce((s, p) => s + (Number(p.amount) || 0), 0);
      const friendLabel = pendingFriends.length === 1
        ? (pendingFriends[0].name || '1 friend')
        : `${pendingFriends.length} friends`;
      items.push({
        id: `split_pending_${rec.id || rec.merchant}_${pendingFriends.length}`,
        category: 'split',
        severity: 'info',
        icon: 'call_split',
        title: `Split bill pending: ${rec.merchant || 'Shared Expense'}`,
        body: `${fmtMoney(pendingTotal)} awaiting repayment from ${friendLabel}.`,
        timeLabel: rec.date ? String(rec.date).slice(0, 10) : 'Pending',
        href: '#split-history',
        priority: 72
      });
    }

    // 4. Savings Goal Milestones (50%, 80%, 100%)
    const goals = loadCachedGoals();
    for (const g of goals) {
      if (!g) continue;
      const target = Number(g.target_amount) || 0;
      const saved = Number(g.current_saved_amount) || 0;
      if (target <= 0 || saved <= 0) continue;
      const pct = Math.round((saved / target) * 100);
      let tier = 0;
      let label = '';
      if (pct >= 100) {
        tier = 100;
        label = `Goal achieved: ${g.goal_name}!`;
      } else if (pct >= 80) {
        tier = 80;
        label = `Almost there: ${g.goal_name} at ${pct}%`;
      } else if (pct >= 50) {
        tier = 50;
        label = `Halfway milestone: ${g.goal_name} (${pct}%)`;
      }
      if (tier > 0) {
        items.push({
          id: `goal_milestone_${g.id || g.goal_name}_${tier}`,
          category: 'goal',
          severity: 'success',
          icon: tier === 100 ? 'emoji_events' : 'savings',
          title: label,
          body: `${fmtMoney(saved)} saved toward your ${fmtMoney(target)} target.`,
          timeLabel: `${pct}% funded`,
          href: 'summary.html#goals',
          priority: tier === 100 ? 78 : 60
        });
      }
    }

    // 5. Relevant Offline / Sync Status ONLY when offline (never noisy hardcoded text)
    if (typeof navigator !== 'undefined' && navigator.onLine === false) {
      items.push({
        id: 'sync_offline_notice',
        category: 'sync',
        severity: 'neutral',
        icon: 'cloud_off',
        title: 'Offline mode active',
        body: 'Showing locally cached data. Changes will sync when your connection returns.',
        timeLabel: 'Status',
        href: '',
        priority: 50
      });
    }

    return items
      .filter(it => !dismissedIds.has(it.id))
      .sort((a, b) => b.priority - a.priority)
      .map(it => ({ ...it, unread: !readIds.has(it.id) }));
  }

  function getUnreadCount() {
    return buildNotifications().filter(n => n.unread).length;
  }

  function refreshBadge() {
    const count = getUnreadCount();
    const bells = document.querySelectorAll('[data-notif-bell]');
    bells.forEach(btn => {
      let badge = btn.querySelector('[data-notif-badge]');
      if (!badge) {
        badge = document.createElement('span');
        badge.setAttribute('data-notif-badge', 'true');
        badge.className = 'hidden absolute top-1.5 right-1.5 min-w-[16px] h-4 px-1 rounded-full bg-rose-500 text-white text-[9px] font-extrabold leading-4 text-center ring-2 ring-white dark:ring-[#0F172A] pointer-events-none';
        btn.style.position = 'relative';
        btn.appendChild(badge);
      }
      if (count > 0) {
        badge.textContent = count > 9 ? '9+' : String(count);
        badge.classList.remove('hidden');
      } else {
        badge.classList.add('hidden');
      }
    });
  }

  function markAsRead(id) {
    const readIds = loadIdSet(READ_KEY_PREFIX);
    readIds.add(String(id));
    saveIdSet(READ_KEY_PREFIX, readIds);
    refreshBadge();
  }

  function markAllAsRead() {
    const items = buildNotifications();
    const readIds = loadIdSet(READ_KEY_PREFIX);
    items.forEach(it => readIds.add(String(it.id)));
    saveIdSet(READ_KEY_PREFIX, readIds);
    refreshBadge();
    if (isOpen) renderPanel();
  }

  function dismissNotification(id, event) {
    if (event) event.stopPropagation();
    const dismissedIds = loadIdSet(DISMISSED_KEY_PREFIX);
    dismissedIds.add(String(id));
    saveIdSet(DISMISSED_KEY_PREFIX, dismissedIds);
    refreshBadge();
    if (isOpen) renderPanel();
  }

  function handleItemClick(id, href) {
    markAsRead(id);
    close();
    if (!href) return;
    if (href === '#split-history') {
      if (global.FinWiseSplitBill && typeof global.FinWiseSplitBill.openHistory === 'function') {
        global.FinWiseSplitBill.openHistory();
      } else {
        global.location.href = 'transactions.html';
      }
      return;
    }
    const currentFile = (global.location.pathname || '').split('/').pop() || 'dashboard.html';
    const targetFile = href.split('#')[0];
    if (targetFile === currentFile && href.includes('#')) {
      global.location.hash = href.split('#')[1];
    } else if (targetFile !== currentFile || href.includes('#')) {
      global.location.href = href;
    }
  }

  function severityStyle(sev) {
    if (sev === 'danger') {
      return 'bg-rose-100 text-rose-600 dark:bg-rose-950/70 dark:text-rose-400';
    }
    if (sev === 'warning') {
      return 'bg-amber-100 text-amber-700 dark:bg-amber-950/70 dark:text-amber-300';
    }
    if (sev === 'success') {
      return 'bg-emerald-100 text-emerald-700 dark:bg-emerald-950/70 dark:text-emerald-300';
    }
    if (sev === 'info') {
      return 'bg-indigo-100 text-primary dark:bg-indigo-950/70 dark:text-indigo-300';
    }
    return 'bg-slate-100 text-slate-600 dark:bg-slate-800 dark:text-slate-300';
  }

  function ensureRoot() {
    if (rootEl) return rootEl;
    rootEl = document.createElement('div');
    rootEl.id = 'fwNotificationCenterRoot';
    rootEl.className = 'hidden fixed inset-0 z-[9500]';
    rootEl.setAttribute('role', 'dialog');
    rootEl.setAttribute('aria-modal', 'true');
    rootEl.setAttribute('aria-label', 'Notification Center');
    document.body.appendChild(rootEl);

    document.addEventListener('keydown', (e) => {
      if (e.key === 'Escape' && isOpen) close();
    });
    window.addEventListener('resize', () => {
      if (isOpen) positionDesktopPopover();
    });
    window.addEventListener('online', refreshBadge);
    window.addEventListener('offline', refreshBadge);
    return rootEl;
  }

  function positionDesktopPopover() {
    const panel = document.getElementById('fwNotifPanel');
    if (!panel) return;
    const isDesktop = window.innerWidth >= 640;
    if (!isDesktop) {
      panel.style.top = '';
      panel.style.left = '';
      panel.style.right = '';
      return;
    }
    const width = Math.min(380, window.innerWidth - 24);
    let top = 64;
    let right = 16;
    if (anchorEl && typeof anchorEl.getBoundingClientRect === 'function') {
      const rect = anchorEl.getBoundingClientRect();
      top = Math.min(window.innerHeight - 160, Math.max(12, rect.bottom + 8));
      right = Math.max(12, window.innerWidth - rect.right);
      if (window.innerWidth - right - width < 12) {
        right = Math.max(12, window.innerWidth - width - 12);
      }
    }
    panel.style.top = `${Math.round(top)}px`;
    panel.style.right = `${Math.round(right)}px`;
    panel.style.left = 'auto';
  }

  function renderPanel() {
    const root = ensureRoot();
    const allItems = buildNotifications();
    const unreadCount = allItems.filter(i => i.unread).length;
    const visibleItems = activeTab === 'unread' ? allItems.filter(i => i.unread) : allItems;

    const listHtml = visibleItems.length === 0
      ? `
        <div class="py-10 px-5 text-center space-y-2.5">
          <div class="w-12 h-12 mx-auto rounded-2xl bg-emerald-50 dark:bg-emerald-950/60 text-emerald-600 dark:text-emerald-400 flex items-center justify-center">
            <span class="material-symbols-outlined text-[24px]">done_all</span>
          </div>
          <div>
            <p class="text-sm font-bold text-slate-900 dark:text-slate-100">You're all caught up!</p>
            <p class="text-xs text-slate-500 dark:text-slate-400 mt-0.5 leading-relaxed">
              ${activeTab === 'unread'
                ? 'No unread notifications right now.'
                : 'Budget warnings, card due dates, pending split bills, and goal milestones will appear here automatically.'}
            </p>
          </div>
        </div>
      `
      : `
        <div class="divide-y divide-slate-100 dark:divide-slate-800/80">
          ${visibleItems.map(item => `
            <div role="button" tabindex="0"
              data-notif-item-id="${esc(item.id)}"
              data-notif-item-href="${esc(item.href || '')}"
              class="fw-notif-row group flex items-start gap-3 px-4 py-3.5 text-left transition-colors cursor-pointer ${item.unread
                ? 'bg-indigo-50/50 dark:bg-indigo-950/30 hover:bg-indigo-50/80 dark:hover:bg-indigo-950/45'
                : 'bg-white dark:bg-[#0F172A] hover:bg-slate-50 dark:hover:bg-slate-800/60'}">
              <div class="w-9 h-9 rounded-xl flex items-center justify-center shrink-0 mt-0.5 ${severityStyle(item.severity)}">
                <span class="material-symbols-outlined text-[19px]">${esc(item.icon)}</span>
              </div>
              <div class="min-w-0 flex-1">
                <div class="flex items-start justify-between gap-2">
                  <p class="text-xs font-bold text-slate-900 dark:text-slate-100 leading-snug break-words">${esc(item.title)}</p>
                  ${item.unread ? '<span class="w-2 h-2 rounded-full bg-primary dark:bg-blue-400 shrink-0 mt-1" aria-label="Unread"></span>' : ''}
                </div>
                <p class="text-[11px] text-slate-600 dark:text-slate-300 mt-0.5 leading-relaxed break-words">${esc(item.body)}</p>
                <div class="flex items-center justify-between gap-2 mt-1.5">
                  <span class="text-[10px] font-semibold text-slate-400 dark:text-slate-400">${esc(item.timeLabel)}</span>
                  ${item.href ? '<span class="text-[10px] font-bold text-primary dark:text-blue-400 inline-flex items-center gap-0.5">Open <span aria-hidden="true">→</span></span>' : ''}
                </div>
              </div>
              <button type="button" data-notif-dismiss="${esc(item.id)}" aria-label="Dismiss notification" title="Dismiss"
                class="p-1 rounded-lg text-slate-400 hover:text-slate-700 dark:text-slate-500 dark:hover:text-slate-200 hover:bg-slate-200/60 dark:hover:bg-slate-700/70 transition-colors shrink-0">
                <span class="material-symbols-outlined text-[15px]">close</span>
              </button>
            </div>
          `).join('')}
        </div>
      `;

    root.innerHTML = `
      <!-- Backdrop (transparent click-catcher on desktop, subtle dark scrim on mobile sheet) -->
      <div id="fwNotifBackdrop" class="fixed inset-0 bg-slate-950/50 sm:bg-transparent backdrop-blur-[2px] sm:backdrop-blur-none transition-opacity"></div>

      <!-- Notification Center Panel (Slide-up sheet on mobile, anchored popover below bell on desktop) -->
      <div id="fwNotifPanel"
        class="fixed inset-x-0 bottom-0 sm:inset-x-auto sm:bottom-auto w-full sm:w-[380px] max-h-[80vh] sm:max-h-[520px] rounded-t-3xl sm:rounded-2xl bg-white dark:bg-[#0F172A] border-t sm:border border-slate-200 dark:border-slate-700/80 shadow-2xl flex flex-col overflow-hidden pb-safe sm:pb-0">
        <!-- Mobile Drag Handle -->
        <div class="sm:hidden flex justify-center pt-2.5 pb-1 shrink-0 bg-white dark:bg-[#0F172A]">
          <span class="w-10 h-1 rounded-full bg-slate-300 dark:bg-slate-700"></span>
        </div>

        <!-- Sticky Header -->
        <div class="shrink-0 px-4 pt-3 pb-2.5 bg-white dark:bg-[#0F172A] border-b border-slate-200 dark:border-slate-800 space-y-2.5">
          <div class="flex items-center justify-between gap-2">
            <div class="flex items-center gap-2 min-w-0">
              <h2 class="text-sm font-extrabold text-slate-900 dark:text-slate-100 truncate">Notifications</h2>
              ${unreadCount > 0 ? `<span class="px-1.5 py-0.5 rounded-full bg-rose-100 dark:bg-rose-950/70 text-rose-600 dark:text-rose-300 text-[10px] font-bold">${unreadCount} new</span>` : ''}
            </div>
            <div class="flex items-center gap-1.5 shrink-0">
              ${unreadCount > 0 ? `
                <button type="button" id="fwNotifMarkAllBtn"
                  class="px-2.5 py-1 rounded-lg text-[11px] font-bold text-primary dark:text-blue-400 hover:bg-indigo-50 dark:hover:bg-slate-800 transition-colors cursor-pointer whitespace-nowrap">
                  Mark all as read
                </button>
              ` : ''}
              <button type="button" id="fwNotifCloseBtn" aria-label="Close notifications"
                class="w-7 h-7 rounded-full flex items-center justify-center text-slate-500 hover:text-slate-800 dark:text-slate-300 dark:hover:text-white hover:bg-slate-100 dark:hover:bg-slate-800 transition-colors cursor-pointer">
                <span class="material-symbols-outlined text-[18px]">close</span>
              </button>
            </div>
          </div>

          <!-- All / Unread Filter Tabs -->
          <div class="grid grid-cols-2 p-1 rounded-xl bg-slate-100 dark:bg-slate-800/90">
            <button type="button" data-notif-tab="all"
              class="py-1.5 rounded-lg text-xs font-bold transition-all cursor-pointer ${activeTab === 'all'
                ? 'bg-white dark:bg-slate-700 text-slate-900 dark:text-white shadow-2xs'
                : 'text-slate-500 dark:text-slate-400 hover:text-slate-800 dark:hover:text-slate-200'}">
              All (${allItems.length})
            </button>
            <button type="button" data-notif-tab="unread"
              class="py-1.5 rounded-lg text-xs font-bold transition-all cursor-pointer ${activeTab === 'unread'
                ? 'bg-white dark:bg-slate-700 text-slate-900 dark:text-white shadow-2xs'
                : 'text-slate-500 dark:text-slate-400 hover:text-slate-800 dark:hover:text-slate-200'}">
              Unread (${unreadCount})
            </button>
          </div>
        </div>

        <!-- Scrollable Notification List -->
        <div class="fw-modal-scroll flex-1 min-h-0 overflow-y-auto bg-white dark:bg-[#0F172A]">
          ${listHtml}
        </div>
      </div>
    `;

    positionDesktopPopover();

    document.getElementById('fwNotifBackdrop').addEventListener('click', close);
    document.getElementById('fwNotifCloseBtn').addEventListener('click', close);
    const markAllBtn = document.getElementById('fwNotifMarkAllBtn');
    if (markAllBtn) markAllBtn.addEventListener('click', markAllAsRead);

    root.querySelectorAll('[data-notif-tab]').forEach(btn => {
      btn.addEventListener('click', () => {
        activeTab = btn.getAttribute('data-notif-tab') || 'all';
        renderPanel();
      });
    });

    root.querySelectorAll('[data-notif-dismiss]').forEach(btn => {
      btn.addEventListener('click', (e) => {
        dismissNotification(btn.getAttribute('data-notif-dismiss'), e);
      });
    });

    root.querySelectorAll('.fw-notif-row').forEach(row => {
      const id = row.getAttribute('data-notif-item-id');
      const href = row.getAttribute('data-notif-item-href');
      row.addEventListener('click', () => handleItemClick(id, href));
      row.addEventListener('keydown', (e) => {
        if (e.key === 'Enter' || e.key === ' ') {
          e.preventDefault();
          handleItemClick(id, href);
        }
      });
    });
  }

  function open(triggerEl) {
    anchorEl = triggerEl || document.querySelector('[data-notif-bell]');
    const root = ensureRoot();
    isOpen = true;
    root.classList.remove('hidden');
    renderPanel();
    refreshBadge();
  }

  function close() {
    if (!rootEl) return;
    isOpen = false;
    rootEl.classList.add('hidden');
  }

  function toggle(triggerEl) {
    if (isOpen) {
      close();
    } else {
      open(triggerEl);
    }
  }

  function registerProvider(provider) {
    liveProvider = provider || null;
    refreshBadge();
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', refreshBadge);
  } else {
    setTimeout(refreshBadge, 0);
  }

  global.FinWiseNotifications = {
    open,
    close,
    toggle,
    refreshBadge,
    buildNotifications,
    getUnreadCount,
    markAsRead,
    markAllAsRead,
    cacheGoalsForUser,
    registerProvider
  };
})(window);
