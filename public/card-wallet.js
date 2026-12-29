/**
 * FinWise Luxury Digital Card Wallet Engine (arkLab / Apple Wallet Edition)
 * - Starts cleanly empty (0 cards / RM 0.00) — zero hardcoded sample cards
 * - Centralized CARD_SKIN_CATALOG supporting full-bleed /card-skins/<filename>.png artwork
 * - Graceful high-class procedural metallic/matte fallback textures (Brushed Titanium, Obsidian Matte Black,
 *   Brushed Gold Foil, Midnight Carbon, Pearl Silver) — zero cheap bright gradients, zero broken images
 * - Custom DIY Gallery upload (supports arkLab cards) + "Show Artwork Only (Minimal)" toggle
 * - Shared Credit Limit Grouping (sharedLimitGroupId: limit counted once, balances summed)
 * - Recurring Billing Cycle & Smart Due Reminders (suppressed automatically when currentBalance <= 0)
 * - Privacy Mode & strict per-user localStorage isolation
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

  // Tracks missing /card-skins/*.png paths once per session to avoid repeated 404 requests
  const failedSkinUrls = new Set();

  const SKIN_CATEGORIES = [
    { id: 'malaysia', label: 'Malaysia Luxury' },
    { id: 'global', label: 'Global Prestige' },
    { id: 'textures', label: 'Metal & Matte' },
    { id: 'diy', label: 'Upload Custom' }
  ];

  /**
   * High-class procedural luxury material presets (100% opaque, fine metallic/matte finishes).
   * Used both as standalone finishes and as graceful fallbacks when a /card-skins/*.png file
   * has not been added to public/card-skins/ yet.
   */
  const PROCEDURAL_FINISHES = {
    'obsidian-matte': {
      baseColor: '#0C0E12',
      bg: 'repeating-linear-gradient(90deg, rgba(255,255,255,0.014) 0px, rgba(255,255,255,0.014) 1px, transparent 1px, transparent 3px), linear-gradient(145deg, #181B22 0%, #0E1015 48%, #07080B 100%)',
      textTone: 'light',
      chipTone: 'gold',
      accent: '#D4AF37',
      border: '#2A2F3A',
      foilSheen: true
    },
    'brushed-titanium': {
      baseColor: '#C5CCD4',
      bg: 'repeating-linear-gradient(90deg, rgba(255,255,255,0.22) 0px, rgba(255,255,255,0.22) 1px, rgba(15,23,42,0.03) 1px, rgba(15,23,42,0.03) 2px), linear-gradient(135deg, #B8C0CA 0%, #E2E7ED 36%, #C3CBD4 66%, #9AA4B0 100%)',
      textTone: 'dark',
      chipTone: 'silver',
      accent: '#1E293B',
      border: '#8E99A7',
      foilSheen: true
    },
    'brushed-gold': {
      baseColor: '#9E7B34',
      bg: 'repeating-linear-gradient(90deg, rgba(255,250,230,0.16) 0px, rgba(255,250,230,0.16) 1px, rgba(70,45,5,0.04) 1px, rgba(70,45,5,0.04) 2px), linear-gradient(135deg, #8B6926 0%, #C7A455 38%, #DEC078 62%, #8F6C28 100%)',
      textTone: 'dark',
      chipTone: 'gold',
      accent: '#231907',
      border: '#D4B46A',
      foilSheen: true
    },
    'midnight-carbon': {
      baseColor: '#101521',
      bg: 'repeating-linear-gradient(135deg, rgba(255,255,255,0.025) 0px, rgba(255,255,255,0.025) 2px, transparent 2px, transparent 6px), linear-gradient(145deg, #1B2436 0%, #101624 52%, #090D16 100%)',
      textTone: 'light',
      chipTone: 'silver',
      accent: '#94A3B8',
      border: '#2B3548',
      foilSheen: true
    },
    'pearl-silver': {
      baseColor: '#DCE1E8',
      bg: 'repeating-linear-gradient(120deg, rgba(255,255,255,0.28) 0px, rgba(255,255,255,0.28) 1px, transparent 1px, transparent 4px), linear-gradient(145deg, #EEF1F5 0%, #DCE1E8 50%, #C7CFD9 100%)',
      textTone: 'dark',
      chipTone: 'silver',
      accent: '#0F172A',
      border: '#B6C0CE',
      foilSheen: true
    },
    'bordeaux-velvet': {
      baseColor: '#2B0B12',
      bg: 'repeating-linear-gradient(90deg, rgba(255,255,255,0.018) 0px, rgba(255,255,255,0.018) 1px, transparent 1px, transparent 3px), linear-gradient(145deg, #4A111D 0%, #2B0B12 54%, #1A060A 100%)',
      textTone: 'light',
      chipTone: 'gold',
      accent: '#E2B890',
      border: '#68202F',
      foilSheen: true
    },
    'sapphire-reserve': {
      baseColor: '#0C1A34',
      bg: 'repeating-linear-gradient(90deg, rgba(255,255,255,0.018) 0px, rgba(255,255,255,0.018) 1px, transparent 1px, transparent 3px), linear-gradient(145deg, #162E5C 0%, #0C1A34 55%, #071022 100%)',
      textTone: 'light',
      chipTone: 'silver',
      accent: '#93C5FD',
      border: '#26437A',
      foilSheen: true
    },
    'palladium-gunmetal': {
      baseColor: '#1B1F26',
      bg: 'repeating-linear-gradient(90deg, rgba(255,255,255,0.04) 0px, rgba(255,255,255,0.04) 1px, transparent 1px, transparent 3px), linear-gradient(135deg, #2D333D 0%, #1C2028 48%, #101318 100%)',
      textTone: 'light',
      chipTone: 'silver',
      accent: '#CBD5E1',
      border: '#3F4754',
      foilSheen: true
    }
  };

  /**
   * Centralized CARD_SKIN_CATALOG:
   * Drop real PNG artwork into public/card-skins/<filename> and it automatically renders
   * full-bleed (object-cover). If absent, renders the paired luxury procedural finish.
   */
  const CARD_SKIN_CATALOG = [
    // Malaysia Luxury (5)
    {
      id: 'maybank-world-elite',
      category: 'malaysia',
      name: 'Maybank World Elite',
      issuer: 'Maybank',
      tier: 'World Elite Mastercard',
      imageUrl: '/card-skins/maybank-world-elite.png',
      fallbackFinish: 'obsidian-matte',
      accentColor: '#E5C158',
      defaultNetwork: 'Mastercard'
    },
    {
      id: 'cimb-preferred-world',
      category: 'malaysia',
      name: 'CIMB Preferred World',
      issuer: 'CIMB Bank',
      tier: 'Preferred World Debit',
      imageUrl: '/card-skins/cimb-preferred-world.png',
      fallbackFinish: 'bordeaux-velvet',
      accentColor: '#E5B887',
      defaultNetwork: 'Mastercard'
    },
    {
      id: 'hsbc-premier',
      category: 'malaysia',
      name: 'HSBC Premier',
      issuer: 'HSBC Bank Malaysia',
      tier: 'Premier World',
      imageUrl: '/card-skins/hsbc-premier.png',
      fallbackFinish: 'palladium-gunmetal',
      accentColor: '#DC2626',
      defaultNetwork: 'Mastercard'
    },
    {
      id: 'public-bank-infinite',
      category: 'malaysia',
      name: 'Public Bank Infinite',
      issuer: 'Public Bank',
      tier: 'Visa Infinite',
      imageUrl: '/card-skins/public-bank-infinite.png',
      fallbackFinish: 'midnight-carbon',
      accentColor: '#E2E8F0',
      defaultNetwork: 'Visa'
    },
    {
      id: 'uob-privimiles-elite',
      category: 'malaysia',
      name: 'UOB PRVI Miles Elite',
      issuer: 'UOB Malaysia',
      tier: 'World Mastercard',
      imageUrl: '/card-skins/uob-privimiles-elite.png',
      fallbackFinish: 'sapphire-reserve',
      accentColor: '#93C5FD',
      defaultNetwork: 'Mastercard'
    },

    // Global Prestige (7)
    {
      id: 'amex-centurion',
      category: 'global',
      name: 'Amex Centurion',
      issuer: 'American Express',
      tier: 'Centurion Black',
      imageUrl: '/card-skins/amex-centurion.png',
      fallbackFinish: 'obsidian-matte',
      accentColor: '#CBD5E1',
      defaultNetwork: 'Amex'
    },
    {
      id: 'amex-platinum',
      category: 'global',
      name: 'Amex Platinum',
      issuer: 'American Express',
      tier: 'The Platinum Card',
      imageUrl: '/card-skins/amex-platinum.png',
      fallbackFinish: 'brushed-titanium',
      accentColor: '#1E293B',
      defaultNetwork: 'Amex'
    },
    {
      id: 'amex-gold',
      category: 'global',
      name: 'Amex Gold',
      issuer: 'American Express',
      tier: 'Gold Card',
      imageUrl: '/card-skins/amex-gold.png',
      fallbackFinish: 'brushed-gold',
      accentColor: '#231907',
      defaultNetwork: 'Amex'
    },
    {
      id: 'chase-sapphire-reserve',
      category: 'global',
      name: 'Chase Sapphire Reserve',
      issuer: 'Chase',
      tier: 'Visa Infinite',
      imageUrl: '/card-skins/chase-sapphire-reserve.png',
      fallbackFinish: 'sapphire-reserve',
      accentColor: '#93C5FD',
      defaultNetwork: 'Visa'
    },
    {
      id: 'revolut-ultra',
      category: 'global',
      name: 'Revolut Ultra',
      issuer: 'Revolut',
      tier: 'Platinum-Plated',
      imageUrl: '/card-skins/revolut-ultra.png',
      fallbackFinish: 'pearl-silver',
      accentColor: '#0F172A',
      defaultNetwork: 'Visa'
    },
    {
      id: 'jp-morgan-reserve',
      category: 'global',
      name: 'J.P. Morgan Reserve',
      issuer: 'J.P. Morgan',
      tier: 'Palladium Reserve',
      imageUrl: '/card-skins/jp-morgan-reserve.png',
      fallbackFinish: 'palladium-gunmetal',
      accentColor: '#E2E8F0',
      defaultNetwork: 'Visa'
    },
    {
      id: 'ubs-visa-platinum',
      category: 'global',
      name: 'UBS Visa Platinum',
      issuer: 'UBS',
      tier: 'Private Wealth',
      imageUrl: '/card-skins/ubs-visa-platinum.png',
      fallbackFinish: 'midnight-carbon',
      accentColor: '#E2E8F0',
      defaultNetwork: 'Visa'
    },

    // Bespoke Metal & Matte Procedural Finishes (5)
    {
      id: 'finish-obsidian-matte',
      category: 'textures',
      name: 'Obsidian Matte Black',
      issuer: 'Bespoke Finish',
      tier: 'Anodized Matte',
      imageUrl: '',
      fallbackFinish: 'obsidian-matte',
      accentColor: '#D4AF37',
      defaultNetwork: 'Visa'
    },
    {
      id: 'finish-brushed-titanium',
      category: 'textures',
      name: 'Brushed Titanium',
      issuer: 'Bespoke Finish',
      tier: 'Satin Metal',
      imageUrl: '',
      fallbackFinish: 'brushed-titanium',
      accentColor: '#1E293B',
      defaultNetwork: 'Mastercard'
    },
    {
      id: 'finish-brushed-gold',
      category: 'textures',
      name: 'Brushed Gold Foil',
      issuer: 'Bespoke Finish',
      tier: '24K Satin Foil',
      imageUrl: '',
      fallbackFinish: 'brushed-gold',
      accentColor: '#231907',
      defaultNetwork: 'Amex'
    },
    {
      id: 'finish-midnight-carbon',
      category: 'textures',
      name: 'Midnight Carbon',
      issuer: 'Bespoke Finish',
      tier: 'Micro-Woven Carbon',
      imageUrl: '',
      fallbackFinish: 'midnight-carbon',
      accentColor: '#94A3B8',
      defaultNetwork: 'Visa'
    },
    {
      id: 'finish-pearl-silver',
      category: 'textures',
      name: 'Pearl Silver',
      issuer: 'Bespoke Finish',
      tier: 'Architectural Satin',
      imageUrl: '',
      fallbackFinish: 'pearl-silver',
      accentColor: '#0F172A',
      defaultNetwork: 'Mastercard'
    }
  ];

  // Backward-compatible mapping from older gradient skin IDs to luxury equivalents
  const LEGACY_SKIN_MAP = {
    'bank-maybank': 'maybank-world-elite',
    'bank-cimb': 'cimb-preferred-world',
    'bank-public': 'public-bank-infinite',
    'bank-hlb': 'uob-privimiles-elite',
    'bank-rhb': 'chase-sapphire-reserve',
    'bank-tng': 'finish-midnight-carbon',
    'bank-cash': 'finish-obsidian-matte',
    'metal-silver': 'finish-brushed-titanium',
    'metal-black': 'finish-obsidian-matte',
    'metal-rosegold': 'finish-brushed-gold',
    'metal-graphite': 'jp-morgan-reserve',
    'mesh-ocean': 'chase-sapphire-reserve',
    'mesh-aurora': 'finish-midnight-carbon',
    'mesh-sunset': 'cimb-preferred-world',
    'mesh-jade': 'finish-obsidian-matte',
    'minimal-ivory': 'finish-pearl-silver',
    'minimal-navy': 'uob-privimiles-elite',
    'minimal-slate': 'ubs-visa-platinum',
    'obsidian-gold': 'maybank-world-elite',
    'midnight-sapphire': 'chase-sapphire-reserve',
    'crimson-reserve': 'cimb-preferred-world',
    'emerald-wealth': 'finish-obsidian-matte',
    'titanium-silver': 'finish-brushed-titanium',
    'sunset-copper': 'finish-brushed-gold',
    'royal-amethyst': 'finish-midnight-carbon',
    'carbon-stealth': 'amex-centurion'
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
    const textTone = cs.textTone === 'dark' ? 'dark' : 'light';
    const imageDataUrl = typeof cs.imageDataUrl === 'string' && cs.imageDataUrl.startsWith('data:image/')
      ? cs.imageDataUrl
      : '';
    return {
      mode: 'image',
      imageDataUrl,
      textTone,
      artworkOnly: Boolean(cs.artworkOnly)
    };
  }

  function resolveSkinId(rawSkinId, idx) {
    if (rawSkinId === 'custom-diy') return 'custom-diy';
    if (LEGACY_SKIN_MAP[rawSkinId]) return LEGACY_SKIN_MAP[rawSkinId];
    if (CARD_SKIN_CATALOG.some(s => s.id === rawSkinId)) return rawSkinId;
    return CARD_SKIN_CATALOG[idx % CARD_SKIN_CATALOG.length].id;
  }

  function normalizeCard(raw, idx) {
    if (!raw || typeof raw !== 'object') return null;
    const cardType = ['credit', 'debit', 'prepaid'].includes(raw.cardType) ? raw.cardType : 'credit';
    const skinId = resolveSkinId(raw.skinId, idx);
    const customSkin = normalizeCustomSkin(raw.customSkin);
    const artworkOnly = Boolean(raw.artworkOnly || (customSkin && customSkin.artworkOnly));
    const last4Clean = String(raw.last4 || '').replace(/\D/g, '').slice(-4).padStart(4, '0');
    const sharedId = String(raw.sharedLimitGroupId || '').trim();
    return {
      id: String(raw.id || ('card_' + Date.now() + '_' + idx)),
      bankName: String(raw.bankName || 'Maybank').trim(),
      nickname: String(raw.nickname || raw.bankName || 'My Card').trim(),
      cardType: cardType,
      network: NETWORK_OPTIONS.includes(raw.network) ? raw.network : 'Visa',
      last4: last4Clean || '0000',
      skinId: (skinId === 'custom-diy' && (!customSkin || !customSkin.imageDataUrl)) ? 'finish-obsidian-matte' : skinId,
      customSkin: customSkin,
      artworkOnly: artworkOnly,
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
   * Loads user's saved cards. Always starts empty ([] -> 0 cards / RM 0.00).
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
    return CARD_SKIN_CATALOG.find(s => s.id === mapped) || CARD_SKIN_CATALOG[0];
  }

  function markImageFailed(url) {
    if (url) failedSkinUrls.add(url);
  }

  function hasImageFailed(url) {
    return Boolean(url && failedSkinUrls.has(url));
  }

  /**
   * Resolves 100% OPAQUE card surface visual properties:
   * - Full-bleed custom uploaded artwork OR /card-skins/<filename>.png with seamless procedural metallic fallback
   * - Crisp inner bevel highlight & guaranteed text contrast
   */
  function resolveCardVisual(card) {
    const isCustom = card && card.skinId === 'custom-diy' && card.customSkin && card.customSkin.imageDataUrl;
    if (isCustom) {
      const cs = card.customSkin;
      const isDarkText = cs.textTone === 'dark';
      const artworkOnly = Boolean(card.artworkOnly || cs.artworkOnly);
      const baseColor = isDarkText ? '#E2E8F0' : '#0C0E12';
      return {
        isCustomImage: true,
        imageUrl: cs.imageDataUrl,
        baseColor,
        bgStyle: `background-color:${baseColor};`,
        scrimStyle: artworkOnly
          ? ''
          : (isDarkText
            ? 'background:linear-gradient(180deg, rgba(255,255,255,0.46) 0%, rgba(255,255,255,0.16) 50%, rgba(255,255,255,0.52) 100%);'
            : 'background:linear-gradient(180deg, rgba(8,10,16,0.56) 0%, rgba(8,10,16,0.18) 50%, rgba(8,10,16,0.62) 100%);'),
        foilSheen: false,
        isDarkText,
        chipTone: isDarkText ? 'silver' : 'gold',
        textColor: isDarkText ? '#0F172A' : '#FFFFFF',
        mutedColor: isDarkText ? '#334155' : '#E2E8F0',
        borderColor: isDarkText ? '#94A3B8' : '#334155',
        innerBevel: 'inset 0 1px 0 rgba(255,255,255,0.28), inset 0 -1px 0 rgba(0,0,0,0.32)',
        artworkOnly,
        skinLabel: 'Custom Artwork',
        tierLabel: ''
      };
    }

    const skin = getSkin(card ? card.skinId : 'finish-obsidian-matte');
    const finish = PROCEDURAL_FINISHES[skin.fallbackFinish] || PROCEDURAL_FINISHES['obsidian-matte'];
    const isDarkText = finish.textTone === 'dark';
    const hasLocalAsset = Boolean(skin.imageUrl && !hasImageFailed(skin.imageUrl));
    const artworkOnly = Boolean(card && card.artworkOnly);

    return {
      isCustomImage: false,
      imageUrl: hasLocalAsset ? skin.imageUrl : '',
      baseColor: finish.baseColor,
      bgStyle: `background-color:${finish.baseColor}; background-image:${finish.bg};`,
      scrimStyle: hasLocalAsset && !artworkOnly
        ? (isDarkText
          ? 'background:linear-gradient(180deg, rgba(255,255,255,0.34) 0%, rgba(255,255,255,0.08) 55%, rgba(255,255,255,0.42) 100%);'
          : 'background:linear-gradient(180deg, rgba(8,10,16,0.44) 0%, rgba(8,10,16,0.12) 55%, rgba(8,10,16,0.52) 100%);')
        : '',
      foilSheen: Boolean(finish.foilSheen),
      isDarkText,
      chipTone: finish.chipTone || 'gold',
      textColor: isDarkText ? '#0F172A' : '#FFFFFF',
      mutedColor: isDarkText ? '#334155' : '#D5DCE6',
      borderColor: finish.border,
      innerBevel: isDarkText
        ? 'inset 0 1px 0 rgba(255,255,255,0.82), inset 0 -1px 0 rgba(15,23,42,0.18)'
        : 'inset 0 1px 0 rgba(255,255,255,0.26), inset 0 -1px 0 rgba(0,0,0,0.45)',
      artworkOnly,
      skinLabel: skin.name,
      tierLabel: skin.tier || ''
    };
  }

  /**
   * Compresses uploaded arkLab / custom bank card images cleanly to 960x605 (1.586:1 ratio)
   * at crisp quality (JPEG 0.86) while staying lightweight for localStorage.
   */
  function compressCardImage(file) {
    return new Promise((resolve, reject) => {
      if (!file || !file.type || !file.type.startsWith('image/')) {
        reject(new Error('Please select a PNG, JPG, or WebP card image.'));
        return;
      }
      const reader = new FileReader();
      reader.onerror = () => reject(new Error('Unable to read selected image.'));
      reader.onload = () => {
        const img = new Image();
        img.onerror = () => reject(new Error('Unable to decode selected image.'));
        img.onload = () => {
          const targetW = 960;
          const targetH = Math.round(targetW / 1.586);
          const canvas = document.createElement('canvas');
          canvas.width = targetW;
          canvas.height = targetH;
          const ctx = canvas.getContext('2d');
          ctx.fillStyle = '#0C0E12';
          ctx.fillRect(0, 0, targetW, targetH);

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
          resolve(canvas.toDataURL('image/jpeg', 0.86));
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
      { id: 'acc_bank_hsbc', name: 'HSBC Bank Malaysia', type: 'Bank' },
      { id: 'acc_bank_uob', name: 'UOB Malaysia', type: 'Bank' },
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
      description: 'Export your custom-designed digital card as a high-resolution PNG share card.',
      handler: null
    }
  };

  global.FinWiseCardWallet = {
    SKIN_CATEGORIES,
    CARD_SKIN_CATALOG,
    CARD_SKINS: CARD_SKIN_CATALOG,
    PROCEDURAL_FINISHES,
    NETWORK_OPTIONS,
    loadCards,
    saveCards,
    getSkin,
    resolveCardVisual,
    markImageFailed,
    hasImageFailed,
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
