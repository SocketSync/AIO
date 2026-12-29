/**
 * FinWise ArkFlow-Style Digital Card Wallet Engine
 * - Starts cleanly empty (0 cards / RM 0.00) — no hardcoded mock cards on load
 * - 18 curated 100% OPAQUE card skins across 4 categories + Custom DIY (2-color gradient / local image + contrast toggle)
 * - Strict solid opaque baseColor + zero attribute-breaking quotes in inline styles
 * - Shared Credit Limit Grouping (sharedLimitGroupId: limit counted once, balances summed)
 * - Dynamic Recurring Billing Cycle & Smart Due Reminders (suppressed when currentBalance <= 0)
 * - Privacy Mode (masks balances & last 4 digits) & per-user localStorage isolation
 */
(function (global) {
  'use strict';

  const STORAGE_PREFIX = 'finwise_card_wallet_v1_';
  const CLEAN_MOCK_FLAG_PREFIX = 'finwise_card_wallet_mock_purged_v2_';
  const PRIVACY_KEY = 'finwise_card_wallet_privacy_v1';

  const LEGACY_MOCK_IDS = new Set([
    'card_demo_mbb_amex',
    'card_demo_mbb_visa',
    'card_demo_cimb_plat',
    'card_demo_gx_debit',
    'card_demo_tng_ewallet'
  ]);

  const SKIN_CATEGORIES = [
    { id: 'classic', label: 'Classic & Banks' },
    { id: 'metallic', label: 'Metallic / Titanium' },
    { id: 'mesh', label: 'Mesh Gradients' },
    { id: 'minimal', label: 'Minimal Solid' },
    { id: 'diy', label: 'Custom DIY' }
  ];

  // Subtle decorative SVG overlays rendered inside dedicated inner overlay layers (never breaking inline style quotes)
  const SVG_OVERLAY_MARKUP = {
    waves: `<svg viewBox="0 0 400 252" preserveAspectRatio="none" class="w-full h-full" aria-hidden="true"><path d="M-20 190 Q100 110 220 175 T420 140 L420 260 L-20 260 Z" fill="rgba(255,255,255,0.08)"/><path d="M-20 220 Q130 145 250 205 T420 175 L420 260 L-20 260 Z" fill="rgba(255,255,255,0.06)"/></svg>`,
    brushed: `<svg viewBox="0 0 400 252" preserveAspectRatio="none" class="w-full h-full" aria-hidden="true"><g stroke="rgba(255,255,255,0.09)" stroke-width="1"><line x1="0" y1="22" x2="400" y2="22"/><line x1="0" y1="54" x2="400" y2="54"/><line x1="0" y1="88" x2="400" y2="88"/><line x1="0" y1="126" x2="400" y2="126"/><line x1="0" y1="164" x2="400" y2="164"/><line x1="0" y1="202" x2="400" y2="202"/><line x1="0" y1="234" x2="400" y2="234"/></g></svg>`,
    arcs: `<svg viewBox="0 0 400 252" preserveAspectRatio="none" class="w-full h-full" aria-hidden="true"><circle cx="330" cy="30" r="135" fill="none" stroke="rgba(255,255,255,0.14)" stroke-width="1.5"/><circle cx="330" cy="30" r="95" fill="none" stroke="rgba(255,255,255,0.10)" stroke-width="1.2"/><circle cx="330" cy="30" r="55" fill="none" stroke="rgba(255,255,255,0.08)" stroke-width="1"/></svg>`,
    guilloche: `<svg viewBox="0 0 400 252" preserveAspectRatio="none" class="w-full h-full" aria-hidden="true"><path d="M0 60 C100 10 300 110 400 60 M0 95 C100 45 300 145 400 95 M0 130 C100 80 300 180 400 130 M0 165 C100 115 300 215 400 165" fill="none" stroke="rgba(255,255,255,0.10)" stroke-width="1.2"/></svg>`,
    diagonal: `<svg viewBox="0 0 400 252" preserveAspectRatio="none" class="w-full h-full" aria-hidden="true"><polygon points="230,0 400,0 400,252 140,252" fill="rgba(255,255,255,0.07)"/><polygon points="300,0 400,0 400,190" fill="rgba(255,255,255,0.05)"/></svg>`
  };

  // 18 Curated 100% Opaque Skins across 4 Categories
  const CARD_SKINS = [
    // Classic & Bank-Inspired (7)
    {
      id: 'bank-maybank',
      category: 'classic',
      name: 'Maybank Gold',
      baseColor: '#111827',
      bg: 'linear-gradient(135deg, #111827 0%, #1F2937 46%, #A16207 82%, #D97706 100%)',
      overlayKey: 'diagonal',
      textTone: 'light',
      accent: '#FDE047',
      border: '#CA8A04'
    },
    {
      id: 'bank-cimb',
      category: 'classic',
      name: 'CIMB Crimson',
      baseColor: '#7F1D1D',
      bg: 'linear-gradient(135deg, #6B0F1A 0%, #B91C1C 52%, #DC2626 100%)',
      overlayKey: 'arcs',
      textTone: 'light',
      accent: '#FCA5A5',
      border: '#EF4444'
    },
    {
      id: 'bank-public',
      category: 'classic',
      name: 'Public Heritage',
      baseColor: '#4C0519',
      bg: 'linear-gradient(135deg, #450A0A 0%, #881337 54%, #BE123C 100%)',
      overlayKey: 'waves',
      textTone: 'light',
      accent: '#FDA4AF',
      border: '#E11D48'
    },
    {
      id: 'bank-hlb',
      category: 'classic',
      name: 'HLB Cobalt',
      baseColor: '#0B2559',
      bg: 'linear-gradient(135deg, #0B2559 0%, #1D4ED8 55%, #0284C7 100%)',
      overlayKey: 'diagonal',
      textTone: 'light',
      accent: '#93C5FD',
      border: '#3B82F6'
    },
    {
      id: 'bank-rhb',
      category: 'classic',
      name: 'RHB Horizon',
      baseColor: '#0C4A6E',
      bg: 'linear-gradient(135deg, #0C4A6E 0%, #0284C7 55%, #0EA5E9 100%)',
      overlayKey: 'waves',
      textTone: 'light',
      accent: '#BAE6FD',
      border: '#38BDF8'
    },
    {
      id: 'bank-tng',
      category: 'classic',
      name: 'TNG Azure',
      baseColor: '#075985',
      bg: 'linear-gradient(135deg, #075985 0%, #0070BA 52%, #0891B2 100%)',
      overlayKey: 'arcs',
      textTone: 'light',
      accent: '#A5F3FC',
      border: '#06B6D4'
    },
    {
      id: 'bank-cash',
      category: 'classic',
      name: 'Cash Emerald',
      baseColor: '#064E3B',
      bg: 'linear-gradient(135deg, #064E3B 0%, #047857 52%, #10B981 100%)',
      overlayKey: 'guilloche',
      textTone: 'light',
      accent: '#6EE7B7',
      border: '#10B981'
    },

    // Metallic / Titanium (4)
    {
      id: 'metal-silver',
      category: 'metallic',
      name: 'Brushed Silver',
      baseColor: '#CBD5E1',
      bg: 'linear-gradient(135deg, #CBD5E1 0%, #F1F5F9 38%, #CBD5E1 68%, #94A3B8 100%)',
      overlayKey: 'brushed',
      textTone: 'dark',
      metallicSheen: true,
      accent: '#0F172A',
      border: '#94A3B8'
    },
    {
      id: 'metal-black',
      category: 'metallic',
      name: 'Matte Black',
      baseColor: '#09090B',
      bg: 'linear-gradient(135deg, #09090B 0%, #18181B 48%, #27272A 82%, #0F172A 100%)',
      overlayKey: 'brushed',
      textTone: 'light',
      metallicSheen: true,
      accent: '#E4E4E7',
      border: '#3F3F46'
    },
    {
      id: 'metal-rosegold',
      category: 'metallic',
      name: 'Rose Gold',
      baseColor: '#884A4A',
      bg: 'linear-gradient(135deg, #7F4444 0%, #C07F77 45%, #DDB1AA 75%, #965B54 100%)',
      overlayKey: 'brushed',
      textTone: 'light',
      metallicSheen: true,
      accent: '#FFF1F2',
      border: '#E2B4AD'
    },
    {
      id: 'metal-graphite',
      category: 'metallic',
      name: 'Deep Graphite',
      baseColor: '#1E293B',
      bg: 'linear-gradient(135deg, #1E293B 0%, #334155 48%, #475569 78%, #1E293B 100%)',
      overlayKey: 'brushed',
      textTone: 'light',
      metallicSheen: true,
      accent: '#CBD5E1',
      border: '#64748B'
    },

    // Mesh Gradients (4)
    {
      id: 'mesh-ocean',
      category: 'mesh',
      name: 'Ocean Blue',
      baseColor: '#0B2559',
      bg: 'radial-gradient(at 15% 15%, #38BDF8 0px, transparent 52%), radial-gradient(at 88% 20%, #6366F1 0px, transparent 50%), radial-gradient(at 72% 90%, #0EA5E9 0px, transparent 55%), linear-gradient(135deg, #0B2559 0%, #0F172A 100%)',
      overlayKey: '',
      textTone: 'light',
      accent: '#BAE6FD',
      border: '#38BDF8'
    },
    {
      id: 'mesh-aurora',
      category: 'mesh',
      name: 'Aurora Violet',
      baseColor: '#1E1B4B',
      bg: 'radial-gradient(at 18% 18%, #A855F7 0px, transparent 54%), radial-gradient(at 86% 24%, #EC4899 0px, transparent 50%), radial-gradient(at 40% 95%, #22D3EE 0px, transparent 54%), linear-gradient(135deg, #1E1B4B 0%, #312E81 100%)',
      overlayKey: '',
      textTone: 'light',
      accent: '#F5D0FE',
      border: '#A855F7'
    },
    {
      id: 'mesh-sunset',
      category: 'mesh',
      name: 'Sunset Coral',
      baseColor: '#7C2D12',
      bg: 'radial-gradient(at 16% 18%, #FB923C 0px, transparent 55%), radial-gradient(at 85% 22%, #F43F5E 0px, transparent 52%), radial-gradient(at 70% 92%, #A855F7 0px, transparent 54%), linear-gradient(135deg, #7C2D12 0%, #4C1D95 100%)',
      overlayKey: '',
      textTone: 'light',
      accent: '#FED7AA',
      border: '#FB923C'
    },
    {
      id: 'mesh-jade',
      category: 'mesh',
      name: 'Emerald Jade',
      baseColor: '#022C22',
      bg: 'radial-gradient(at 18% 20%, #34D399 0px, transparent 54%), radial-gradient(at 85% 22%, #14B8A6 0px, transparent 52%), radial-gradient(at 70% 90%, #0284C7 0px, transparent 56%), linear-gradient(135deg, #022C22 0%, #064E3B 100%)',
      overlayKey: '',
      textTone: 'light',
      accent: '#A7F3D0',
      border: '#34D399'
    },

    // Minimal Solid (3)
    {
      id: 'minimal-ivory',
      category: 'minimal',
      name: 'Warm Ivory',
      baseColor: '#F5F1E8',
      bg: 'linear-gradient(180deg, #FDFBF7 0%, #EFEAE0 100%)',
      overlayKey: '',
      textTone: 'dark',
      accent: '#1E293B',
      border: '#CBD5E1'
    },
    {
      id: 'minimal-navy',
      category: 'minimal',
      name: 'FinWise Ink',
      baseColor: '#0B2559',
      bg: 'linear-gradient(180deg, #0B2559 0%, #081C44 100%)',
      overlayKey: '',
      textTone: 'light',
      accent: '#93C5FD',
      border: '#1E3A8A'
    },
    {
      id: 'minimal-slate',
      category: 'minimal',
      name: 'Nordic Slate',
      baseColor: '#1E293B',
      bg: 'linear-gradient(180deg, #334155 0%, #1E293B 100%)',
      overlayKey: '',
      textTone: 'light',
      accent: '#CBD5E1',
      border: '#475569'
    }
  ];

  const LEGACY_SKIN_MAP = {
    'obsidian-gold': 'bank-maybank',
    'midnight-sapphire': 'bank-hlb',
    'crimson-reserve': 'bank-cimb',
    'emerald-wealth': 'bank-cash',
    'titanium-silver': 'metal-silver',
    'sunset-copper': 'mesh-sunset',
    'royal-amethyst': 'mesh-aurora',
    'carbon-stealth': 'metal-black'
  };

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

  function getUserKeySuffix() {
    const email = getActiveUserEmail() || 'guest';
    return email.replace(/[^a-z0-9]/g, '_');
  }

  function getStorageKey() {
    return STORAGE_PREFIX + getUserKeySuffix();
  }

  function isPrivacyMode() {
    try {
      return localStorage.getItem(PRIVACY_KEY) === 'true';
    } catch (_) {
      return false;
    }
  }

  function setPrivacyMode(enabled) {
    try {
      localStorage.setItem(PRIVACY_KEY, enabled ? 'true' : 'false');
    } catch (_) {}
    return Boolean(enabled);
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

  function normalizeCustomSkin(cs) {
    if (!cs || typeof cs !== 'object') return null;
    const mode = cs.mode === 'image' ? 'image' : 'gradient';
    const textTone = cs.textTone === 'dark' ? 'dark' : 'light';
    const angle = Number.isFinite(Number(cs.angle)) ? Number(cs.angle) : 135;
    return {
      mode,
      color1: /^#[0-9a-f]{3,8}$/i.test(String(cs.color1 || '')) ? String(cs.color1) : '#0B2559',
      color2: /^#[0-9a-f]{3,8}$/i.test(String(cs.color2 || '')) ? String(cs.color2) : '#0D9488',
      angle,
      imageDataUrl: typeof cs.imageDataUrl === 'string' && cs.imageDataUrl.startsWith('data:image/')
        ? cs.imageDataUrl
        : '',
      textTone
    };
  }

  function resolveSkinId(rawSkinId, idx) {
    if (rawSkinId === 'custom-diy') return 'custom-diy';
    if (LEGACY_SKIN_MAP[rawSkinId]) return LEGACY_SKIN_MAP[rawSkinId];
    if (CARD_SKINS.some(s => s.id === rawSkinId)) return rawSkinId;
    return CARD_SKINS[idx % CARD_SKINS.length].id;
  }

  function normalizeCard(raw, idx) {
    if (!raw || typeof raw !== 'object') return null;
    const cardType = ['credit', 'debit', 'prepaid'].includes(raw.cardType) ? raw.cardType : 'credit';
    const skinId = resolveSkinId(raw.skinId, idx);
    const customSkin = normalizeCustomSkin(raw.customSkin);
    const last4Clean = String(raw.last4 || '').replace(/\D/g, '').slice(-4).padStart(4, '0');
    const sharedId = String(raw.sharedLimitGroupId || '').trim();
    return {
      id: String(raw.id || ('card_' + Date.now() + '_' + idx)),
      bankName: String(raw.bankName || 'Maybank').trim(),
      nickname: String(raw.nickname || raw.bankName || 'My Card').trim(),
      cardType: cardType,
      network: NETWORK_OPTIONS.includes(raw.network) ? raw.network : 'Visa',
      last4: last4Clean || '0000',
      skinId: (skinId === 'custom-diy' && !customSkin) ? CARD_SKINS[0].id : skinId,
      customSkin: customSkin,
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

  /**
   * Loads user's saved cards. Always defaults to [] (0 cards / RM 0.00) on fresh load.
   * Performs a one-time purge of previously auto-seeded legacy mock cards so existing
   * sessions also start clean without hardcoded sample cards.
   */
  function loadCards() {
    const key = getStorageKey();
    const purgeFlag = CLEAN_MOCK_FLAG_PREFIX + getUserKeySuffix();
    try {
      const raw = localStorage.getItem(key);
      if (raw) {
        const parsed = JSON.parse(raw);
        if (Array.isArray(parsed)) {
          let normalized = parsed.map(normalizeCard).filter(Boolean);
          if (!localStorage.getItem(purgeFlag)) {
            const cleaned = normalized.filter(c => !LEGACY_MOCK_IDS.has(c.id));
            localStorage.setItem(purgeFlag, '1');
            if (cleaned.length !== normalized.length) {
              saveCards(cleaned);
              normalized = cleaned;
            }
          }
          return normalized;
        }
      } else {
        localStorage.setItem(purgeFlag, '1');
      }
    } catch (_) {}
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
    const mapped = LEGACY_SKIN_MAP[skinId] || skinId;
    return CARD_SKINS.find(s => s.id === mapped) || CARD_SKINS[0];
  }

  /**
   * Resolves 100% OPAQUE card styling + optional inner SVG overlay markup.
   * Never emits double quotes inside style strings so HTML style attributes stay valid.
   */
  function resolveCardVisual(card) {
    const useCustom = card && card.skinId === 'custom-diy' && card.customSkin;
    if (useCustom) {
      const cs = normalizeCustomSkin(card.customSkin);
      const isDarkText = cs.textTone === 'dark';
      const hasImage = cs.mode === 'image' && Boolean(cs.imageDataUrl);
      const baseColor = hasImage ? (isDarkText ? '#E2E8F0' : '#0F172A') : cs.color1;
      const bgStyle = hasImage
        ? `background-color:${baseColor}; background-image:linear-gradient(135deg, ${isDarkText ? 'rgba(255,255,255,0.42), rgba(255,255,255,0.20)' : 'rgba(15,23,42,0.52), rgba(15,23,42,0.28)'}), url('${cs.imageDataUrl}'); background-size:cover; background-position:center;`
        : `background-color:${baseColor}; background-image:linear-gradient(${cs.angle}deg, ${cs.color1} 0%, ${cs.color2} 100%);`;
      return {
        baseColor,
        bgStyle,
        overlaySvg: '',
        metallicSheen: false,
        isDarkText,
        textColor: isDarkText ? '#0F172A' : '#FFFFFF',
        mutedColor: isDarkText ? '#334155' : '#E2E8F0',
        borderColor: isDarkText ? '#94A3B8' : '#475569',
        innerHighlight: isDarkText ? 'inset 0 1px 0 rgba(255,255,255,0.75)' : 'inset 0 1px 0 rgba(255,255,255,0.32)',
        skinLabel: hasImage ? 'Custom Photo' : 'Custom Gradient'
      };
    }

    const skin = getSkin(card ? card.skinId : CARD_SKINS[0].id);
    const isDarkText = skin.textTone === 'dark';
    const bgStyle = `background-color:${skin.baseColor}; background-image:${skin.bg};`;

    return {
      baseColor: skin.baseColor,
      bgStyle,
      overlaySvg: skin.overlayKey ? (SVG_OVERLAY_MARKUP[skin.overlayKey] || '') : '',
      metallicSheen: Boolean(skin.metallicSheen),
      isDarkText,
      textColor: isDarkText ? '#0F172A' : '#FFFFFF',
      mutedColor: isDarkText ? '#334155' : '#E2E8F0',
      borderColor: skin.border || (isDarkText ? '#94A3B8' : '#334155'),
      innerHighlight: isDarkText ? 'inset 0 1px 0 rgba(255,255,255,0.82)' : 'inset 0 1px 0 rgba(255,255,255,0.32)',
      skinLabel: skin.name
    };
  }

  function compressCardImage(file) {
    return new Promise((resolve, reject) => {
      if (!file || !file.type || !file.type.startsWith('image/')) {
        reject(new Error('Please select a valid image file.'));
        return;
      }
      const reader = new FileReader();
      reader.onerror = () => reject(new Error('Unable to read selected image.'));
      reader.onload = () => {
        const img = new Image();
        img.onerror = () => reject(new Error('Unable to decode selected image.'));
        img.onload = () => {
          const targetW = 720;
          const targetH = Math.round(targetW / 1.586);
          const canvas = document.createElement('canvas');
          canvas.width = targetW;
          canvas.height = targetH;
          const ctx = canvas.getContext('2d');
          const imgRatio = img.width / img.height;
          const targetRatio = targetW / targetH;
          let sx = 0, sy = 0, sw = img.width, sh = img.height;
          if (imgRatio > targetRatio) {
            sw = img.height * targetRatio;
            sx = (img.width - sw) / 2;
          } else {
            sh = img.width / targetRatio;
            sy = (img.height - sh) / 2;
          }
          ctx.drawImage(img, sx, sy, sw, sh, 0, 0, targetW, targetH);
          resolve(canvas.toDataURL('image/jpeg', 0.78));
        };
        img.src = reader.result;
      };
      reader.readAsDataURL(file);
    });
  }

  function formatMoney(amount, masked) {
    const currency = localStorage.getItem('finwise_currency') || 'RM';
    if (masked) return currency + ' •••••';
    const val = Number(amount);
    const safe = Number.isFinite(val) ? val : 0;
    if (global.FinWiseCurrency && typeof global.FinWiseCurrency.formatCurrency === 'function') {
      return global.FinWiseCurrency.formatCurrency(safe, currency);
    }
    return currency + ' ' + safe.toLocaleString('en-MY', {
      minimumFractionDigits: 2,
      maximumFractionDigits: 2
    });
  }

  function formatLast4(last4, masked) {
    if (masked) return '•••• ••••';
    return '•••• ' + String(last4 || '0000').slice(-4).padStart(4, '0');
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
        hasGroupId: false,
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
        return global.FinWiseAccountPicker.renderLogoHtml(acc, size || 'sm');
      }
    }
    const initials = String(bankName || 'BK').trim().slice(0, 2).toUpperCase();
    return `<span class="w-6 h-6 rounded-md bg-slate-900 text-white text-[10px] font-extrabold flex items-center justify-center shrink-0">${initials}</span>`;
  }

  function getAvailableBanks() {
    if (global.FinWiseAccountPicker && typeof global.FinWiseAccountPicker.getAccounts === 'function') {
      return global.FinWiseAccountPicker.getAccounts();
    }
    return [
      { id: 'acc_cash', name: 'Cash', type: 'Cash' },
      { id: 'acc_bank_mbb', name: 'Maybank', type: 'Bank' },
      { id: 'acc_bank_cimb', name: 'CIMB Bank', type: 'Bank' },
      { id: 'acc_bank_pbb', name: 'Public Bank', type: 'Bank' },
      { id: 'acc_bank_rhb', name: 'RHB Bank', type: 'Bank' },
      { id: 'acc_bank_hlb', name: 'Hong Leong Bank', type: 'Bank' },
      { id: 'acc_ewallet_tng', name: "Touch 'n Go eWallet", type: 'E-Wallet' },
      { id: 'acc_digibank_gx', name: 'GXBank', type: 'Digital Bank' }
    ];
  }

  const extensions = {
    ocrScanner: {
      status: 'phase-2',
      label: 'Card OCR Scan',
      description: 'Point your camera at any physical bank card to auto-capture issuer, last 4 digits, and network via on-device / Gemini Vision OCR.',
      handler: null
    },
    cardStudio: {
      status: 'phase-2',
      label: 'DIY Card Studio Export',
      description: 'Export your custom-designed digital card as a high-resolution PNG share card or Apple Wallet style pass.',
      handler: null
    }
  };

  global.FinWiseCardWallet = {
    SKIN_CATEGORIES,
    CARD_SKINS,
    NETWORK_OPTIONS,
    loadCards,
    saveCards,
    getSkin,
    resolveCardVisual,
    compressCardImage,
    isPrivacyMode,
    setPrivacyMode,
    formatMoney,
    formatLast4,
    computeBillingCycle,
    computePortfolioMetrics,
    getCardLimitContext,
    renderBankBadgeHtml,
    getAvailableBanks,
    extensions
  };
})(window);
