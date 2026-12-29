/**
 * FinWise ArkFlow-Style Digital Card Wallet Module (Phase 1 MVP)
 * - ISO/IEC 7810 ID-1 card proportions (~1.586:1)
 * - Stacked Wallet View (tap/swipe) + Card Wall Grid View
 * - Shared Credit Limit Grouping (sharedLimitGroupId: limit counted once, balances summed)
 * - Dynamic Recurring Billing Cycle & Smart Due Reminders (suppressed when balance <= 0)
 * - Per-user localStorage isolation (demo@finwise-app.xyz seeded cleanly)
 * - Clean Phase 2 extension registry (Card OCR Scan & DIY Card Studio export)
 */
(function (global) {
  'use strict';

  const STORAGE_PREFIX = 'finwise_card_wallet_v1_';
  const DEMO_EMAIL = 'demo@finwise-app.xyz';

  const CARD_SKINS = [
    {
      id: 'obsidian-gold',
      name: 'Obsidian Gold',
      bg: 'linear-gradient(135deg, #111827 0%, #1F2937 52%, #785A28 100%)',
      accent: '#FCD34D',
      text: '#FFFFFF',
      muted: 'rgba(255,255,255,0.74)',
      border: 'rgba(252,211,77,0.32)'
    },
    {
      id: 'midnight-sapphire',
      name: 'Midnight Sapphire',
      bg: 'linear-gradient(135deg, #0B2559 0%, #1E3A8A 55%, #1D4ED8 100%)',
      accent: '#93C5FD',
      text: '#FFFFFF',
      muted: 'rgba(255,255,255,0.76)',
      border: 'rgba(147,197,253,0.32)'
    },
    {
      id: 'crimson-reserve',
      name: 'Crimson Reserve',
      bg: 'linear-gradient(135deg, #7F1D1D 0%, #B91C1C 55%, #DC2626 100%)',
      accent: '#FCA5A5',
      text: '#FFFFFF',
      muted: 'rgba(255,255,255,0.78)',
      border: 'rgba(252,165,165,0.3)'
    },
    {
      id: 'emerald-wealth',
      name: 'Emerald Wealth',
      bg: 'linear-gradient(135deg, #064E3B 0%, #047857 52%, #0D9488 100%)',
      accent: '#6EE7B7',
      text: '#FFFFFF',
      muted: 'rgba(255,255,255,0.78)',
      border: 'rgba(110,231,183,0.32)'
    },
    {
      id: 'titanium-silver',
      name: 'Titanium Silver',
      bg: 'linear-gradient(135deg, #334155 0%, #64748B 52%, #94A3B8 100%)',
      accent: '#F8FAFC',
      text: '#FFFFFF',
      muted: 'rgba(255,255,255,0.82)',
      border: 'rgba(248,250,252,0.35)'
    },
    {
      id: 'sunset-copper',
      name: 'Sunset Copper',
      bg: 'linear-gradient(135deg, #7C2D12 0%, #C2410C 52%, #EA580C 100%)',
      accent: '#FDBA74',
      text: '#FFFFFF',
      muted: 'rgba(255,255,255,0.8)',
      border: 'rgba(253,186,116,0.32)'
    },
    {
      id: 'royal-amethyst',
      name: 'Royal Amethyst',
      bg: 'linear-gradient(135deg, #3B0764 0%, #6D28D9 54%, #7C3AED 100%)',
      accent: '#DDD6FE',
      text: '#FFFFFF',
      muted: 'rgba(255,255,255,0.78)',
      border: 'rgba(221,214,254,0.32)'
    },
    {
      id: 'carbon-stealth',
      name: 'Carbon Stealth',
      bg: 'linear-gradient(135deg, #090D16 0%, #1E293B 60%, #0F172A 100%)',
      accent: '#38BDF8',
      text: '#FFFFFF',
      muted: 'rgba(226,232,240,0.74)',
      border: 'rgba(148,163,184,0.28)'
    }
  ];

  const NETWORK_OPTIONS = ['Visa', 'Mastercard', 'Amex', 'MyDebit', 'UnionPay'];

  function getActiveUserEmail() {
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
    return '';
  }

  function isDemoUser() {
    const email = getActiveUserEmail();
    return email === DEMO_EMAIL || localStorage.getItem('finwise_demo_mode') === 'true';
  }

  function getStorageKey() {
    const email = getActiveUserEmail() || 'guest';
    return STORAGE_PREFIX + email.replace(/[^a-z0-9]/g, '_');
  }

  function buildDemoCards() {
    return [
      {
        id: 'card_demo_mbb_amex',
        bankName: 'Maybank',
        nickname: 'Maybank 2 Gold Amex',
        cardType: 'credit',
        network: 'Amex',
        last4: '4821',
        skinId: 'obsidian-gold',
        creditLimit: 12000,
        currentBalance: 1420.50,
        statementDay: 15,
        dueDay: 5,
        annualFee: 0,
        sharedLimitGroupId: 'grp_maybank_pool',
        sharedLimitGroupName: 'Maybank Shared Limit',
        notes: '5% weekend cashback on dining & groceries (up to RM 50/month).'
      },
      {
        id: 'card_demo_mbb_visa',
        bankName: 'Maybank',
        nickname: 'Maybank Visa Signature',
        cardType: 'credit',
        network: 'Visa',
        last4: '9034',
        skinId: 'midnight-sapphire',
        creditLimit: 12000,
        currentBalance: 680.00,
        statementDay: 15,
        dueDay: 5,
        annualFee: 550,
        sharedLimitGroupId: 'grp_maybank_pool',
        sharedLimitGroupName: 'Maybank Shared Limit',
        notes: '5% petrol & groceries cashback; 5x TreatsPoints on overseas spend.'
      },
      {
        id: 'card_demo_cimb_plat',
        bankName: 'CIMB Bank',
        nickname: 'CIMB Cash Rebate Platinum',
        cardType: 'credit',
        network: 'Mastercard',
        last4: '3319',
        skinId: 'crimson-reserve',
        creditLimit: 8000,
        currentBalance: 0,
        statementDay: 20,
        dueDay: 10,
        annualFee: 0,
        sharedLimitGroupId: '',
        sharedLimitGroupName: '',
        notes: 'Paid off for this cycle — automated due reminder suppressed.'
      },
      {
        id: 'card_demo_gx_debit',
        bankName: 'GXBank',
        nickname: 'GX Card',
        cardType: 'debit',
        network: 'Mastercard',
        last4: '7712',
        skinId: 'royal-amethyst',
        creditLimit: 0,
        currentBalance: 0,
        statementDay: 1,
        dueDay: 1,
        annualFee: 0,
        sharedLimitGroupId: '',
        sharedLimitGroupName: '',
        notes: '1% unlimited cashback on overseas & local debit spend.'
      }
    ];
  }

  function clampDay(day, fallback) {
    const n = parseInt(day, 10);
    if (!Number.isFinite(n) || n < 1) return fallback;
    return Math.min(31, n);
  }

  function sanitizeMoney(val) {
    const n = Number(val);
    if (!Number.isFinite(n) || n < 0) return 0;
    return Math.round(n * 100) / 100;
  }

  function normalizeCard(raw, idx) {
    if (!raw || typeof raw !== 'object') return null;
    const cardType = ['credit', 'debit', 'prepaid'].includes(raw.cardType) ? raw.cardType : 'credit';
    const skinId = CARD_SKINS.some(s => s.id === raw.skinId) ? raw.skinId : CARD_SKINS[idx % CARD_SKINS.length].id;
    const last4Clean = String(raw.last4 || '').replace(/\D/g, '').slice(-4).padStart(4, '0');
    const sharedId = String(raw.sharedLimitGroupId || '').trim();
    return {
      id: String(raw.id || ('card_' + Date.now() + '_' + idx)),
      bankName: String(raw.bankName || 'Maybank').trim(),
      nickname: String(raw.nickname || raw.bankName || 'My Card').trim(),
      cardType: cardType,
      network: NETWORK_OPTIONS.includes(raw.network) ? raw.network : 'Visa',
      last4: last4Clean || '0000',
      skinId: skinId,
      creditLimit: cardType === 'credit' ? sanitizeMoney(raw.creditLimit) : 0,
      currentBalance: sanitizeMoney(raw.currentBalance),
      statementDay: clampDay(raw.statementDay, 15),
      dueDay: clampDay(raw.dueDay, 5),
      annualFee: sanitizeMoney(raw.annualFee),
      sharedLimitGroupId: cardType === 'credit' ? sharedId : '',
      sharedLimitGroupName: cardType === 'credit' && sharedId
        ? String(raw.sharedLimitGroupName || (raw.bankName + ' Shared Limit')).trim()
        : '',
      notes: String(raw.notes || '').trim()
    };
  }

  function loadCards() {
    const key = getStorageKey();
    try {
      const raw = localStorage.getItem(key);
      if (raw) {
        const parsed = JSON.parse(raw);
        if (Array.isArray(parsed)) {
          return parsed.map(normalizeCard).filter(Boolean);
        }
      }
    } catch (_) {}

    if (isDemoUser()) {
      const seeded = buildDemoCards();
      saveCards(seeded);
      return seeded;
    }
    return [];
  }

  function saveCards(cards) {
    const clean = (Array.isArray(cards) ? cards : []).map(normalizeCard).filter(Boolean);
    try {
      localStorage.setItem(getStorageKey(), JSON.stringify(clean));
    } catch (_) {}
    return clean;
  }

  function getSkin(skinId) {
    return CARD_SKINS.find(s => s.id === skinId) || CARD_SKINS[0];
  }

  function formatMoney(amount) {
    const val = Number(amount);
    const safe = Number.isFinite(val) ? val : 0;
    const currency = localStorage.getItem('finwise_currency') || 'RM';
    if (global.FinWiseCurrency && typeof global.FinWiseCurrency.formatCurrency === 'function') {
      return global.FinWiseCurrency.formatCurrency(safe, currency);
    }
    return currency + ' ' + safe.toLocaleString('en-MY', {
      minimumFractionDigits: 2,
      maximumFractionDigits: 2
    });
  }

  function daysInMonth(year, monthIndex) {
    return new Date(year, monthIndex + 1, 0).getDate();
  }

  function makeClampedDate(year, monthIndex, dayOfMonth) {
    const maxDay = daysInMonth(year, monthIndex);
    return new Date(year, monthIndex, Math.min(dayOfMonth, maxDay));
  }

  function getNextOccurrence(dayOfMonth, referenceDate) {
    const now = referenceDate instanceof Date ? referenceDate : new Date();
    const today = new Date(now.getFullYear(), now.getMonth(), now.getDate());
    let candidate = makeClampedDate(today.getFullYear(), today.getMonth(), dayOfMonth);
    if (candidate < today) {
      candidate = makeClampedDate(today.getFullYear(), today.getMonth() + 1, dayOfMonth);
    }
    const diffMs = candidate.getTime() - today.getTime();
    const daysUntil = Math.round(diffMs / 86400000);
    return { date: candidate, daysUntil };
  }

  function formatShortDate(date) {
    return date.toLocaleDateString('en-MY', { month: 'short', day: 'numeric' });
  }

  /**
   * Computes recurring billing cycle dates & smart due-date reminder state.
   * When currentBalance <= 0, due-date reminders are suppressed ("Paid Off").
   */
  function computeBillingCycle(card, referenceDate) {
    if (!card || card.cardType !== 'credit') {
      return {
        isCredit: false,
        showDueReminder: false,
        isPaidOff: true,
        nextStatementDate: null,
        nextDueDate: null,
        daysUntilStatement: null,
        daysUntilDue: null,
        statementLabel: '—',
        dueLabel: '—',
        reminderText: '',
        urgency: 'none'
      };
    }

    const nextStmt = getNextOccurrence(clampDay(card.statementDay, 15), referenceDate);
    const nextDue = getNextOccurrence(clampDay(card.dueDay, 5), referenceDate);
    const balance = sanitizeMoney(card.currentBalance);
    const isPaidOff = balance <= 0;
    const showDueReminder = !isPaidOff;

    let urgency = 'normal';
    let reminderText = '';
    if (showDueReminder) {
      if (nextDue.daysUntil === 0) {
        urgency = 'urgent';
        reminderText = 'Due today · ' + formatShortDate(nextDue.date);
      } else if (nextDue.daysUntil <= 5) {
        urgency = 'urgent';
        reminderText = 'Due in ' + nextDue.daysUntil + 'd · ' + formatShortDate(nextDue.date);
      } else if (nextDue.daysUntil <= 10) {
        urgency = 'soon';
        reminderText = 'Due in ' + nextDue.daysUntil + 'd · ' + formatShortDate(nextDue.date);
      } else {
        urgency = 'normal';
        reminderText = 'Due ' + formatShortDate(nextDue.date) + ' (' + nextDue.daysUntil + 'd)';
      }
    }

    return {
      isCredit: true,
      showDueReminder,
      isPaidOff,
      nextStatementDate: nextStmt.date,
      nextDueDate: nextDue.date,
      daysUntilStatement: nextStmt.daysUntil,
      daysUntilDue: nextDue.daysUntil,
      statementLabel: formatShortDate(nextStmt.date),
      dueLabel: formatShortDate(nextDue.date),
      reminderText,
      urgency
    };
  }

  /**
   * Aggregates portfolio metrics respecting sharedLimitGroupId:
   * - Each unique sharedLimitGroupId counts its credit limit ONCE (max limit in group)
   * - Balances of all cards in the same shared group are SUMMED
   * - Ungrouped credit cards contribute their individual limit and balance
   */
  function computePortfolioMetrics(cards, referenceDate) {
    const list = Array.isArray(cards) ? cards : [];
    const creditCards = list.filter(c => c.cardType === 'credit');
    const groups = new Map();
    let totalCreditLimit = 0;
    let totalCreditUsed = 0;

    for (const card of creditCards) {
      const lim = sanitizeMoney(card.creditLimit);
      const bal = sanitizeMoney(card.currentBalance);
      totalCreditUsed += bal;

      if (card.sharedLimitGroupId) {
        const gid = card.sharedLimitGroupId;
        if (!groups.has(gid)) {
          groups.set(gid, {
            id: gid,
            name: card.sharedLimitGroupName || (card.bankName + ' Shared Limit'),
            bankName: card.bankName,
            limit: lim,
            used: bal,
            cardIds: [card.id],
            cardCount: 1
          });
        } else {
          const g = groups.get(gid);
          g.limit = Math.max(g.limit, lim);
          g.used = Math.round((g.used + bal) * 100) / 100;
          g.cardIds.push(card.id);
          g.cardCount += 1;
        }
      } else {
        totalCreditLimit += lim;
      }
    }

    const sharedGroups = [];
    for (const g of groups.values()) {
      totalCreditLimit += g.limit;
      g.available = Math.max(0, Math.round((g.limit - g.used) * 100) / 100);
      g.utilizationPct = g.limit > 0 ? Math.min(100, Math.round((g.used / g.limit) * 100)) : 0;
      sharedGroups.push(g);
    }

    totalCreditLimit = Math.round(totalCreditLimit * 100) / 100;
    totalCreditUsed = Math.round(totalCreditUsed * 100) / 100;
    const availableCredit = Math.max(0, Math.round((totalCreditLimit - totalCreditUsed) * 100) / 100);
    const utilizationPct = totalCreditLimit > 0
      ? Math.min(100, Math.round((totalCreditUsed / totalCreditLimit) * 100))
      : 0;

    const activeReminders = [];
    for (const card of creditCards) {
      const cycle = computeBillingCycle(card, referenceDate);
      if (cycle.showDueReminder) {
        activeReminders.push({ card, cycle });
      }
    }
    activeReminders.sort((a, b) => a.cycle.daysUntilDue - b.cycle.daysUntilDue);

    return {
      totalCards: list.length,
      creditCardCount: creditCards.length,
      totalCreditLimit,
      totalCreditUsed,
      availableCredit,
      utilizationPct,
      sharedGroups,
      sharedGroupMap: groups,
      activeReminders
    };
  }

  function getCardLimitContext(card, metrics) {
    if (!card || card.cardType !== 'credit') {
      return {
        isShared: false,
        poolName: '',
        poolCount: 1,
        effectiveLimit: 0,
        effectiveUsed: sanitizeMoney(card ? card.currentBalance : 0),
        available: 0,
        utilizationPct: 0
      };
    }
    if (card.sharedLimitGroupId && metrics && metrics.sharedGroupMap && metrics.sharedGroupMap.has(card.sharedLimitGroupId)) {
      const g = metrics.sharedGroupMap.get(card.sharedLimitGroupId);
      return {
        isShared: g.cardCount > 1,
        hasGroupId: true,
        poolName: g.name,
        poolCount: g.cardCount,
        effectiveLimit: g.limit,
        effectiveUsed: g.used,
        available: g.available,
        utilizationPct: g.utilizationPct
      };
    }
    const lim = sanitizeMoney(card.creditLimit);
    const used = sanitizeMoney(card.currentBalance);
    return {
      isShared: false,
      hasGroupId: false,
      poolName: '',
      poolCount: 1,
      effectiveLimit: lim,
      effectiveUsed: used,
      available: Math.max(0, Math.round((lim - used) * 100) / 100),
      utilizationPct: lim > 0 ? Math.min(100, Math.round((used / lim) * 100)) : 0
    };
  }

  function renderBankBadgeHtml(bankName, size) {
    if (global.FinWiseAccountPicker && typeof global.FinWiseAccountPicker.findAccountByName === 'function') {
      const acc = global.FinWiseAccountPicker.findAccountByName(bankName);
      if (acc && typeof global.FinWiseAccountPicker.renderLogoHtml === 'function') {
        return global.FinWiseAccountPicker.renderLogoHtml(acc, size || 'md');
      }
    }
    const initials = String(bankName || 'BK').trim().slice(0, 2).toUpperCase();
    return `<span class="w-8 h-8 rounded-lg bg-white/20 border border-white/30 text-white text-xs font-extrabold flex items-center justify-center shrink-0">${initials}</span>`;
  }

  function getAvailableBanks() {
    if (global.FinWiseAccountPicker && typeof global.FinWiseAccountPicker.getAccounts === 'function') {
      return global.FinWiseAccountPicker.getAccounts().filter(a => a && a.type !== 'Cash');
    }
    return [
      { id: 'acc_bank_mbb', name: 'Maybank', type: 'Bank' },
      { id: 'acc_bank_cimb', name: 'CIMB Bank', type: 'Bank' },
      { id: 'acc_bank_pbb', name: 'Public Bank', type: 'Bank' },
      { id: 'acc_bank_rhb', name: 'RHB Bank', type: 'Bank' },
      { id: 'acc_bank_hlb', name: 'Hong Leong Bank', type: 'Bank' },
      { id: 'acc_digibank_gx', name: 'GXBank', type: 'Digital Bank' }
    ];
  }

  // Phase 2 Extension Hooks (Card OCR & DIY Card Studio Export)
  const extensions = {
    ocrScanner: {
      status: 'phase-2',
      label: 'Card OCR Scan',
      description: 'Point your camera at any physical bank card to auto-capture issuer, last 4 digits, and network via on-device / Gemini Vision OCR.',
      handler: null
    },
    cardStudio: {
      status: 'phase-2',
      label: 'DIY Card Studio',
      description: 'Design bespoke card artwork with custom background photos, typography presets, holographic foils, and 1-tap high-res PNG export.',
      handler: null
    }
  };

  global.FinWiseCardWallet = {
    CARD_SKINS,
    NETWORK_OPTIONS,
    loadCards,
    saveCards,
    buildDemoCards,
    getSkin,
    formatMoney,
    computeBillingCycle,
    computePortfolioMetrics,
    getCardLimitContext,
    renderBankBadgeHtml,
    getAvailableBanks,
    isDemoUser,
    extensions
  };
})(window);
