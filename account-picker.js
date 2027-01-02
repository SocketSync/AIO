/**
 * AIO-283: FinWise Malaysian Bank, Digital Bank, E-Wallet & Cash Account Manager
 * Persists custom accounts with brand badges/custom logos in localStorage.
 */
(function (global) {
  const STORAGE_KEY = 'finwise_custom_accounts_v1';
  const MIGRATION_KEY = 'finwise_accounts_v4_migrated';
  const PRESET_EMOJIS = ['💵', '🏦', '💳', '📱', '💰', '🪙', '🏛️', '💎', '🛍️', '🌐'];

  const COMMERCIAL_BANKS = [
    { name: 'Maybank', code: 'MBB', bg: '#FFC400', fg: '#111827', domain: 'maybank2u.com.my' },
    { name: 'CIMB Bank', code: 'CIMB', bg: '#DC2626', fg: '#FFFFFF', domain: 'cimb.com.my' },
    { name: 'Public Bank', code: 'PBB', bg: '#B91C1C', fg: '#FFFFFF', domain: 'pbebank.com' },
    { name: 'RHB Bank', code: 'RHB', bg: '#0284C7', fg: '#FFFFFF', domain: 'rhbgroup.com' },
    { name: 'Hong Leong Bank', code: 'HLB', bg: '#1D4ED8', fg: '#FFFFFF', domain: 'hlb.com.my' },
    { name: 'AmBank', code: 'AM', bg: '#E11D48', fg: '#FFFFFF', domain: 'ambank.com.my' },
    { name: 'Alliance Bank', code: 'ALB', bg: '#0F766E', fg: '#FFFFFF', domain: 'alliancebank.com.my' },
    { name: 'Affin Bank', code: 'AB', bg: '#1E40AF', fg: '#FFFFFF', domain: 'affingroup.com' },
    { name: 'BSN (Bank Simpanan Nasional)', code: 'BSN', bg: '#0284C7', fg: '#FFFFFF', domain: 'bsn.com.my' },
    { name: 'Agrobank', code: 'AGRO', bg: '#15803D', fg: '#FFFFFF', domain: 'agrobank.com.my' },
    { name: 'UOB Malaysia', code: 'UOB', bg: '#1E3A8A', fg: '#FFFFFF', domain: 'uob.com.my' },
    { name: 'OCBC Bank', code: 'OCBC', bg: '#DC2626', fg: '#FFFFFF', domain: 'ocbc.com.my' },
    { name: 'HSBC Bank Malaysia', code: 'HSBC', bg: '#DB0011', fg: '#FFFFFF', domain: 'hsbc.com.my' },
    { name: 'Standard Chartered Malaysia', code: 'SCB', bg: '#059669', fg: '#FFFFFF', domain: 'sc.com' },
    { name: 'Citibank Malaysia', code: 'CITI', bg: '#0369A1', fg: '#FFFFFF', domain: 'citibank.com.my' },
    { name: 'Bank of China (Malaysia)', code: 'BOC', bg: '#B91C1C', fg: '#FFFFFF', domain: 'bankofchina.com.my' },
    { name: 'ICBC Malaysia', code: 'ICBC', bg: '#991B1B', fg: '#FFFFFF', domain: 'icbcmy.com' }
  ];

  const ISLAMIC_BANKS = [
    { name: 'Bank Islam', code: 'BIMB', bg: '#991B1B', fg: '#FFFFFF', domain: 'bankislam.com' },
    { name: 'Bank Rakyat', code: 'BR', bg: '#0369A1', fg: '#FFFFFF', domain: 'bankrakyat.com.my' },
    { name: 'Bank Muamalat', code: 'BMMB', bg: '#EA580C', fg: '#FFFFFF', domain: 'muamalat.com.my' },
    { name: 'MBSB Bank', code: 'MBSB', bg: '#1D4ED8', fg: '#FFFFFF', domain: 'mbsbbank.com' },
    { name: 'Al Rajhi Bank Malaysia', code: 'ARBM', bg: '#0F766E', fg: '#FFFFFF', domain: 'alrajhibank.com.my' },
    { name: 'Kuwait Finance House (KFH)', code: 'KFH', bg: '#047857', fg: '#FFFFFF', domain: 'kfh.com.my' }
  ];

  const DIGITAL_BANKS = [
    { name: 'GXBank', code: 'GX', bg: '#4F46E5', fg: '#FFFFFF', domain: 'gxbank.my' },
    { name: 'Boost Bank', code: 'BSTB', bg: '#EA580C', fg: '#FFFFFF', domain: 'myboostbank.co' },
    { name: 'AEON Bank', code: 'AEON', bg: '#9333EA', fg: '#FFFFFF', domain: 'aeonbank.com.my' },
    { name: 'Ryt Bank', code: 'RYT', bg: '#0F172A', fg: '#FFFFFF', domain: 'rytbank.my' },
    { name: 'KAF Digital Bank', code: 'KAF', bg: '#0D9488', fg: '#FFFFFF', domain: 'kaf.com.my' }
  ];

  const EWALLETS = [
    { name: "Touch 'n Go eWallet", code: 'TNG', bg: '#0284C7', fg: '#FFFFFF', domain: 'touchngo.com.my' },
    { name: 'GrabPay', code: 'GRAB', bg: '#059669', fg: '#FFFFFF', domain: 'grab.com' },
    { name: 'ShopeePay', code: 'SPAY', bg: '#EA580C', fg: '#FFFFFF', domain: 'shopee.com.my' },
    { name: 'Boost', code: 'BOOST', bg: '#DC2626', fg: '#FFFFFF', domain: 'myboost.co' },
    { name: 'Setel', code: 'SETEL', bg: '#0EA5E9', fg: '#FFFFFF', domain: 'setel.com' },
    { name: 'BigPay', code: 'BIG', bg: '#2563EB', fg: '#FFFFFF', domain: 'bigpayme.com' },
    { name: 'MAE', code: 'MAE', bg: '#FFC400', fg: '#111827', domain: 'maybank2u.com.my' },
    { name: 'Wise', code: 'WISE', bg: '#16A34A', fg: '#FFFFFF', domain: 'wise.com' }
  ];

  const PRESET_BRAND_LOGOS = [
    ...COMMERCIAL_BANKS.map(b => ({ name: b.name, type: 'Bank', code: b.code, bg: b.bg, fg: b.fg })),
    ...ISLAMIC_BANKS.map(b => ({ name: b.name, type: 'Bank', code: b.code, bg: b.bg, fg: b.fg })),
    ...DIGITAL_BANKS.map(b => ({ name: b.name, type: 'Digital Bank', code: b.code, bg: b.bg, fg: b.fg })),
    ...EWALLETS.map(b => ({ name: b.name, type: 'E-Wallet', code: b.code, bg: b.bg, fg: b.fg }))
  ];

  const DEFAULT_ACCOUNTS = [
    { id: 'acc_cash', name: 'Cash', type: 'Cash', emoji: '💵', logoUrl: '', balance: 0 },
    ...COMMERCIAL_BANKS.map(b => ({
      id: 'acc_bank_' + b.code.toLowerCase(),
      name: b.name,
      type: 'Bank',
      emoji: '🏦',
      domain: b.domain,
      badge: { code: b.code, bg: b.bg, fg: b.fg },
      logoUrl: '',
      balance: 0
    })),
    ...ISLAMIC_BANKS.map(b => ({
      id: 'acc_islamic_' + b.code.toLowerCase(),
      name: b.name,
      type: 'Bank',
      subType: 'Islamic Bank',
      emoji: '🕌',
      domain: b.domain,
      badge: { code: b.code, bg: b.bg, fg: b.fg },
      logoUrl: '',
      balance: 0
    })),
    ...DIGITAL_BANKS.map(b => ({
      id: 'acc_digibank_' + b.code.toLowerCase(),
      name: b.name,
      type: 'Digital Bank',
      emoji: '📲',
      domain: b.domain,
      badge: { code: b.code, bg: b.bg, fg: b.fg },
      logoUrl: '',
      balance: 0
    })),
    ...EWALLETS.map(b => ({
      id: 'acc_ewallet_' + b.code.toLowerCase(),
      name: b.name,
      type: 'E-Wallet',
      emoji: '📱',
      domain: b.domain,
      badge: { code: b.code, bg: b.bg, fg: b.fg },
      logoUrl: '',
      balance: 0
    }))
  ];

  const CATEGORY_TABS = [
    { id: 'All', label: 'All' },
    { id: 'Cash', label: 'Cash' },
    { id: 'Banks', label: 'Banks' },
    { id: 'Digital Banks', label: 'Digital Banks' },
    { id: 'E-Wallets', label: 'E-Wallets' }
  ];

  function esc(str) {
    return String(str == null ? '' : str)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;');
  }

  function displayAccountType(value) {
    const label = String(value || '').trim();
    const normalized = label.toLowerCase().replace(/[^a-z0-9]/g, '');
    return ['tng', 'tngewallet', 'ewallet', 'touchngoewallet', 'tngtouchngoewallet'].includes(normalized)
      ? 'E-Wallet'
      : label;
  }

  function displayAccountName(value) {
    const label = String(value || '').trim();
    const normalized = label.toLowerCase().replace(/[^a-z0-9]/g, '');
    if (normalized === 'maebymaybank2u') return 'MAE';
    return ['tng', 'tngewallet', 'touchngoewallet', 'tngtouchngoewallet'].includes(normalized)
      ? "Touch 'n Go eWallet"
      : label;
  }

  function findPresetByName(name) {
    const displayName = displayAccountName(name);
    return DEFAULT_ACCOUNTS.find(account =>
      account.name.toLowerCase() === displayName.toLowerCase()
    );
  }

  function normalizeAccount(item, idx) {
    if (typeof item === 'string') {
      const clean = item.trim();
      if (!clean) return null;
      const preset = findPresetByName(clean);
      if (preset) return { ...preset, badge: preset.badge ? { ...preset.badge } : undefined };
      return { id: 'acc_legacy_' + idx, name: clean, type: 'Other', emoji: '💳', logoUrl: '', balance: 0 };
    }
    if (!item || typeof item !== 'object') return null;
    const rawName = String(item.name || '').trim();
    const name = displayAccountName(rawName);
    if (!name) return null;
    const preset = findPresetByName(name);
    return {
      id: item.id || (preset ? preset.id : 'acc_' + idx),
      name: preset ? preset.name : name,
      type: displayAccountType(item.type || (preset ? preset.type : 'Other')),
      subType: item.subType || (preset ? preset.subType : undefined),
      emoji: item.emoji || (preset ? preset.emoji : '💳'),
      domain: item.domain || (preset ? preset.domain : undefined),
      badge: item.badge || (preset && preset.badge ? { ...preset.badge } : undefined),
      logoUrl: item.logoUrl || '',
      balance: Number(item.balance) || 0
    };
  }

  function mergeWithDefaults(saved) {
    const seen = new Set(saved.map(a => String(a.name || '').trim().toLowerCase()));
    const merged = [...saved];
    DEFAULT_ACCOUNTS.forEach(def => {
      const key = def.name.toLowerCase();
      if (!seen.has(key)) {
        seen.add(key);
        merged.push({ ...def, badge: def.badge ? { ...def.badge } : undefined });
      }
    });
    return merged;
  }

  function loadAccounts() {
    try {
      const raw = localStorage.getItem(STORAGE_KEY);
      const migrated = localStorage.getItem(MIGRATION_KEY) === '1';
      if (raw) {
        const parsed = JSON.parse(raw);
        if (Array.isArray(parsed) && parsed.length > 0) {
          const normalized = parsed.map(normalizeAccount).filter(Boolean);
          if (normalized.length > 0) {
            if (!migrated || normalized.length !== parsed.length) {
              const merged = mergeWithDefaults(normalized);
              saveAccounts(merged);
              try { localStorage.setItem(MIGRATION_KEY, '1'); } catch (_) {}
              return merged;
            }
            return normalized;
          }
        }
      }
    } catch (_) {}
    const seeded = JSON.parse(JSON.stringify(DEFAULT_ACCOUNTS));
    saveAccounts(seeded);
    try { localStorage.setItem(MIGRATION_KEY, '1'); } catch (_) {}
    return seeded;
  }

  function saveAccounts(list) {
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(list));
    } catch (_) {}
  }

  function getAccounts() {
    return loadAccounts();
  }

  function getAccountNames() {
    return loadAccounts().map(a => a.name);
  }

  function findAccountByName(name) {
    if (!name) return null;
    const list = loadAccounts();
    const displayName = displayAccountName(name);
    return list.find(a => a.name === name) ||
      list.find(a => a.name.toLowerCase() === displayName.toLowerCase()) ||
      findPresetByName(displayName) ||
      null;
  }

  function getDefaultCashAccount(accountsList) {
    const list = Array.isArray(accountsList) && accountsList.length > 0 ? accountsList : loadAccounts();
    const existingCash = list.find(
      a => a && (a.id === 'acc_cash' || a.type === 'Cash' || String(a.name || '').trim().toLowerCase() === 'cash')
    );
    if (existingCash) return existingCash;
    return { id: 'acc_cash', name: 'Cash', type: 'Cash', emoji: '💵', logoUrl: '', balance: 0 };
  }

  function isCashAccountObj(acc) {
    if (!acc || typeof acc !== 'object') return false;
    return acc.id === 'acc_cash' ||
      String(acc.type || '').trim().toLowerCase() === 'cash' ||
      String(acc.name || '').trim().toLowerCase() === 'cash';
  }

  function resolveOrFallbackToCash(accountName, accountType, accountsList) {
    return resolveTransactionAccount(
      { account_name: accountName, account_type: accountType },
      accountsList
    );
  }

  function getClearbitUrl(domain) {
    if (!domain) return '';
    return `https://logo.clearbit.com/${encodeURIComponent(domain)}`;
  }

  function getFaviconUrl(domain) {
    if (!domain) return '';
    return `https://www.google.com/s2/favicons?domain=${encodeURIComponent(domain)}&sz=128`;
  }

  const CUSTOM_SVG_LOGOS = {
    'tng ewallet': `<svg viewBox="0 0 40 40" class="w-full h-full" xmlns="http://www.w3.org/2000/svg"><rect width="40" height="40" rx="8" fill="#005EB8"/><path d="M5 9h30v4H5z" fill="#FACC15"/><text x="20" y="27" text-anchor="middle" font-family="system-ui,-apple-system,sans-serif" font-size="11.5" font-weight="900" fill="#FFFFFF" letter-spacing="-0.3">TNG</text></svg>`,
    'bigpay': `<svg viewBox="0 0 40 40" class="w-full h-full" xmlns="http://www.w3.org/2000/svg"><rect width="40" height="40" rx="8" fill="#0066FF"/><circle cx="31" cy="10" r="3.2" fill="#38BDF8"/><text x="19" y="25.5" text-anchor="middle" font-family="system-ui,-apple-system,sans-serif" font-size="13.5" font-weight="900" fill="#FFFFFF" letter-spacing="-0.5">BP</text></svg>`,
    'agrobank': `<svg viewBox="0 0 40 40" class="w-full h-full" xmlns="http://www.w3.org/2000/svg"><rect width="40" height="40" rx="8" fill="#006837"/><path d="M13 15c4-5 11-5 14-2-3 4-9 6-14 2z" fill="#FBBF24"/><text x="20" y="29" text-anchor="middle" font-family="system-ui,-apple-system,sans-serif" font-size="9" font-weight="900" fill="#FFFFFF">AGRO</text></svg>`,
    'citibank malaysia': `<svg viewBox="0 0 40 40" class="w-full h-full" xmlns="http://www.w3.org/2000/svg"><rect width="40" height="40" rx="8" fill="#003B70"/><path d="M13 15.5c3.8-4 10.2-4 14 0" fill="none" stroke="#EE1818" stroke-width="2.8" stroke-linecap="round"/><text x="20" y="27.5" text-anchor="middle" font-family="system-ui,-apple-system,sans-serif" font-size="12.5" font-weight="800" fill="#FFFFFF">citi</text></svg>`,
    'citibank': `<svg viewBox="0 0 40 40" class="w-full h-full" xmlns="http://www.w3.org/2000/svg"><rect width="40" height="40" rx="8" fill="#003B70"/><path d="M13 15.5c3.8-4 10.2-4 14 0" fill="none" stroke="#EE1818" stroke-width="2.8" stroke-linecap="round"/><text x="20" y="27.5" text-anchor="middle" font-family="system-ui,-apple-system,sans-serif" font-size="12.5" font-weight="800" fill="#FFFFFF">citi</text></svg>`,
    'kaf digital bank': `<svg viewBox="0 0 40 40" class="w-full h-full" xmlns="http://www.w3.org/2000/svg"><rect width="40" height="40" rx="8" fill="#0F766E"/><path d="M27 6h7v7z" fill="#2DD4BF"/><text x="20" y="25" text-anchor="middle" font-family="system-ui,-apple-system,sans-serif" font-size="11.5" font-weight="900" fill="#FFFFFF">KAF</text></svg>`,
    'bank rakyat': `<svg viewBox="0 0 40 40" class="w-full h-full" xmlns="http://www.w3.org/2000/svg"><rect width="40" height="40" rx="8" fill="#0369A1"/><rect x="6" y="30" width="28" height="3.5" rx="1.5" fill="#F97316"/><text x="20" y="24" text-anchor="middle" font-family="system-ui,-apple-system,sans-serif" font-size="13" font-weight="900" fill="#FFFFFF">BR</text></svg>`,
    'bank muamalat': `<svg viewBox="0 0 40 40" class="w-full h-full" xmlns="http://www.w3.org/2000/svg"><rect width="40" height="40" rx="8" fill="#EA580C"/><path d="M6 10h28v3H6z" fill="#1E3A8A"/><text x="20" y="26.5" text-anchor="middle" font-family="system-ui,-apple-system,sans-serif" font-size="9.5" font-weight="900" fill="#FFFFFF">BMMB</text></svg>`,
    'mbsb bank': `<svg viewBox="0 0 40 40" class="w-full h-full" xmlns="http://www.w3.org/2000/svg"><rect width="40" height="40" rx="8" fill="#1D4ED8"/><circle cx="31" cy="10" r="3" fill="#38BDF8"/><text x="20" y="25.5" text-anchor="middle" font-family="system-ui,-apple-system,sans-serif" font-size="10" font-weight="900" fill="#FFFFFF">MBSB</text></svg>`,
    'al rajhi bank malaysia': `<svg viewBox="0 0 40 40" class="w-full h-full" xmlns="http://www.w3.org/2000/svg"><rect width="40" height="40" rx="8" fill="#1E3A8A"/><path d="M8 29l12-4 12 4" fill="none" stroke="#38BDF8" stroke-width="2.5" stroke-linecap="round"/><text x="20" y="22.5" text-anchor="middle" font-family="system-ui,-apple-system,sans-serif" font-size="9.5" font-weight="900" fill="#FFFFFF">ARBM</text></svg>`,
    'al rajhi bank': `<svg viewBox="0 0 40 40" class="w-full h-full" xmlns="http://www.w3.org/2000/svg"><rect width="40" height="40" rx="8" fill="#1E3A8A"/><path d="M8 29l12-4 12 4" fill="none" stroke="#38BDF8" stroke-width="2.5" stroke-linecap="round"/><text x="20" y="22.5" text-anchor="middle" font-family="system-ui,-apple-system,sans-serif" font-size="9.5" font-weight="900" fill="#FFFFFF">ARBM</text></svg>`,
    'kuwait finance house (kfh)': `<svg viewBox="0 0 40 40" class="w-full h-full" xmlns="http://www.w3.org/2000/svg"><rect width="40" height="40" rx="8" fill="#047857"/><path d="M8 10h24v3H8z" fill="#A7F3D0"/><text x="20" y="26.5" text-anchor="middle" font-family="system-ui,-apple-system,sans-serif" font-size="11.5" font-weight="900" fill="#FFFFFF">KFH</text></svg>`,
    'aeon bank': `<svg viewBox="0 0 40 40" class="w-full h-full" xmlns="http://www.w3.org/2000/svg"><rect width="40" height="40" rx="8" fill="#9333EA"/><circle cx="31" cy="10" r="3.2" fill="#EC4899"/><text x="20" y="25.5" text-anchor="middle" font-family="system-ui,-apple-system,sans-serif" font-size="10" font-weight="900" fill="#FFFFFF">AEON</text></svg>`,
    'gxbank': `<svg viewBox="0 0 40 40" class="w-full h-full" xmlns="http://www.w3.org/2000/svg"><rect width="40" height="40" rx="8" fill="#4F46E5"/><path d="M27 6l7 7h-7z" fill="#C084FC"/><text x="19.5" y="25.5" text-anchor="middle" font-family="system-ui,-apple-system,sans-serif" font-size="13.5" font-weight="900" fill="#FFFFFF">GX</text></svg>`,
    'boost bank': `<svg viewBox="0 0 40 40" class="w-full h-full" xmlns="http://www.w3.org/2000/svg"><rect width="40" height="40" rx="8" fill="#EA580C"/><path d="M18 8l-4 10h6l-2 10 8-12h-6z" fill="#FDE047" opacity="0.35"/><text x="20" y="25.5" text-anchor="middle" font-family="system-ui,-apple-system,sans-serif" font-size="11" font-weight="900" fill="#FFFFFF">BST</text></svg>`,
    'ryt bank': `<svg viewBox="0 0 40 40" class="w-full h-full" xmlns="http://www.w3.org/2000/svg"><rect width="40" height="40" rx="8" fill="#0F172A"/><rect x="6" y="30" width="28" height="3.5" rx="1.5" fill="#38BDF8"/><text x="20" y="24" text-anchor="middle" font-family="system-ui,-apple-system,sans-serif" font-size="11.5" font-weight="900" fill="#FFFFFF">RYT</text></svg>`
  };

  function handleLogoImgError(img) {
    if (!img) return;
    const stage = img.getAttribute('data-stage') || 'clearbit';
    const faviconUrl = img.getAttribute('data-favicon') || '';
    if (stage === 'clearbit' && faviconUrl) {
      img.setAttribute('data-stage', 'favicon');
      img.src = faviconUrl;
      return;
    }
    img.style.display = 'none';
    if (img.nextElementSibling) {
      img.nextElementSibling.style.display = 'inline-flex';
    }
  }

  function handleLogoImgLoad(img) {
    if (!img) return;
    // Detect Google's generic 16x16 grey globe placeholder and swap to brand badge
    if (img.getAttribute('data-stage') === 'favicon' && img.naturalWidth <= 16 && img.naturalHeight <= 16) {
      img.style.display = 'none';
      if (img.nextElementSibling) {
        img.nextElementSibling.style.display = 'inline-flex';
      }
    }
  }

  const LOCAL_LOGO_MAP = {
    'maybank': 'assets/banks/maybank.png',
    'cimb bank': 'assets/banks/cimb.png',
    'public bank': 'assets/banks/public-bank.png',
    'rhb bank': 'assets/banks/rhb.png',
    'hong leong bank': 'assets/banks/hong-leong.png',
    'ambank': 'assets/banks/ambank.png',
    'alliance bank': 'assets/banks/alliance.png',
    'affin bank': 'assets/banks/affin.png',
    'bsn (bank simpanan nasional)': 'assets/banks/bsn.png',
    'bsn': 'assets/banks/bsn.png',
    'agrobank': 'assets/banks/agrobank.png',
    'uob malaysia': 'assets/banks/uob.png',
    'ocbc bank': 'assets/banks/ocbc.png',
    'ocbc bank malaysia': 'assets/banks/ocbc.png',
    'hsbc bank malaysia': 'assets/banks/hsbc.png',
    'hsbc malaysia': 'assets/banks/hsbc.png',
    'standard chartered malaysia': 'assets/banks/sc.png',
    'standard chartered': 'assets/banks/sc.png',
    'citibank malaysia': 'assets/banks/citibank.png',
    'citibank': 'assets/banks/citibank.png',
    'bank of china (malaysia)': 'assets/banks/boc.png',
    'bank of china malaysia': 'assets/banks/boc.png',
    'icbc malaysia': 'assets/banks/icbc.png',
    'bank islam': 'assets/banks/bank-islam.png',
    'bank islam malaysia': 'assets/banks/bank-islam.png',
    'bank rakyat': 'assets/banks/bank-rakyat.png',
    'bank muamalat': 'assets/banks/muamalat.png',
    'mbsb bank': 'assets/banks/mbsb.png',
    'al rajhi bank malaysia': 'assets/banks/alrajhi.png',
    'al rajhi bank': 'assets/banks/alrajhi.png',
    'kuwait finance house (kfh)': 'assets/banks/kfh.png',
    'kuwait finance house malaysia': 'assets/banks/kfh.png',
    'gxbank': 'assets/banks/gxbank.png',
    'boost bank': 'assets/banks/boost-bank.png',
    'aeon bank': 'assets/banks/aeon-bank.png',
    'ryt bank': 'assets/banks/ryt.png',
    'kaf digital bank': 'assets/banks/kaf.png',
    'tng ewallet': 'assets/banks/tng.png',
    "touch 'n go ewallet": 'assets/banks/tng.png',
    'mae': 'assets/banks/mae.png',
    'mae (maybank)': 'assets/banks/mae.png',
    'mae by maybank2u': 'assets/banks/mae.png',
    'grabpay': 'assets/banks/grabpay.png',
    'shopeepay': 'assets/banks/shopeepay.png',
    'boost': 'assets/banks/boost.png',
    'bigpay': 'assets/banks/bigpay.png',
    'setel': 'assets/banks/setel.png',
    'wise': 'assets/banks/wise.png'
  };

  function renderLogoHtml(acc, size = 'md') {
    const boxDim = size === 'sm' ? 'w-6 h-6' : 'w-8 h-8';
    const badgeDim = size === 'sm' ? 'w-full h-full text-[8px]' : 'w-full h-full text-[9px]';
    const emojiSize = size === 'sm' ? 'text-base' : 'text-xl';
    const emoji = (acc && acc.emoji) ? acc.emoji : '💳';
    const key = acc && acc.name ? String(acc.name).trim().toLowerCase() : '';

    const preset = acc && acc.name
      ? DEFAULT_ACCOUNTS.find(d => d.name.toLowerCase() === key)
      : null;
    const domain = acc && !acc.customEmojiOnly ? (acc.domain || (preset && preset.domain)) : '';
    const localLogo = acc && !acc.customEmojiOnly && key ? LOCAL_LOGO_MAP[key] : '';
    const primaryUrl = acc && !acc.customEmojiOnly
      ? (localLogo || acc.logoUrl || (domain ? getClearbitUrl(domain) : ''))
      : '';
    const faviconUrl = domain ? getFaviconUrl(domain) : '';

    const badge = (acc && acc.badge) || (preset && preset.badge);
    const fallbackHtml = (badge && badge.code)
      ? `<span class="hidden items-center justify-center ${badgeDim} rounded font-extrabold tracking-tight shrink-0" style="background:${esc(badge.bg)};color:${esc(badge.fg)};">${esc(badge.code)}</span>`
      : `<span class="hidden items-center justify-center ${emojiSize} leading-none shrink-0">${esc(emoji)}</span>`;

    if (primaryUrl) {
      return `
        <span class="inline-flex items-center justify-center ${boxDim} bg-white border border-slate-200 rounded-md p-0.5 shrink-0 overflow-hidden">
          <img src="${esc(primaryUrl)}" alt="${esc(acc.name || 'Account')}" data-stage="${localLogo ? 'local' : 'clearbit'}" data-favicon="${esc(faviconUrl)}"
            class="w-full h-full object-contain"
            onload="window.FinWiseAccountPicker && window.FinWiseAccountPicker._onLogoLoad(this)"
            onerror="window.FinWiseAccountPicker && window.FinWiseAccountPicker._onLogoError(this)" />
          ${fallbackHtml}
        </span>
      `;
    }

    return `<span class="inline-flex items-center justify-center ${boxDim} bg-white border border-slate-200 rounded-md ${emojiSize} leading-none shrink-0">${esc(emoji)}</span>`;
  }

  let modalEl = null;
  let activeConfig = null;
  let isManageMode = false;
  let editingIndex = null;
  let showAddForm = false;
  let draftLogoUrl = '';
  let draftBadge = null;
  let searchQuery = '';
  let activeCategoryTab = 'All';

  function ensureModal() {
    if (modalEl && document.body.contains(modalEl)) return modalEl;
    modalEl = document.createElement('div');
    modalEl.id = 'finwiseAccountPickerModal';
    modalEl.className = 'hidden fixed inset-0 z-[9999] items-end sm:items-center justify-center bg-slate-950/65 backdrop-blur-sm p-3';
    modalEl.style.zIndex = '9999';
    modalEl.addEventListener('click', function (e) {
      if (e.target === modalEl) {
        e.stopPropagation();
        close();
      }
    });
    modalEl.innerHTML = `
      <div class="w-full max-w-md h-[75vh] max-h-[560px] sm:h-[540px] rounded-2xl bg-white dark:bg-[#0F172A] border border-slate-200 dark:border-slate-700/80 shadow-2xl overflow-hidden flex flex-col">
        <div class="fw-modal-header flex items-center justify-between px-4 py-3 border-b border-slate-200 dark:border-slate-800 bg-white dark:bg-[#0F172A] shrink-0">
          <div class="flex items-center gap-2">
            <span id="fwAccModalTitle" class="text-sm font-bold text-slate-900 dark:text-slate-100">Select Account</span>
          </div>
          <div class="flex items-center gap-1.5">
            <button type="button" id="fwAccEditToggleBtn" title="Manage Accounts"
              class="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-lg text-xs font-semibold text-primary hover:bg-indigo-50 dark:text-blue-400 dark:hover:bg-slate-800 transition-colors">
              <span class="material-symbols-outlined text-[16px]" id="fwAccEditIcon">edit</span>
              <span id="fwAccEditLabel">Manage</span>
            </button>
            <button type="button" id="fwAccCloseBtn" aria-label="Close account selector"
              class="p-1.5 rounded-lg text-slate-500 hover:text-slate-800 hover:bg-slate-100 dark:text-slate-300 dark:hover:text-white dark:hover:bg-slate-800 transition-colors">
              <span class="material-symbols-outlined text-[18px]" aria-hidden="true">close</span>
            </button>
          </div>
        </div>
        <div id="fwAccModalBody" class="flex-1 min-h-0 flex flex-col overflow-hidden bg-white dark:bg-[#0F172A]"></div>
      </div>
    `;
    document.body.appendChild(modalEl);
    document.getElementById('fwAccCloseBtn').addEventListener('click', function (e) {
      e.stopPropagation();
      close();
    });
    document.addEventListener('keydown', function (e) {
      if (e.key === 'Escape' && modalEl && !modalEl.classList.contains('hidden')) {
        close();
      }
    });
    document.getElementById('fwAccEditToggleBtn').addEventListener('click', function (e) {
      e.stopPropagation();
      isManageMode = !isManageMode;
      editingIndex = null;
      showAddForm = false;
      draftLogoUrl = '';
      draftBadge = null;
      renderModal();
    });
    return modalEl;
  }

  function renderDisplay(config, accountName, accountType) {
    const typeInput = document.getElementById(config.typeInputId);
    const nameInput = document.getElementById(config.nameInputId);
    const display = document.getElementById(config.displayId);
    const rawName = accountName !== undefined ? accountName : (nameInput ? nameInput.value : '');
    const rawType = accountType !== undefined ? accountType : (typeInput ? typeInput.value : '');
    const resolvedName = displayAccountName(rawName);
    const resolvedType = displayAccountType(rawType);
    const found = findAccountByName(resolvedName);

    if (typeInput) typeInput.value = found ? found.type : (resolvedType || '');
    if (nameInput) nameInput.value = found ? found.name : (resolvedName || '');

    if (!display) return;
    if (found) {
      display.className = 'flex items-center gap-2.5 min-w-0 truncate text-slate-900 font-medium';
      display.innerHTML = `${renderLogoHtml(found, 'sm')}<span class="truncate">${esc(found.name)}</span><span class="text-[10px] font-semibold px-1.5 py-0.5 rounded bg-slate-100 text-slate-500 shrink-0">${esc(found.type)}</span>`;
    } else if (resolvedName || resolvedType) {
      const label = resolvedName || resolvedType;
      display.className = 'flex items-center gap-2.5 min-w-0 truncate text-slate-900 font-medium';
      display.innerHTML = `<span class="text-base leading-none">💳</span><span class="truncate">${esc(label)}</span>${resolvedType ? `<span class="text-[10px] font-semibold px-1.5 py-0.5 rounded bg-slate-100 text-slate-500 shrink-0">${esc(resolvedType)}</span>` : ''}`;
    } else {
      display.className = 'flex items-center gap-2 min-w-0 truncate text-slate-500 font-normal';
      display.innerHTML = `<span>Select Account</span>`;
    }
  }

  function selectAndClose(acc) {
    if (!activeConfig || !acc) return;
    renderDisplay(activeConfig, acc.name, acc.type);
    if (typeof activeConfig.onChange === 'function') {
      activeConfig.onChange(acc);
    }
    close();
  }

  function renderAccountForm(prefix, existing) {
    const emojiVal = existing ? (existing.emoji || '💳') : '💳';
    const nameVal = existing ? existing.name : '';
    const typeVal = existing ? (existing.type || 'Bank') : 'Bank';
    const balVal = existing && existing.balance ? existing.balance : '';

    const previewAcc = {
      name: nameVal || 'Account',
      emoji: emojiVal,
      domain: existing ? existing.domain : undefined,
      badge: draftBadge || (existing ? existing.badge : null),
      customEmojiOnly: existing ? existing.customEmojiOnly : false
    };

    return `
      <div class="rounded-xl border border-indigo-200 bg-indigo-50/40 p-3 space-y-2.5">
        <div class="flex items-center justify-between gap-2">
          <span class="text-xs font-bold text-primary">${existing ? 'Edit Account' : 'Add Custom Account'}</span>
          <span id="${prefix}AccLogoPreview" class="inline-flex items-center gap-1.5 px-2 py-1 rounded-lg bg-white border border-slate-200">${renderLogoHtml(previewAcc, 'sm')}</span>
        </div>
        ${!existing ? `
        <div>
          <select id="${prefix}AccPresetSelect" aria-label="Choose an account preset"
            class="w-full rounded-lg border border-slate-300 bg-white px-2.5 py-2 text-xs font-medium text-slate-700 outline-none focus:border-primary">
            <option value="">Choose Malaysian Bank / E-Wallet Preset...</option>
            ${DEFAULT_ACCOUNTS.map((d, di) => `<option value="${di}">${esc(d.emoji)} ${esc(d.name)} (${esc(d.type)})</option>`).join('')}
            <option value="__custom__">+ Other / Custom...</option>
          </select>
        </div>` : ''}
        <div class="grid grid-cols-3 gap-2">
          <input id="${prefix}AccName" type="text" aria-label="Account name" maxlength="40" value="${esc(nameVal)}" placeholder="Name (e.g. Maybank, Wise)"
            class="col-span-2 rounded-lg border border-slate-300 bg-white px-2.5 py-2 text-xs font-medium outline-none focus:border-primary" />
          <select id="${prefix}AccType" aria-label="Account type"
            class="rounded-lg border border-slate-300 bg-white px-2 py-2 text-xs font-medium outline-none focus:border-primary">
            <option value="Cash" ${typeVal === 'Cash' ? 'selected' : ''}>Cash</option>
            <option value="Bank" ${typeVal === 'Bank' ? 'selected' : ''}>Bank</option>
            <option value="Digital Bank" ${typeVal === 'Digital Bank' ? 'selected' : ''}>Digital Bank</option>
            <option value="E-Wallet" ${typeVal === 'E-Wallet' ? 'selected' : ''}>E-Wallet</option>
            <option value="Card" ${typeVal === 'Card' ? 'selected' : ''}>Card</option>
            <option value="Other" ${typeVal === 'Other' ? 'selected' : ''}>Other</option>
          </select>
        </div>
        <div class="grid grid-cols-3 gap-2 items-center">
          <input id="${prefix}AccEmoji" type="text" aria-label="Account emoji" maxlength="4" value="${esc(emojiVal)}" placeholder="Emoji"
            class="text-center rounded-lg border border-slate-300 bg-white py-1.5 text-base outline-none focus:border-primary" />
          <input id="${prefix}AccBalance" type="number" aria-label="Initial account balance in ringgit" step="0.01" value="${esc(balVal)}" placeholder="Initial Bal (RM)"
            class="col-span-2 rounded-lg border border-slate-300 bg-white px-2.5 py-2 text-xs font-medium outline-none focus:border-primary" />
        </div>
        <div class="space-y-1">
          <div class="text-[10px] font-semibold text-slate-500">Pick an Icon:</div>
          <div class="flex flex-wrap gap-1.5">
            ${PRESET_EMOJIS.map(em => `<button type="button" aria-label="Choose account icon ${em}" data-pick-emoji="${em}" class="w-8 h-8 rounded-lg border border-slate-200 bg-white hover:border-primary hover:bg-indigo-50/50 text-base flex items-center justify-center transition-colors">${em}</button>`).join('')}
          </div>
        </div>
        <div class="flex justify-end gap-2 pt-1">
          <button type="button" id="${prefix}CancelBtn" class="px-3 py-1.5 rounded-lg text-xs font-semibold text-slate-600 hover:bg-slate-200/70">Cancel</button>
          <button type="button" id="${prefix}SaveBtn" class="px-3 py-1.5 rounded-lg text-xs font-bold bg-primary text-white hover:bg-primary-container">${existing ? 'Save' : 'Add Account'}</button>
        </div>
      </div>
    `;
  }

  function wireFormEvents(prefix, onSave, onCancel, existing) {
    const body = document.getElementById('fwAccModalBody');
    let selectedPresetDomain = existing ? (existing.domain || '') : '';
    let customEmojiOnly = existing ? Boolean(existing.customEmojiOnly) : false;

    const refreshPreview = () => {
      const previewEl = document.getElementById(`${prefix}AccLogoPreview`);
      if (!previewEl) return;
      const emoji = (document.getElementById(`${prefix}AccEmoji`)?.value || '💳').trim() || '💳';
      const name = (document.getElementById(`${prefix}AccName`)?.value || 'Account').trim();
      previewEl.innerHTML = renderLogoHtml({
        name,
        emoji,
        domain: customEmojiOnly ? '' : selectedPresetDomain,
        badge: customEmojiOnly ? null : draftBadge,
        customEmojiOnly
      }, 'sm');
    };
    body.querySelectorAll('[data-pick-emoji]').forEach(btn => {
      btn.addEventListener('click', () => {
        document.getElementById(`${prefix}AccEmoji`).value = btn.getAttribute('data-pick-emoji');
        draftBadge = null;
        selectedPresetDomain = '';
        customEmojiOnly = true;
        refreshPreview();
      });
    });
    const presetSelect = document.getElementById(`${prefix}AccPresetSelect`);
    if (presetSelect) {
      presetSelect.addEventListener('change', (e) => {
        const val = e.target.value;
        const nameEl = document.getElementById(`${prefix}AccName`);
        const typeEl = document.getElementById(`${prefix}AccType`);
        const emojiEl = document.getElementById(`${prefix}AccEmoji`);
        if (val === '__custom__') {
          if (nameEl) { nameEl.value = ''; nameEl.focus(); }
          draftBadge = null;
          selectedPresetDomain = '';
          customEmojiOnly = true;
          refreshPreview();
        } else if (val !== '') {
          const preset = DEFAULT_ACCOUNTS[parseInt(val, 10)];
          if (preset) {
            if (nameEl) nameEl.value = preset.name;
            if (typeEl) typeEl.value = preset.type;
            if (emojiEl) emojiEl.value = preset.emoji || '💳';
            draftBadge = preset.badge ? { ...preset.badge } : null;
            selectedPresetDomain = preset.domain || '';
            customEmojiOnly = false;
            refreshPreview();
          }
        }
      });
    }
    const emojiInput = document.getElementById(`${prefix}AccEmoji`);
    if (emojiInput) {
      emojiInput.addEventListener('input', () => {
        draftBadge = null;
        customEmojiOnly = true;
        refreshPreview();
      });
    }
    document.getElementById(`${prefix}CancelBtn`).addEventListener('click', onCancel);
    document.getElementById(`${prefix}SaveBtn`).addEventListener('click', () => {
      const name = (document.getElementById(`${prefix}AccName`).value || '').replace(/[<>]/g, '').trim();
      if (!name) return;
      const type = document.getElementById(`${prefix}AccType`).value || 'Other';
      const emoji = (document.getElementById(`${prefix}AccEmoji`).value || '💳').trim() || '💳';
      const balance = parseFloat(document.getElementById(`${prefix}AccBalance`).value) || 0;
      onSave({
        name,
        type,
        emoji,
        balance,
        domain: customEmojiOnly ? '' : selectedPresetDomain,
        logoUrl: '',
        badge: customEmojiOnly ? null : draftBadge,
        customEmojiOnly
      });
    });
  }

  function matchesTab(acc, tabId) {
    if (tabId === 'All') return true;
    if (tabId === 'Cash') return acc.type === 'Cash';
    if (tabId === 'Banks') return acc.type === 'Bank';
    if (tabId === 'Digital Banks') return acc.type === 'Digital Bank';
    if (tabId === 'E-Wallets') return acc.type === 'E-Wallet';
    return true;
  }

  function renderModal() {
    if (!activeConfig) return;
    const list = loadAccounts();
    const nameInput = document.getElementById(activeConfig.nameInputId);
    const currentSelected = nameInput ? nameInput.value : '';

    document.getElementById('fwAccModalTitle').textContent = isManageMode ? 'Manage Accounts' : 'Select Account';
    document.getElementById('fwAccEditIcon').textContent = isManageMode ? 'check' : 'edit';
    document.getElementById('fwAccEditLabel').textContent = isManageMode ? 'Done' : 'Manage';
    const toggleBtn = document.getElementById('fwAccEditToggleBtn');
    if (toggleBtn) {
      toggleBtn.className = isManageMode
        ? 'inline-flex items-center gap-1 px-3 py-1.5 rounded-lg text-xs font-bold bg-[#0B2559] text-white hover:bg-[#133375] dark:bg-blue-600 dark:text-white dark:hover:bg-blue-500 shadow-xs transition-colors'
        : 'inline-flex items-center gap-1 px-2.5 py-1.5 rounded-lg text-xs font-semibold text-primary hover:bg-indigo-50 dark:text-blue-400 dark:hover:bg-slate-800 transition-colors';
    }

    const body = document.getElementById('fwAccModalBody');

    if (!isManageMode) {
      const q = searchQuery.toLowerCase().trim();
      const filtered = list
        .map((acc, idx) => ({ acc, idx }))
        .filter(({ acc }) => {
          if (!matchesTab(acc, activeCategoryTab)) return false;
          if (!q) return true;
          const nameMatch = (acc.name || '').toLowerCase().includes(q);
          const typeMatch = (acc.type || '').toLowerCase().includes(q);
          const subTypeMatch = (acc.subType || '').toLowerCase().includes(q);
          const codeMatch = (acc.badge && acc.badge.code ? acc.badge.code : '').toLowerCase().includes(q);
          return nameMatch || typeMatch || subTypeMatch || codeMatch;
        });

      const renderTile = ({ acc, idx }) => {
        const isSel = acc.name === currentSelected;
        const subLabel = acc.balance
          ? `RM ${Number(acc.balance).toFixed(2)}`
          : (acc.subType || acc.type);
        return `
          <button type="button" data-acc-idx="${idx}"
            class="fw-acc-tile rounded-xl border p-2.5 flex items-center gap-2.5 text-left transition-all ${
              isSel
                ? 'border-primary bg-indigo-50/80 ring-1 ring-primary shadow-xs'
                : 'border-slate-200 bg-white hover:border-primary/60 hover:bg-slate-50'
            }">
            ${renderLogoHtml(acc, 'md')}
            <div class="min-w-0 flex-1">
              <div class="text-xs font-bold text-slate-900 truncate">${esc(acc.name)}</div>
              <div class="text-[10px] font-medium text-slate-500 truncate">${esc(subLabel)}</div>
            </div>
            ${isSel ? '<span class="material-symbols-outlined text-primary text-[18px] shrink-0">check_circle</span>' : ''}
          </button>
        `;
      };

      let sectionsHtml = '';
      if (activeCategoryTab === 'All') {
        const cashItems = filtered.filter(({ acc }) => acc.type === 'Cash');
        const bankItems = filtered.filter(({ acc }) => acc.type === 'Bank');
        const digitalBankItems = filtered.filter(({ acc }) => acc.type === 'Digital Bank');
        const ewalletItems = filtered.filter(({ acc }) => acc.type === 'E-Wallet');
        const otherItems = filtered.filter(({ acc }) => !['Cash', 'Bank', 'Digital Bank', 'E-Wallet'].includes(acc.type));

        sectionsHtml = [
          cashItems.length > 0
            ? `<div>
                <div class="text-[11px] font-bold uppercase tracking-wider text-slate-400 mb-1.5">Cash</div>
                <div class="grid grid-cols-1 sm:grid-cols-2 gap-2 content-start">${cashItems.map(renderTile).join('')}</div>
              </div>`
            : '',
          bankItems.length > 0
            ? `<div>
                <div class="text-[11px] font-bold uppercase tracking-wider text-slate-400 mb-1.5">Commercial &amp; Islamic Banks</div>
                <div class="grid grid-cols-1 sm:grid-cols-2 gap-2 content-start">${bankItems.map(renderTile).join('')}</div>
              </div>`
            : '',
          digitalBankItems.length > 0
            ? `<div>
                <div class="text-[11px] font-bold uppercase tracking-wider text-slate-400 mb-1.5">Digital Banks (BNM-Licensed)</div>
                <div class="grid grid-cols-1 sm:grid-cols-2 gap-2 content-start">${digitalBankItems.map(renderTile).join('')}</div>
              </div>`
            : '',
          ewalletItems.length > 0
            ? `<div>
                <div class="text-[11px] font-bold uppercase tracking-wider text-slate-400 mb-1.5">E-Wallets &amp; Multi-Currency</div>
                <div class="grid grid-cols-1 sm:grid-cols-2 gap-2 content-start">${ewalletItems.map(renderTile).join('')}</div>
              </div>`
            : '',
          otherItems.length > 0
            ? `<div>
                <div class="text-[11px] font-bold uppercase tracking-wider text-slate-400 mb-1.5">Other Accounts &amp; Cards</div>
                <div class="grid grid-cols-1 sm:grid-cols-2 gap-2 content-start">${otherItems.map(renderTile).join('')}</div>
              </div>`
            : ''
        ].filter(Boolean).join('');
      } else {
        sectionsHtml = `<div class="grid grid-cols-1 sm:grid-cols-2 gap-2 content-start">${filtered.map(renderTile).join('')}</div>`;
      }

      const tabsHtml = CATEGORY_TABS.map(tab => {
        const isActive = activeCategoryTab === tab.id;
        return `
          <button type="button" data-acc-tab="${tab.id}"
            class="px-2.5 py-1.5 rounded-lg text-[11px] font-bold whitespace-nowrap transition-colors ${
              isActive
                ? 'bg-primary text-white shadow-2xs'
                : 'bg-slate-100 text-slate-600 hover:bg-slate-200/80'
            }">
            ${esc(tab.label)}
          </button>
        `;
      }).join('');

      body.innerHTML = `
        <div class="shrink-0 px-4 pt-3.5 pb-2.5 border-b border-slate-100 dark:border-slate-800 bg-white dark:bg-[#0F172A] space-y-2.5">
          <div class="relative flex items-center">
            <span class="material-symbols-outlined absolute left-3 text-slate-400 text-[18px]" aria-hidden="true">search</span>
            <input id="fwAccSearchInput" type="text" aria-label="Search accounts" value="${esc(searchQuery)}"
              placeholder="Search banks, digital banks, e-wallets, cash..."
              class="w-full rounded-xl border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900 pl-9 pr-8 py-2 text-xs font-medium text-slate-900 dark:text-slate-100 outline-none focus:border-primary" />
            ${searchQuery ? `<button type="button" id="fwAccSearchClear" aria-label="Clear account search" class="absolute right-2.5 text-slate-400 hover:text-slate-700 dark:hover:text-white"><span class="material-symbols-outlined text-[16px]" aria-hidden="true">close</span></button>` : ''}
          </div>
          <div class="flex items-center gap-1.5 overflow-x-auto pb-0.5">${tabsHtml}</div>
        </div>
        <div class="fw-modal-scroll flex-1 min-h-0 overflow-y-auto p-4 content-start bg-white dark:bg-[#0F172A]">
          ${filtered.length === 0
            ? '<div class="py-10 text-center text-xs text-slate-500 dark:text-slate-400">No matching accounts found</div>'
            : `<div class="space-y-3 content-start">${sectionsHtml}</div>`
          }
        </div>
        <div class="fw-modal-footer shrink-0 px-4 py-3 border-t border-slate-200 dark:border-slate-800 bg-white dark:bg-[#0F172A]">
          <button type="button" id="fwAccQuickAddBtn"
            class="w-full py-2.5 rounded-xl border border-dashed border-slate-300 dark:border-slate-600 bg-white dark:bg-slate-800/40 hover:border-primary hover:bg-indigo-50/50 dark:hover:bg-slate-800/80 text-xs font-bold text-primary dark:text-slate-100 flex items-center justify-center gap-1.5 transition-colors">
            <span class="material-symbols-outlined text-[16px]" aria-hidden="true">add_circle</span>
            <span>+ Add / Manage Accounts</span>
          </button>
        </div>
      `;

      const searchEl = document.getElementById('fwAccSearchInput');
      if (searchEl) {
        searchEl.addEventListener('input', (e) => {
          const pos = e.target.selectionStart;
          searchQuery = e.target.value;
          renderModal();
          const reFocused = document.getElementById('fwAccSearchInput');
          if (reFocused) {
            reFocused.focus();
            if (typeof pos === 'number') reFocused.setSelectionRange(pos, pos);
          }
        });
      }
      const clearBtn = document.getElementById('fwAccSearchClear');
      if (clearBtn) {
        clearBtn.addEventListener('click', () => {
          searchQuery = '';
          renderModal();
          document.getElementById('fwAccSearchInput')?.focus();
        });
      }

      body.querySelectorAll('[data-acc-tab]').forEach(btn => {
        btn.addEventListener('click', () => {
          activeCategoryTab = btn.getAttribute('data-acc-tab') || 'All';
          renderModal();
        });
      });

      body.querySelectorAll('.fw-acc-tile').forEach(btn => {
        btn.addEventListener('click', () => {
          const acc = list[parseInt(btn.getAttribute('data-acc-idx'), 10)];
          selectAndClose(acc);
        });
      });

      document.getElementById('fwAccQuickAddBtn').addEventListener('click', () => {
        isManageMode = true;
        showAddForm = true;
        editingIndex = null;
        draftBadge = null;
        draftLogoUrl = '';
        renderModal();
      });
    } else {
      const addSection = showAddForm
        ? renderAccountForm('fwNew', null)
        : `<button type="button" id="fwAccOpenAddBtn"
            class="w-full py-2.5 rounded-xl border border-dashed border-primary/50 dark:border-slate-600 bg-indigo-50/40 dark:bg-slate-800/40 hover:bg-indigo-50 dark:hover:bg-slate-800/80 text-primary dark:text-slate-100 text-xs font-bold flex items-center justify-center gap-1.5 transition-colors">
            <span class="material-symbols-outlined text-[16px]">add</span>
            <span>Add Custom Account</span>
          </button>`;

      const rows = list.map((acc, idx) => {
        if (editingIndex === idx) {
          return renderAccountForm('fwEdit', acc);
        }
        return `
          <div class="rounded-xl border border-slate-200 dark:border-slate-700/80 bg-white dark:bg-[#131C31] px-3 py-2.5 flex items-center justify-between gap-2">
            <div class="flex items-center gap-2.5 min-w-0 flex-1">
              ${renderLogoHtml(acc, 'sm')}
              <div class="min-w-0">
                <div class="text-xs font-semibold text-slate-900 dark:text-slate-100 truncate">${esc(acc.name)}</div>
                <div class="text-[10px] text-slate-500 dark:text-slate-400">${esc(acc.subType || acc.type)}${acc.balance ? ` · RM ${Number(acc.balance).toFixed(2)}` : ''}</div>
              </div>
            </div>
            <div class="flex items-center gap-0.5 shrink-0">
              <button type="button" data-acc-up="${idx}" ${idx === 0 ? 'disabled' : ''} aria-label="Move ${esc(acc.name)} up" title="Move up"
                class="p-1 rounded text-slate-400 hover:text-slate-700 dark:text-slate-300 dark:hover:text-white dark:hover:bg-slate-800 disabled:opacity-25 transition-colors">
                <span class="material-symbols-outlined text-[16px]" aria-hidden="true">arrow_upward</span>
              </button>
              <button type="button" data-acc-down="${idx}" ${idx === list.length - 1 ? 'disabled' : ''} aria-label="Move ${esc(acc.name)} down" title="Move down"
                class="p-1 rounded text-slate-400 hover:text-slate-700 dark:text-slate-300 dark:hover:text-white dark:hover:bg-slate-800 disabled:opacity-25 transition-colors">
                <span class="material-symbols-outlined text-[16px]" aria-hidden="true">arrow_downward</span>
              </button>
              <button type="button" data-acc-edit="${idx}" aria-label="Edit ${esc(acc.name)}" title="Edit account"
                class="p-1 rounded text-slate-500 hover:text-primary hover:bg-indigo-50 dark:text-slate-300 dark:hover:text-white dark:hover:bg-slate-800 transition-colors">
                <span class="material-symbols-outlined text-[16px]" aria-hidden="true">edit</span>
              </button>
              <button type="button" data-acc-del="${idx}" ${(list.length <= 1 || isCashAccountObj(acc)) ? 'disabled' : ''} aria-label="Delete ${esc(acc.name)}" title="${isCashAccountObj(acc) ? 'Default Cash fallback cannot be deleted' : 'Delete account'}"
                class="p-1 rounded text-slate-400 hover:text-rose-600 hover:bg-rose-50 dark:text-slate-300 dark:hover:text-rose-400 dark:hover:bg-rose-950/50 disabled:opacity-25 transition-colors">
                <span class="material-symbols-outlined text-[16px]" aria-hidden="true">delete</span>
              </button>
            </div>
          </div>
        `;
      }).join('');

      body.innerHTML = `<div class="fw-modal-scroll flex-1 min-h-0 overflow-y-auto p-4 space-y-3 bg-white dark:bg-[#0F172A]">${addSection}<div class="space-y-2">${rows}</div></div>`;

      if (showAddForm) {
        wireFormEvents('fwNew', (data) => {
          const accounts = loadAccounts();
          const newAcc = {
            id: 'acc_' + Date.now(),
            name: data.name,
            type: data.type,
            emoji: data.emoji,
            domain: data.domain,
            logoUrl: data.logoUrl,
            badge: data.badge,
            customEmojiOnly: data.customEmojiOnly,
            balance: data.balance
          };
          accounts.push(newAcc);
          saveAccounts(accounts);
          showAddForm = false;
          renderDisplay(activeConfig, newAcc.name, newAcc.type);
          renderModal();
        }, () => {
          showAddForm = false;
          renderModal();
        });
      } else {
        document.getElementById('fwAccOpenAddBtn').addEventListener('click', () => {
          showAddForm = true;
          editingIndex = null;
          draftBadge = null;
          draftLogoUrl = '';
          renderModal();
        });
      }

      if (editingIndex !== null) {
        const existing = list[editingIndex];
        draftBadge = existing.badge || null;
        draftLogoUrl = existing.logoUrl || '';
        wireFormEvents('fwEdit', (data) => {
          const accounts = loadAccounts();
          const oldName = accounts[editingIndex].name;
          accounts[editingIndex] = {
            ...accounts[editingIndex],
            name: data.name,
            type: data.type,
            emoji: data.emoji,
            domain: data.domain,
            logoUrl: data.logoUrl,
            badge: data.badge,
            customEmojiOnly: data.customEmojiOnly,
            balance: data.balance
          };
          saveAccounts(accounts);
          const updatedAcc = accounts[editingIndex];
          editingIndex = null;
          if (currentSelected === oldName) {
            renderDisplay(activeConfig, updatedAcc.name, updatedAcc.type);
          }
          renderModal();
        }, () => {
          editingIndex = null;
          renderModal();
        }, existing);
      }

      body.querySelectorAll('[data-acc-edit]').forEach(btn => {
        btn.addEventListener('click', () => {
          editingIndex = parseInt(btn.getAttribute('data-acc-edit'), 10);
          showAddForm = false;
          renderModal();
        });
      });

      body.querySelectorAll('[data-acc-del]').forEach(btn => {
        btn.addEventListener('click', () => {
          const idx = parseInt(btn.getAttribute('data-acc-del'), 10);
          const accounts = loadAccounts();
          if (accounts.length <= 1) return;
          const target = accounts[idx];
          if (!target || isCashAccountObj(target)) return;
          if (!confirm(`Delete account "${target.name}"? Affected transactions will be automatically reassigned to Cash.`)) return;
          const removed = accounts.splice(idx, 1)[0];
          saveAccounts(accounts);
          const cashFallback = reassignDeletedAccountTransactions(removed, accounts);
          if (currentSelected === removed.name) {
            renderDisplay(activeConfig, cashFallback.name, cashFallback.type);
          }
          renderModal();
        });
      });

      body.querySelectorAll('[data-acc-up]').forEach(btn => {
        btn.addEventListener('click', () => {
          const idx = parseInt(btn.getAttribute('data-acc-up'), 10);
          if (idx <= 0) return;
          const accounts = loadAccounts();
          const tmp = accounts[idx - 1];
          accounts[idx - 1] = accounts[idx];
          accounts[idx] = tmp;
          saveAccounts(accounts);
          renderModal();
        });
      });

      body.querySelectorAll('[data-acc-down]').forEach(btn => {
        btn.addEventListener('click', () => {
          const idx = parseInt(btn.getAttribute('data-acc-down'), 10);
          const accounts = loadAccounts();
          if (idx >= accounts.length - 1) return;
          const tmp = accounts[idx + 1];
          accounts[idx + 1] = accounts[idx];
          accounts[idx] = tmp;
          saveAccounts(accounts);
          renderModal();
        });
      });
    }
  }

  function open(config) {
    activeConfig = config || {};
    isManageMode = Boolean(activeConfig.initialManageMode);
    editingIndex = null;
    showAddForm = false;
    draftBadge = null;
    draftLogoUrl = '';
    searchQuery = '';
    activeCategoryTab = 'All';
    const modal = ensureModal();
    try {
      renderModal();
    } catch (_) {
      resetDefaultAccounts();
      renderModal();
    }
    modal.classList.remove('hidden');
    modal.classList.add('flex');
    modal.style.display = 'flex';
    modal.style.position = 'fixed';
    modal.style.inset = '0';
    modal.style.zIndex = '9999';
  }

  function close() {
    if (!modalEl || modalEl.classList.contains('hidden')) return;
    const finish = () => {
      if (!modalEl) return;
      modalEl.classList.add('hidden');
      modalEl.classList.remove('flex', 'fw-modal-closing');
      modalEl.style.display = 'none';
      if (activeConfig && typeof activeConfig.onClose === 'function') {
        activeConfig.onClose();
      }
    };
    if (global.matchMedia && global.matchMedia('(prefers-reduced-motion: reduce)').matches) {
      finish();
      return;
    }
    modalEl.classList.add('fw-modal-closing');
    setTimeout(finish, 150);
  }

  function resetDefaultAccounts() {
    const seeded = JSON.parse(JSON.stringify(DEFAULT_ACCOUNTS));
    saveAccounts(seeded);
    try { localStorage.setItem(MIGRATION_KEY, '1'); } catch (_) {}
    return seeded;
  }

  function isDefaultPresetAccount(name) {
    if (!name) return false;
    const lower = String(name).trim().toLowerCase();
    return DEFAULT_ACCOUNTS.some(a => a.name.toLowerCase() === lower);
  }

  function getAccountLogoStyle(name) {
    const found = findAccountByName(name);
    if (found && found.badge) return found.badge;
    const preset = DEFAULT_ACCOUNTS.find(d => d.name.toLowerCase() === String(name || '').toLowerCase());
    return preset && preset.badge ? preset.badge : null;
  }

  const TX_ACCOUNT_CACHE_KEY = 'finwise_tx_accounts_cache_v1';

  function loadTxAccountCache() {
    try {
      const raw = localStorage.getItem(TX_ACCOUNT_CACHE_KEY);
      if (raw) {
        const parsed = JSON.parse(raw);
        if (parsed && typeof parsed === 'object') {
          // Purge any legacy title+date 'sig:' keys so accounts are strictly isolated by unique tx.id
          let cleaned = false;
          const sanitized = {};
          for (const key of Object.keys(parsed)) {
            if (key.startsWith('id:')) {
              sanitized[key] = parsed[key];
            } else {
              cleaned = true;
            }
          }
          if (cleaned) {
            try { localStorage.setItem(TX_ACCOUNT_CACHE_KEY, JSON.stringify(sanitized)); } catch (_) {}
          }
          return sanitized;
        }
      }
    } catch (_) {}
    return {};
  }

  function cacheTxAccount(id, title, dateStr, accountName, accountType) {
    // Strictly require a unique transaction primary key (id); never key by title/date
    const cleanId = String(id || '').trim();
    if (!cleanId) return;
    const cleanName = String(accountName || '').trim();
    const cleanType = String(accountType || '').trim();
    if (!cleanName && !cleanType) return;
    const cache = loadTxAccountCache();
    cache['id:' + cleanId] = { account_name: cleanName, account_type: cleanType };
    try {
      localStorage.setItem(TX_ACCOUNT_CACHE_KEY, JSON.stringify(cache));
    } catch (_) {}
  }

  const FW_ACC_NOTES_REGEX = /\n?\[\[fw_acc:(\{[^\]]*\})\]\]\s*$/;
  const FW_ACC_GLOBAL_REGEX = /\n?\[\[fw_acc:.*?\]\]/g;

  function stripAccountTag(text) {
    if (!text) return '';
    return String(text).replace(FW_ACC_GLOBAL_REGEX, '').trim();
  }

  function stripAccountFromNotes(notes) {
    return stripAccountTag(notes);
  }

  function encodeAccountInNotes(notes, accountName, accountType, accountId) {
    const cleanNotes = stripAccountFromNotes(notes);
    const cleanName = String(accountName || '').trim();
    const cleanType = String(accountType || '').trim();
    const cleanId = String(accountId || '').trim();
    if (!cleanName && !cleanType && !cleanId) return cleanNotes || null;
    const matched = cleanName ? findAccountByName(cleanName) : null;
    const meta = {
      id: cleanId || (matched ? matched.id : cleanName.toLowerCase().replace(/[^a-z0-9]+/g, '-')),
      name: cleanName || (matched ? matched.name : ''),
      type: cleanType || (matched ? matched.type : '')
    };
    const tag = `[[fw_acc:${JSON.stringify(meta)}]]`;
    return cleanNotes ? `${cleanNotes}\n${tag}` : tag;
  }

  function decodeAccountFromNotes(notes) {
    if (!notes) return null;
    const match = String(notes).match(FW_ACC_NOTES_REGEX);
    if (!match || !match[1]) return null;
    try {
      const parsed = JSON.parse(match[1]);
      if (parsed && typeof parsed === 'object') {
        return {
          account_id: String(parsed.id || parsed.account_id || '').trim(),
          account_name: String(parsed.name || parsed.account_name || '').trim(),
          account_type: String(parsed.type || parsed.account_type || '').trim()
        };
      }
    } catch (_) {}
    return null;
  }

  /**
   * Single Source of Truth account resolver:
   * 1. Extracts saved account (id, name, type, [[fw_acc:...]] notes tag, or tx-id cache)
   * 2. Validates strictly against the user's active accounts list
   * 3. Always falls back to the default Cash account if missing, empty, invalid, or deleted
   */
  function resolveTransactionAccount(tx, accountsList) {
    const activeAccounts = Array.isArray(accountsList) && accountsList.length > 0
      ? accountsList
      : loadAccounts();
    const cashAcc = getDefaultCashAccount(activeAccounts);

    const toResult = (acc) => ({
      ...acc,
      id: acc.id || 'acc_cash',
      name: displayAccountName(acc.name || 'Cash') || 'Cash',
      type: displayAccountType(acc.type || 'Cash') || 'Cash',
      account_id: acc.id || 'acc_cash',
      account_name: displayAccountName(acc.name || 'Cash') || 'Cash',
      account_type: displayAccountType(acc.type || 'Cash') || 'Cash'
    });

    if (!tx || typeof tx !== 'object') {
      return toResult(cashAcc);
    }

    const candidates = [];
    const directId = String(tx.account_id || tx.accountId || '').trim();
    const directName = String(tx.account_name || tx.accountName || tx.account || tx.paymentMethod || '').trim();
    const directType = String(tx.account_type || tx.accountType || '').trim();
    if (directId || directName || directType) {
      candidates.push({ id: directId, name: directName, type: directType });
    }

    const fromNotes = decodeAccountFromNotes(tx.notes);
    if (fromNotes && (fromNotes.account_id || fromNotes.account_name || fromNotes.account_type)) {
      candidates.push({
        id: fromNotes.account_id,
        name: fromNotes.account_name,
        type: fromNotes.account_type
      });
    }

    const cleanTxId = String(tx.id || '').trim();
    if (cleanTxId) {
      const cache = loadTxAccountCache();
      const cached = cache['id:' + cleanTxId];
      if (cached && (cached.account_id || cached.account_name || cached.account_type)) {
        candidates.push({
          id: String(cached.account_id || '').trim(),
          name: String(cached.account_name || '').trim(),
          type: String(cached.account_type || '').trim()
        });
      }
    }

    for (const cand of candidates) {
      const candId = String(cand.id || '').trim();
      const rawName = String(cand.name || '').trim();
      const cleanName = displayAccountName(rawName);
      const cleanType = displayAccountType(cand.type || '');

      if (candId) {
        const byId = activeAccounts.find(a => a && String(a.id || '').trim() === candId);
        if (byId) return toResult(byId);
      }
      if (cleanName) {
        const byName =
          activeAccounts.find(a => a && a.name === rawName) ||
          activeAccounts.find(a => a && displayAccountName(a.name).toLowerCase() === cleanName.toLowerCase());
        if (byName) return toResult(byName);
      }
      if (!candId && !cleanName && cleanType.toLowerCase() === 'cash') {
        return toResult(cashAcc);
      }
    }

    // Missing, empty, null/undefined, or pointing to a deleted account -> default Cash
    return toResult(cashAcc);
  }

  function normalizeTransaction(tx, accountsList) {
    if (!tx || typeof tx !== 'object') return tx;
    const resolved = resolveTransactionAccount(tx, accountsList);
    const cleanNotes = stripAccountTag(tx.notes || '');
    const cleanDesc = stripAccountTag(tx.description || tx.title || '');
    return {
      ...tx,
      description: cleanDesc,
      notes: cleanNotes,
      account: resolved.name,
      account_id: resolved.id,
      accountId: resolved.id,
      account_name: resolved.name,
      accountName: resolved.name,
      account_type: resolved.type,
      accountType: resolved.type
    };
  }

  function normalizeTransactions(list, accountsList) {
    if (!Array.isArray(list)) return [];
    const activeAccounts = Array.isArray(accountsList) && accountsList.length > 0
      ? accountsList
      : loadAccounts();
    return list.map(tx => normalizeTransaction(tx, activeAccounts));
  }

  /**
   * Computes net/income/expense balances per active account using normalized transactions.
   * All missing/empty/deleted-account transactions are accurately counted under Cash.
   */
  function computeAccountBalances(list, accountsList) {
    const activeAccounts = Array.isArray(accountsList) && accountsList.length > 0
      ? accountsList
      : loadAccounts();
    const normalized = normalizeTransactions(list, activeAccounts);
    const map = {};
    for (const tx of normalized) {
      const key = tx.account_name;
      if (!map[key]) {
        map[key] = {
          account_id: tx.account_id,
          account_name: tx.account_name,
          account_type: tx.account_type,
          income: 0,
          expense: 0,
          balance: 0,
          count: 0
        };
      }
      const amt = Number(tx.amount) || 0;
      if (tx.type === 'income') {
        map[key].income += amt;
        map[key].balance += amt;
      } else {
        map[key].expense += amt;
        map[key].balance -= amt;
      }
      map[key].count += 1;
    }
    return map;
  }

  /**
   * On Delete Account: reassigns all local transactions and tx-account cache records
   * referencing the deleted account directly to Cash, triggers cloud sync best-effort,
   * and notifies open views via `finwise:accounts-changed`.
   */
  function reassignDeletedAccountTransactions(removedAccount, remainingAccounts) {
    const cashAcc = getDefaultCashAccount(remainingAccounts);
    if (!removedAccount) return cashAcc;
    const removedId = String(removedAccount.id || '').trim();
    const removedNameLower = displayAccountName(removedAccount.name || '').toLowerCase();

    const matchesRemoved = (tx) => {
      if (!tx || typeof tx !== 'object') return false;
      const tid = String(tx.account_id || tx.accountId || '').trim();
      const tname = displayAccountName(tx.account_name || tx.accountName || tx.account || '').toLowerCase();
      if (removedId && tid && tid === removedId) return true;
      if (removedNameLower && tname && tname === removedNameLower) return true;
      const fromNotes = decodeAccountFromNotes(tx.notes);
      if (fromNotes) {
        if (removedId && fromNotes.account_id === removedId) return true;
        if (removedNameLower && displayAccountName(fromNotes.account_name).toLowerCase() === removedNameLower) return true;
      }
      return false;
    };

    // 1. Update all user transaction caches in localStorage
    try {
      for (let i = 0; i < localStorage.length; i++) {
        const key = localStorage.key(i);
        if (!key || !key.startsWith('finwise_transactions_')) continue;
        const raw = localStorage.getItem(key);
        if (!raw) continue;
        const parsed = JSON.parse(raw);
        if (!Array.isArray(parsed)) continue;
        let changed = false;
        const nextList = parsed.map(tx => {
          if (matchesRemoved(tx)) {
            changed = true;
            return normalizeTransaction({
              ...tx,
              account: cashAcc.name,
              account_id: cashAcc.id,
              accountId: cashAcc.id,
              account_name: cashAcc.name,
              accountName: cashAcc.name,
              account_type: cashAcc.type,
              accountType: cashAcc.type,
              notes: stripAccountTag(tx.notes || '')
            }, remainingAccounts);
          }
          return tx;
        });
        if (changed) {
          localStorage.setItem(key, JSON.stringify(nextList));
        }
      }
    } catch (_) {}

    // 2. Update tx-id account cache entries pointing to deleted account -> Cash
    try {
      const cache = loadTxAccountCache();
      let cacheChanged = false;
      for (const k of Object.keys(cache)) {
        const entry = cache[k];
        if (!entry) continue;
        const eId = String(entry.account_id || '').trim();
        const eName = displayAccountName(entry.account_name || '').toLowerCase();
        if ((removedId && eId === removedId) || (removedNameLower && eName === removedNameLower)) {
          cache[k] = { account_id: cashAcc.id, account_name: cashAcc.name, account_type: cashAcc.type };
          cacheChanged = true;
        }
      }
      if (cacheChanged) {
        localStorage.setItem(TX_ACCOUNT_CACHE_KEY, JSON.stringify(cache));
      }
    } catch (_) {}

    // 3. Best-effort Supabase reassignment so cloud DB stays synced on reload
    try {
      if (global.supabaseClient && removedAccount.name) {
        const userId = localStorage.getItem('finwise_user_id');
        if (userId) {
          global.supabaseClient
            .from('transactions')
            .update({
              account_id: cashAcc.id,
              account_name: cashAcc.name,
              account_type: cashAcc.type
            })
            .eq('user_id', userId)
            .eq('account_name', removedAccount.name)
            .then(() => {})
            .catch(() => {});
        }
      }
    } catch (_) {}

    // 4. Notify active page controllers to re-normalize & re-render immediately
    try {
      global.dispatchEvent(new CustomEvent('finwise:accounts-changed', {
        detail: { action: 'delete', removed: removedAccount, fallback: cashAcc }
      }));
    } catch (_) {}

    return cashAcc;
  }

  function resolveTxAccount(row, accountsList) {
    return resolveTransactionAccount(row, accountsList);
  }

  function renderTxAccountPill(accountOrTx, accountType) {
    const resolved = (accountOrTx && typeof accountOrTx === 'object')
      ? resolveTransactionAccount(accountOrTx)
      : resolveTransactionAccount({ account_name: accountOrTx, account_type: accountType });
    const label = resolved.name;
    const iconHtml = renderLogoHtml(resolved, 'sm')
      .replace(/w-6 h-6/g, 'w-4 h-4')
      .replace(/p-1/g, 'p-0.5')
      .replace(/text-base/g, 'text-[11px]');
    return `<span class="inline-flex items-center gap-1 px-1.5 py-0.5 rounded-md bg-indigo-50/80 dark:bg-slate-800/90 border border-indigo-100 dark:border-slate-700 text-[10px] font-semibold text-primary dark:text-slate-200 max-w-[140px] shrink-0" title="Account: ${esc(label)}">${iconHtml}<span class="truncate">${esc(label)}</span></span>`;
  }

  global.stripAccountTag = stripAccountTag;
  global.resolveTransactionAccount = resolveTransactionAccount;
  global.normalizeTransactions = normalizeTransactions;
  global.FinWiseAccountPicker = {
    getAccounts,
    getAccountNames,
    findAccountByName,
    getDefaultCashAccount,
    resolveOrFallbackToCash,
    resolveTransactionAccount,
    normalizeTransaction,
    normalizeTransactions,
    computeAccountBalances,
    reassignDeletedAccountTransactions,
    getAccountLogoStyle,
    resetDefaultAccounts,
    isDefaultPresetAccount,
    renderLogoHtml,
    renderDisplay,
    cacheTxAccount,
    resolveTxAccount,
    encodeAccountInNotes,
    decodeAccountFromNotes,
    extractAccountFromNotes: decodeAccountFromNotes,
    stripAccountFromNotes,
    stripAccountTag,
    renderTxAccountPill,
    _onLogoError: handleLogoImgError,
    _onLogoLoad: handleLogoImgLoad,
    open,
    close
  };
})(window);
