/**
 * FinWise ArkFlow-Style Digital Card Wallet Engine (Upgraded Interactive Edition)
 * - 18 curated original SVG/CSS card skins across 4 categories + Custom DIY (2-color gradient / local image + contrast toggle)
 * - Realistic ISO/IEC 7810 ID-1 card proportions (1.586:1)
 * - Shared Credit Limit Grouping (sharedLimitGroupId: limit counted once, balances summed)
 * - Dynamic Recurring Billing Cycle & Smart Due Reminders (suppressed automatically when currentBalance <= 0)
 * - Privacy Mode (masks balances & last 4 digits)
 * - Strict per-user localStorage isolation (demo@finwise-app.xyz seeded cleanly)
 */
(function (global) {
  'use strict';

  const STORAGE_PREFIX = 'finwise_card_wallet_v1_';
  const PRIVACY_KEY = 'finwise_card_wallet_privacy_v1';
  const DEMO_EMAIL = 'demo@finwise-app.xyz';

  const SKIN_CATEGORIES = [
    { id: 'classic', label: 'Classic & Banks' },
    { id: 'metallic', label: 'Metallic / Titanium' },
    { id: 'mesh', label: 'Mesh Gradients' },
    { id: 'minimal', label: 'Minimal Solid' },
    { id: 'diy', label: 'Custom DIY' }
  ];

  // Original subtle inline SVG textures for card faces (data-URI encoded, zero external assets)
  const SVG_PATTERNS = {
    waves: `url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 400 252'%3E%3Cpath d='M-20 190 Q100 110 220 175 T420 140 L420 260 L-20 260 Z' fill='rgba(255,255,255,0.08)'/%3E%3Cpath d='M-20 220 Q130 145 250 205 T420 175 L420 260 L-20 260 Z' fill='rgba(255,255,255,0.06)'/%3E%3C/svg%3E")`,
    brushed: `url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='120' height='120' viewBox='0 0 120 120'%3E%3Cg stroke='rgba(255,255,255,0.09)' stroke-width='0.6'%3E%3Cline x1='0' y1='10' x2='120' y2='10'/%3E%3Cline x1='0' y1='26' x2='120' y2='26'/%3E%3Cline x1='0' y1='44' x2='120' y2='44'/%3E%3Cline x1='0' y1='64' x2='120' y2='64'/%3E%3Cline x1='0' y1='82' x2='120' y2='82'/%3E%3Cline x1='0' y1='104' x2='120' y2='104'/%3E%3C/g%3E%3C/svg%3E")`,
    arcs: `url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 400 252'%3E%3Ccircle cx='330' cy='30' r='135' fill='none' stroke='rgba(255,255,255,0.14)' stroke-width='1.5'/%3E%3Ccircle cx='330' cy='30' r='95' fill='none' stroke='rgba(255,255,255,0.10)' stroke-width='1.2'/%3E%3Ccircle cx='330' cy='30' r='55' fill='none' stroke='rgba(255,255,255,0.08)' stroke-width='1'/%3E%3C/svg%3E")`,
    guilloche: `url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 400 252'%3E%3Cpath d='M0 60 C100 10 300 110 400 60 M0 95 C100 45 300 145 400 95 M0 130 C100 80 300 180 400 130 M0 165 C100 115 300 215 400 165' fill='none' stroke='rgba(255,255,255,0.10)' stroke-width='1.2'/%3E%3C/svg%3E")`,
    diagonal: `url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 400 252'%3E%3Cpolygon points='230,0 400,0 400,252 140,252' fill='rgba(255,255,255,0.06)'/%3E%3Cpolygon points='300,0 400,0 400,190' fill='rgba(255,255,255,0.05)'/%3E%3C/svg%3E")`
  };

  // 18 Curated Original Skins across 4 Categories
  const CARD_SKINS = [
    // a) Classic & Bank-Inspired (7)
    {
      id: 'bank-maybank',
      category: 'classic',
      name: 'Maybank Gold',
      bg: 'linear-gradient(135deg, #111827 0%, #1F2937 46%, #A16207 82%, #EAB308 100%)',
      pattern: SVG_PATTERNS.diagonal,
      textTone: 'light',
      accent: '#FDE047',
      border: 'rgba(253,224,71,0.38)'
    },
    {
      id: 'bank-cimb',
      category: 'classic',
      name: 'CIMB Crimson',
      bg: 'linear-gradient(135deg, #6B0F1A 0%, #B91C1C 52%, #DC2626 100%)',
      pattern: SVG_PATTERNS.arcs,
      textTone: 'light',
      accent: '#FCA5A5',
      border: 'rgba(252,165,165,0.34)'
    },
    {
      id: 'bank-public',
      category: 'classic',
      name: 'Public Heritage',
      bg: 'linear-gradient(135deg, #450A0A 0%, #881337 54%, #BE123C 100%)',
      pattern: SVG_PATTERNS.waves,
      textTone: 'light',
      accent: '#FDA4AF',
      border: 'rgba(253,164,175,0.32)'
    },
    {
      id: 'bank-hlb',
      category: 'classic',
      name: 'HLB Cobalt',
      bg: 'linear-gradient(135deg, #0B2559 0%, #1D4ED8 55%, #0284C7 100%)',
      pattern: SVG_PATTERNS.diagonal,
      textTone: 'light',
      accent: '#93C5FD',
      border: 'rgba(147,197,253,0.36)'
    },
    {
      id: 'bank-rhb',
      category: 'classic',
      name: 'RHB Horizon',
      bg: 'linear-gradient(135deg, #0C4A6E 0%, #0284C7 55%, #38BDF8 100%)',
      pattern: SVG_PATTERNS.waves,
      textTone: 'light',
      accent: '#BAE6FD',
      border: 'rgba(186,230,253,0.36)'
    },
    {
      id: 'bank-tng',
      category: 'classic',
      name: 'TNG Azure',
      bg: 'linear-gradient(135deg, #075985 0%, #0070BA 52%, #06B6D4 100%)',
      pattern: SVG_PATTERNS.arcs,
      textTone: 'light',
      accent: '#A5F3FC',
      border: 'rgba(165,243,252,0.38)'
    },
    {
      id: 'bank-cash',
      category: 'classic',
      name: 'Cash Emerald',
      bg: 'linear-gradient(135deg, #064E3B 0%, #047857 52%, #10B981 100%)',
      pattern: SVG_PATTERNS.guilloche,
      textTone: 'light',
      accent: '#6EE7B7',
      border: 'rgba(110,231,183,0.36)'
    },

    // b) Metallic / Titanium (4)
    {
      id: 'metal-silver',
      category: 'metallic',
      name: 'Brushed Silver',
      bg: 'linear-gradient(135deg, #E2E8F0 0%, #F8FAFC 38%, #CBD5E1 68%, #94A3B8 100%)',
      pattern: SVG_PATTERNS.brushed,
      textTone: 'dark',
      metallicSheen: true,
      accent: '#0F172A',
      border: 'rgba(15,23,42,0.18)'
    },
    {
      id: 'metal-black',
      category: 'metallic',
      name: 'Matte Black',
      bg: 'linear-gradient(135deg, #09090B 0%, #18181B 48%, #27272A 82%, #0F172A 100%)',
      pattern: SVG_PATTERNS.brushed,
      textTone: 'light',
      metallicSheen: true,
      accent: '#E4E4E7',
      border: 'rgba(255,255,255,0.2)'
    },
    {
      id: 'metal-rosegold',
      category: 'metallic',
      name: 'Rose Gold',
      bg: 'linear-gradient(135deg, #884A4A 0%, #C88B83 45%, #E8BFB8 75%, #9D635C 100%)',
      pattern: SVG_PATTERNS.brushed,
      textTone: 'light',
      metallicSheen: true,
      accent: '#FFF1F2',
      border: 'rgba(255,241,242,0.38)'
    },
    {
      id: 'metal-graphite',
      category: 'metallic',
      name: 'Deep Graphite',
      bg: 'linear-gradient(135deg, #1E293B 0%, #334155 48%, #475569 78%, #1E293B 100%)',
      pattern: SVG_PATTERNS.brushed,
      textTone: 'light',
      metallicSheen: true,
      accent: '#CBD5E1',
      border: 'rgba(203,213,225,0.32)'
    },

    // c) Mesh Gradients (4)
    {
      id: 'mesh-ocean',
      category: 'mesh',
      name: 'Ocean Blue',
      bg: 'radial-gradient(at 15% 15%, #38BDF8 0px, transparent 52%), radial-gradient(at 88% 20%, #6366F1 0px, transparent 50%), radial-gradient(at 72% 90%, #0EA5E9 0px, transparent 55%), linear-gradient(135deg, #0B2559 0%, #0F172A 100%)',
      pattern: '',
      textTone: 'light',
      accent: '#BAE6FD',
      border: 'rgba(186,230,253,0.34)'
    },
    {
      id: 'mesh-aurora',
      category: 'mesh',
      name: 'Aurora Violet',
      bg: 'radial-gradient(at 18% 18%, #A855F7 0px, transparent 54%), radial-gradient(at 86% 24%, #EC4899 0px, transparent 50%), radial-gradient(at 40% 95%, #22D3EE 0px, transparent 54%), linear-gradient(135deg, #1E1B4B 0%, #312E81 100%)',
      pattern: '',
      textTone: 'light',
      accent: '#F5D0FE',
      border: 'rgba(245,208,254,0.36)'
    },
    {
      id: 'mesh-sunset',
      category: 'mesh',
      name: 'Sunset Coral',
      bg: 'radial-gradient(at 16% 18%, #FB923C 0px, transparent 55%), radial-gradient(at 85% 22%, #F43F5E 0px, transparent 52%), radial-gradient(at 70% 92%, #A855F7 0px, transparent 54%), linear-gradient(135deg, #7C2D12 0%, #4C1D95 100%)',
      pattern: '',
      textTone: 'light',
      accent: '#FED7AA',
      border: 'rgba(254,215,170,0.36)'
    },
    {
      id: 'mesh-jade',
      category: 'mesh',
      name: 'Emerald Jade',
      bg: 'radial-gradient(at 18% 20%, #34D399 0px, transparent 54%), radial-gradient(at 85% 22%, #14B8A6 0px, transparent 52%), radial-gradient(at 70% 90%, #0284C7 0px, transparent 56%), linear-gradient(135deg, #022C22 0%, #064E3B 100%)',
      pattern: '',
      textTone: 'light',
      accent: '#A7F3D0',
      border: 'rgba(167,243,208,0.35)'
    },

    // d) Minimal Solid (3)
    {
      id: 'minimal-ivory',
      category: 'minimal',
      name: 'Warm Ivory',
      bg: 'linear-gradient(180deg, #FDFBF7 0%, #F3EFE6 100%)',
      pattern: '',
      textTone: 'dark',
      accent: '#1E293B',
      border: 'rgba(15,23,42,0.14)'
    },
    {
      id: 'minimal-navy',
      category: 'minimal',
      name: 'FinWise Ink',
      bg: 'linear-gradient(180deg, #0B2559 0%, #081C44 100%)',
      pattern: '',
      textTone: 'light',
      accent: '#93C5FD',
      border: 'rgba(255,255,255,0.18)'
    },
    {
      id: 'minimal-slate',
      category: 'minimal',
      name: 'Nordic Slate',
      bg: 'linear-gradient(180deg, #334155 0%, #1E293B 100%)',
      pattern: '',
      textTone: 'light',
      accent: '#CBD5E1',
      border: 'rgba(255,255,255,0.18)'
    }
  ];

  // Legacy skin ID fallback mapping so existing saved cards upgrade seamlessly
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

  function isDemoUser() {
    const email = getActiveUserEmail();
    return email === DEMO_EMAIL || localStorage.getItem('finwise_demo_mode') === 'true';
  }

  function getStorageKey() {
    const email = getActiveUserEmail() || 'guest';
    return STORAGE_PREFIX + email.replace(/[^a-z0-9]/g, '_');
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

  function buildDemoCards() {
    return [
      {
        id: 'card_demo_mbb_amex',
        bankName: 'Maybank',
        nickname: 'Maybank 2 Gold Amex',
        cardType: 'credit',
        network: 'Amex',
        last4: '4821',
        skinId: 'bank-maybank',
        customSkin: null,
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
        skinId: 'mesh-ocean',
        customSkin: null,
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
        skinId: 'bank-cimb',
        customSkin: null,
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
        nickname: 'GX Titanium Debit',
        cardType: 'debit',
        network: 'Mastercard',
        last4: '7712',
        skinId: 'metal-silver',
        customSkin: null,
        creditLimit: 0,
        currentBalance: 0,
        statementDay: 1,
        dueDay: 1,
        annualFee: 0,
        sharedLimitGroupId: '',
        sharedLimitGroupName: '',
        notes: '1% unlimited cashback on overseas & local debit spend.'
      },
      {
        id: 'card_demo_tng_ewallet',
        bankName: "Touch 'n Go eWallet",
        nickname: 'TNG Visa Card',
        cardType: 'prepaid',
        network: 'Visa',
        last4: '2058',
        skinId: 'bank-tng',
        customSkin: null,
        creditLimit: 0,
        currentBalance: 0,
        statementDay: 1,
        dueDay: 1,
        annualFee: 0,
        sharedLimitGroupId: '',
        sharedLimitGroupName: '',
        notes: 'Numberless prepaid Visa linked directly to TNG eWallet balance.'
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
    const mapped = LEGACY_SKIN_MAP[skinId] || skinId;
    return CARD_SKINS.find(s => s.id === mapped) || CARD_SKINS[0];
  }

  /**
   * Resolves concrete CSS styling + text contrast tokens for any card (preset or Custom DIY).
   */
  function resolveCardVisual(card) {
    const useCustom = card && card.skinId === 'custom-diy' && card.customSkin;
    if (useCustom) {
      const cs = normalizeCustomSkin(card.customSkin);
      const isDarkText = cs.textTone === 'dark';
      const hasImage = cs.mode === 'image' && Boolean(cs.imageDataUrl);
      const bgStyle = hasImage
        ? `background-image: linear-gradient(135deg, ${isDarkText ? 'rgba(255,255,255,0.48), rgba(255,255,255,0.22)' : 'rgba(15,23,42,0.52), rgba(15,23,42,0.28)'}), url('${cs.imageDataUrl}'); background-size: cover; background-position: center;`
        : `background: linear-gradient(${cs.angle}deg, ${cs.color1} 0%, ${cs.color2} 100%);`;
      return {
        bgStyle,
        pattern: '',
        metallicSheen: false,
        isDarkText,
        textColor: isDarkText ? '#0F172A' : '#FFFFFF',
        mutedColor: isDarkText ? 'rgba(15,23,42,0.72)' : 'rgba(255,255,255,0.78)',
        borderColor: isDarkText ? 'rgba(15,23,42,0.18)' : 'rgba(255,255,255,0.26)',
        innerHighlight: isDarkText ? 'inset 0 1px 0 rgba(255,255,255,0.65)' : 'inset 0 1px 0 rgba(255,255,255,0.28)',
        skinLabel: hasImage ? 'Custom Photo' : 'Custom Gradient'
      };
    }

    const skin = getSkin(card ? card.skinId : CARD_SKINS[0].id);
    const isDarkText = skin.textTone === 'dark';
    const bgStyle = skin.pattern
      ? `background-image: ${skin.pattern}, ${skin.bg}; background-size: cover, cover; background-position: center, center;`
      : `background: ${skin.bg};`;

    return {
      bgStyle,
      pattern: skin.pattern || '',
      metallicSheen: Boolean(skin.metallicSheen),
      isDarkText,
      textColor: isDarkText ? '#0F172A' : '#FFFFFF',
      mutedColor: isDarkText ? 'rgba(15,23,42,0.68)' : 'rgba(255,255,255,0.78)',
      borderColor: skin.border || (isDarkText ? 'rgba(15,23,42,0.16)' : 'rgba(255,255,255,0.24)'),
      innerHighlight: isDarkText ? 'inset 0 1px 0 rgba(255,255,255,0.75)' : 'inset 0 1px 0 rgba(255,255,255,0.28)',
      skinLabel: skin.name
    };
  }

  /**
   * Compresses a user-selected local image file to a lightweight 1.586:1 JPEG data URL
   * so custom DIY card photos stay crisp without exceeding localStorage quotas.
   */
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
          // Center-crop cover fit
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
    buildDemoCards,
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
    isDemoUser,
    extensions
  };
})(window);
