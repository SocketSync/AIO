/**
 * FinWise Interactive Account Picker & CRUD Manager
 * Persists custom accounts (Cash, Banks, E-Wallets, Cards) with custom logos/icons in localStorage.
 */
(function (global) {
  const STORAGE_KEY = 'finwise_custom_accounts_v2';
  const PRESET_EMOJIS = ['💵', '🏦', '📱', '💳', '🪙', '🏛️', '💎', '🛍️', '🧾', '🌍'];
  const PRESET_BRAND_LOGOS = [
    { name: 'Maybank', type: 'Bank', code: 'MBB', bg: '#FFC400', fg: '#111827' },
    { name: 'CIMB Bank', type: 'Bank', code: 'CIMB', bg: '#DC2626', fg: '#FFFFFF' },
    { name: 'Public Bank', type: 'Bank', code: 'PBB', bg: '#B91C1C', fg: '#FFFFFF' },
    { name: 'RHB Bank', type: 'Bank', code: 'RHB', bg: '#0284C7', fg: '#FFFFFF' },
    { name: 'Hong Leong Bank', type: 'Bank', code: 'HLB', bg: '#1D4ED8', fg: '#FFFFFF' },
    { name: 'TNG eWallet', type: 'E-Wallet', code: 'TNG', bg: '#0284C7', fg: '#FFFFFF' },
    { name: 'GrabPay', type: 'E-Wallet', code: 'GRAB', bg: '#16A34A', fg: '#FFFFFF' },
    { name: 'GXBank', type: 'Bank', code: 'GX', bg: '#EC4899', fg: '#FFFFFF' }
  ];

  const DEFAULT_ACCOUNTS = [
    // Cash
    { id: 'acc_cash', name: 'Cash', type: 'Cash', emoji: '💵', logoUrl: '', balance: 0 },
    // Major Local & Islamic Banks
    { id: 'acc_maybank', name: 'Maybank', type: 'Bank', emoji: '🏦', badge: { code: 'MBB', bg: '#FFC400', fg: '#111827' }, logoUrl: '', balance: 0 },
    { id: 'acc_cimb', name: 'CIMB Bank', type: 'Bank', emoji: '🏦', badge: { code: 'CIMB', bg: '#DC2626', fg: '#FFFFFF' }, logoUrl: '', balance: 0 },
    { id: 'acc_public', name: 'Public Bank', type: 'Bank', emoji: '🏦', badge: { code: 'PBB', bg: '#B91C1C', fg: '#FFFFFF' }, logoUrl: '', balance: 0 },
    { id: 'acc_rhb', name: 'RHB Bank', type: 'Bank', emoji: '🏦', badge: { code: 'RHB', bg: '#0284C7', fg: '#FFFFFF' }, logoUrl: '', balance: 0 },
    { id: 'acc_hlb', name: 'Hong Leong Bank', type: 'Bank', emoji: '🏦', badge: { code: 'HLB', bg: '#1D4ED8', fg: '#FFFFFF' }, logoUrl: '', balance: 0 },
    { id: 'acc_ambank', name: 'AmBank', type: 'Bank', emoji: '🏦', badge: { code: 'AM', bg: '#EAB308', fg: '#111827' }, logoUrl: '', balance: 0 },
    { id: 'acc_bank_islam', name: 'Bank Islam', type: 'Bank', emoji: '🏦', badge: { code: 'BIMB', bg: '#991B1B', fg: '#FFFFFF' }, logoUrl: '', balance: 0 },
    { id: 'acc_muamalat', name: 'Bank Muamalat', type: 'Bank', emoji: '🏦', badge: { code: 'BMMB', bg: '#EA580C', fg: '#FFFFFF' }, logoUrl: '', balance: 0 },
    { id: 'acc_bank_rakyat', name: 'Bank Rakyat', type: 'Bank', emoji: '🏦', badge: { code: 'BR', bg: '#0369A1', fg: '#FFFFFF' }, logoUrl: '', balance: 0 },
    { id: 'acc_bsn', name: 'BSN (Bank Simpanan Nasional)', type: 'Bank', emoji: '🏦', badge: { code: 'BSN', bg: '#16A34A', fg: '#FFFFFF' }, logoUrl: '', balance: 0 },
    { id: 'acc_alliance', name: 'Alliance Bank', type: 'Bank', emoji: '🏦', badge: { code: 'ALB', bg: '#7C3AED', fg: '#FFFFFF' }, logoUrl: '', balance: 0 },
    { id: 'acc_affin', name: 'Affin Bank', type: 'Bank', emoji: '🏦', badge: { code: 'AB', bg: '#1E40AF', fg: '#FFFFFF' }, logoUrl: '', balance: 0 },
    // Foreign & Digital Banks in Malaysia
    { id: 'acc_ocbc', name: 'OCBC Bank', type: 'Bank', emoji: '🏦', badge: { code: 'OCBC', bg: '#DC2626', fg: '#FFFFFF' }, logoUrl: '', balance: 0 },
    { id: 'acc_uob', name: 'UOB Malaysia', type: 'Bank', emoji: '🏦', badge: { code: 'UOB', bg: '#1E3A8A', fg: '#FFFFFF' }, logoUrl: '', balance: 0 },
    { id: 'acc_hsbc', name: 'HSBC Malaysia', type: 'Bank', emoji: '🏦', badge: { code: 'HSBC', bg: '#DB0011', fg: '#FFFFFF' }, logoUrl: '', balance: 0 },
    { id: 'acc_scb', name: 'Standard Chartered', type: 'Bank', emoji: '🏦', badge: { code: 'SCB', bg: '#059669', fg: '#FFFFFF' }, logoUrl: '', balance: 0 },
    { id: 'acc_gxbank', name: 'GXBank', type: 'Bank', emoji: '🏦', badge: { code: 'GX', bg: '#EC4899', fg: '#FFFFFF' }, logoUrl: '', balance: 0 },
    { id: 'acc_aeon', name: 'AEON Bank', type: 'Bank', emoji: '🏦', badge: { code: 'AEON', bg: '#EAB308', fg: '#111827' }, logoUrl: '', balance: 0 },
    { id: 'acc_boost_bank', name: 'Boost Bank', type: 'Bank', emoji: '🏦', badge: { code: 'BSTB', bg: '#2563EB', fg: '#FFFFFF' }, logoUrl: '', balance: 0 },
    // Popular E-Wallets & Cards
    { id: 'acc_tng', name: 'TNG eWallet', type: 'E-Wallet', emoji: '📱', badge: { code: 'TNG', bg: '#0284C7', fg: '#FFFFFF' }, logoUrl: '', balance: 0 },
    { id: 'acc_grabpay', name: 'GrabPay', type: 'E-Wallet', emoji: '📱', badge: { code: 'GRAB', bg: '#16A34A', fg: '#FFFFFF' }, logoUrl: '', balance: 0 },
    { id: 'acc_shopeepay', name: 'ShopeePay', type: 'E-Wallet', emoji: '📱', badge: { code: 'SPAY', bg: '#EA580C', fg: '#FFFFFF' }, logoUrl: '', balance: 0 },
    { id: 'acc_boost', name: 'Boost', type: 'E-Wallet', emoji: '📱', badge: { code: 'BST', bg: '#DC2626', fg: '#FFFFFF' }, logoUrl: '', balance: 0 },
    { id: 'acc_mae', name: 'MAE (Maybank)', type: 'Card', emoji: '💳', badge: { code: 'MAE', bg: '#FFC400', fg: '#111827' }, logoUrl: '', balance: 0 },
    { id: 'acc_wise', name: 'Wise', type: 'Card', emoji: '🌍', badge: { code: 'WISE', bg: '#0F766E', fg: '#FFFFFF' }, logoUrl: '', balance: 0 }
  ];

  function esc(str) {
    return String(str == null ? '' : str)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;');
  }

  function loadAccounts() {
    try {
      const raw = localStorage.getItem(STORAGE_KEY);
      if (raw) {
        const parsed = JSON.parse(raw);
        if (Array.isArray(parsed) && parsed.length > 0) {
          return parsed;
        }
      }
    } catch (_) {}
    const seeded = JSON.parse(JSON.stringify(DEFAULT_ACCOUNTS));
    saveAccounts(seeded);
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
    return list.find(a => a.name === name) ||
      list.find(a => a.name.toLowerCase() === String(name).toLowerCase()) ||
      null;
  }

  function renderLogoHtml(acc, size = 'md') {
    const dim = size === 'sm' ? 'w-7 h-5 text-[9px]' : 'w-9 h-7 text-[10px]';
    const imgDim = size === 'sm' ? 'w-6 h-6' : 'w-8 h-8';
    const fallbackHtml = (acc && acc.badge && acc.badge.code)
      ? `<span class="inline-flex items-center justify-center ${dim} rounded-md font-extrabold tracking-tight shrink-0 shadow-2xs" style="background:${esc(acc.badge.bg)};color:${esc(acc.badge.fg)};">${esc(acc.badge.code)}</span>`
      : `<span class="${size === 'sm' ? 'text-base' : 'text-xl'} leading-none shrink-0">${esc((acc && acc.emoji) ? acc.emoji : '💳')}</span>`;
    if (acc && acc.logoUrl) {
      return `<span class="inline-flex items-center shrink-0"><img src="${esc(acc.logoUrl)}" alt="${esc(acc.name)}" class="${imgDim} rounded-lg object-cover border border-slate-200 bg-white shrink-0" onerror="this.style.display='none';if(this.nextElementSibling)this.nextElementSibling.classList.remove('hidden');" /><span class="hidden">${fallbackHtml}</span></span>`;
    }
    return fallbackHtml;
  }

  let modalEl = null;
  let activeConfig = null;
  let isManageMode = false;
  let editingIndex = null;
  let showAddForm = false;
  let draftLogoUrl = '';
  let draftBadge = null;
  let searchQuery = '';

  function ensureModal() {
    if (modalEl) return modalEl;
    modalEl = document.createElement('div');
    modalEl.id = 'finwiseAccountPickerModal';
    modalEl.className = 'hidden fixed inset-0 z-[92] items-end sm:items-center justify-center bg-slate-900/45 backdrop-blur-xs p-3';
    modalEl.addEventListener('click', function (e) {
      if (e.target === modalEl) close();
    });
    modalEl.innerHTML = `
      <div class="w-full max-w-md rounded-2xl bg-white border border-slate-200 shadow-2xl overflow-hidden flex flex-col max-h-[84vh]">
        <div class="flex items-center justify-between px-4 py-3 border-b border-slate-100 bg-slate-50/70">
          <div class="flex items-center gap-2">
            <span id="fwAccModalTitle" class="text-sm font-bold text-slate-900">Select Account</span>
          </div>
          <div class="flex items-center gap-1">
            <button type="button" id="fwAccEditToggleBtn" title="Manage Accounts"
              class="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-lg text-xs font-semibold text-primary hover:bg-indigo-50 transition-colors">
              <span class="material-symbols-outlined text-[16px]" id="fwAccEditIcon">edit</span>
              <span id="fwAccEditLabel">Edit</span>
            </button>
            <button type="button" id="fwAccCloseBtn"
              class="p-1.5 rounded-lg text-slate-400 hover:text-slate-700 hover:bg-slate-100 transition-colors">
              <span class="material-symbols-outlined text-[18px]">close</span>
            </button>
          </div>
        </div>
        <div id="fwAccModalBody" class="p-4 overflow-y-auto space-y-3"></div>
      </div>
    `;
    document.body.appendChild(modalEl);
    document.getElementById('fwAccCloseBtn').addEventListener('click', close);
    document.addEventListener('keydown', function (e) {
      if (e.key === 'Escape' && modalEl && !modalEl.classList.contains('hidden')) {
        close();
      }
    });
    document.getElementById('fwAccEditToggleBtn').addEventListener('click', function () {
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
    const resolvedName = accountName !== undefined ? accountName : (nameInput ? nameInput.value : '');
    const resolvedType = accountType !== undefined ? accountType : (typeInput ? typeInput.value : '');
    const found = findAccountByName(resolvedName);

    if (typeInput) typeInput.value = found ? found.type : (resolvedType || '');
    if (nameInput) nameInput.value = found ? found.name : (resolvedName || '');

    if (!display) return;
    if (found) {
      display.className = 'flex items-center gap-2.5 min-w-0 truncate text-slate-900 font-medium';
      display.innerHTML = `${renderLogoHtml(found, 'sm')}<span class="truncate">${esc(found.name)}</span><span class="text-[10px] font-semibold px-1.5 py-0.5 rounded bg-slate-100 text-slate-500 shrink-0">${esc(found.type)}</span>`;
    } else if (resolvedName) {
      display.className = 'flex items-center gap-2.5 min-w-0 truncate text-slate-900 font-medium';
      display.innerHTML = `<span class="text-base leading-none">💳</span><span class="truncate">${esc(resolvedName)}</span>`;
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

  function readImageAsDataUrl(file, callback) {
    if (!file) return;
    const reader = new FileReader();
    reader.onload = function (ev) {
      const img = new Image();
      img.onload = function () {
        const canvas = document.createElement('canvas');
        const maxSide = 96;
        const scale = Math.min(1, maxSide / Math.max(img.width, img.height));
        canvas.width = Math.max(1, Math.round(img.width * scale));
        canvas.height = Math.max(1, Math.round(img.height * scale));
        const ctx = canvas.getContext('2d');
        ctx.drawImage(img, 0, 0, canvas.width, canvas.height);
        callback(canvas.toDataURL('image/png'));
      };
      img.src = ev.target.result;
    };
    reader.readAsDataURL(file);
  }

  function renderAccountForm(prefix, existing) {
    const emojiVal = existing ? (existing.emoji || '💳') : '💳';
    const nameVal = existing ? existing.name : '';
    const typeVal = existing ? (existing.type || 'Bank') : 'Bank';
    const balVal = existing && existing.balance ? existing.balance : '';
    const urlVal = draftLogoUrl || (existing ? (existing.logoUrl || '') : '');

    return `
      <div class="rounded-xl border border-indigo-200 bg-indigo-50/40 p-3 space-y-2.5">
        <div class="text-xs font-bold text-primary">${existing ? 'Edit Account' : 'Add Custom Account'}</div>
        <div class="grid grid-cols-3 gap-2">
          <input id="${prefix}AccName" type="text" maxlength="40" value="${esc(nameVal)}" placeholder="Name (e.g. Maybank, Wise)"
            class="col-span-2 rounded-lg border border-slate-300 bg-white px-2.5 py-2 text-xs font-medium outline-none focus:border-primary" />
          <select id="${prefix}AccType"
            class="rounded-lg border border-slate-300 bg-white px-2 py-2 text-xs font-medium outline-none focus:border-primary">
            <option value="Cash" ${typeVal === 'Cash' ? 'selected' : ''}>Cash</option>
            <option value="Bank" ${typeVal === 'Bank' ? 'selected' : ''}>Bank</option>
            <option value="E-Wallet" ${typeVal === 'E-Wallet' ? 'selected' : ''}>E-Wallet</option>
            <option value="Card" ${typeVal === 'Card' ? 'selected' : ''}>Card</option>
            <option value="Other" ${typeVal === 'Other' ? 'selected' : ''}>Other</option>
          </select>
        </div>
        <div class="grid grid-cols-3 gap-2 items-center">
          <input id="${prefix}AccEmoji" type="text" maxlength="4" value="${esc(emojiVal)}" placeholder="Emoji"
            class="text-center rounded-lg border border-slate-300 bg-white py-1.5 text-base outline-none focus:border-primary" />
          <input id="${prefix}AccBalance" type="number" step="0.01" value="${esc(balVal)}" placeholder="Initial Bal (RM)"
            class="col-span-2 rounded-lg border border-slate-300 bg-white px-2.5 py-2 text-xs font-medium outline-none focus:border-primary" />
        </div>
        <div class="flex flex-wrap gap-1">
          ${PRESET_EMOJIS.map(em => `<button type="button" data-pick-emoji="${em}" class="w-7 h-7 rounded-lg border border-slate-200 bg-white hover:border-primary text-sm flex items-center justify-center">${em}</button>`).join('')}
        </div>
        <div class="space-y-1">
          <div class="text-[10px] font-semibold text-slate-500">Quick Malaysian Bank / Wallet Badges:</div>
          <div class="flex flex-wrap gap-1">
            ${PRESET_BRAND_LOGOS.map((b, bi) => `<button type="button" data-pick-brand="${bi}" class="px-2 py-1 rounded-md text-[10px] font-bold shadow-2xs" style="background:${b.bg};color:${b.fg};">${b.code}</button>`).join('')}
          </div>
        </div>
        <div class="space-y-1.5 pt-1 border-t border-indigo-100">
          <div class="text-[10px] font-semibold text-slate-500">Or Custom Logo (Upload Image or Paste URL):</div>
          <div class="flex items-center gap-2">
            <input id="${prefix}AccLogoUrl" type="url" value="${esc(urlVal)}" placeholder="https://example.com/logo.png"
              class="flex-1 rounded-lg border border-slate-300 bg-white px-2.5 py-1.5 text-xs outline-none focus:border-primary" />
            <label class="px-2.5 py-1.5 rounded-lg border border-slate-300 bg-white hover:bg-slate-50 text-[11px] font-semibold text-slate-700 cursor-pointer shrink-0">
              Upload
              <input id="${prefix}AccLogoFile" type="file" accept="image/*" class="hidden" />
            </label>
          </div>
        </div>
        <div class="flex justify-end gap-2 pt-1">
          <button type="button" id="${prefix}CancelBtn" class="px-3 py-1.5 rounded-lg text-xs font-semibold text-slate-600 hover:bg-slate-200/70">Cancel</button>
          <button type="button" id="${prefix}SaveBtn" class="px-3 py-1.5 rounded-lg text-xs font-bold bg-primary text-white hover:bg-primary-container">${existing ? 'Save' : 'Add Account'}</button>
        </div>
      </div>
    `;
  }

  function wireFormEvents(prefix, onSave, onCancel) {
    const body = document.getElementById('fwAccModalBody');
    body.querySelectorAll('[data-pick-emoji]').forEach(btn => {
      btn.addEventListener('click', () => {
        document.getElementById(`${prefix}AccEmoji`).value = btn.getAttribute('data-pick-emoji');
        draftBadge = null;
        draftLogoUrl = '';
        document.getElementById(`${prefix}AccLogoUrl`).value = '';
      });
    });
    body.querySelectorAll('[data-pick-brand]').forEach(btn => {
      btn.addEventListener('click', () => {
        const b = PRESET_BRAND_LOGOS[parseInt(btn.getAttribute('data-pick-brand'), 10)];
        if (!b) return;
        const nameInput = document.getElementById(`${prefix}AccName`);
        const typeSelect = document.getElementById(`${prefix}AccType`);
        if (nameInput && !nameInput.value.trim()) nameInput.value = b.name;
        if (typeSelect) typeSelect.value = b.type;
        draftBadge = { code: b.code, bg: b.bg, fg: b.fg };
        draftLogoUrl = '';
        document.getElementById(`${prefix}AccLogoUrl`).value = '';
      });
    });
    const fileInput = document.getElementById(`${prefix}AccLogoFile`);
    if (fileInput) {
      fileInput.addEventListener('change', (e) => {
        const f = e.target.files && e.target.files[0];
        readImageAsDataUrl(f, (dataUrl) => {
          draftLogoUrl = dataUrl;
          document.getElementById(`${prefix}AccLogoUrl`).value = dataUrl;
        });
      });
    }
    document.getElementById(`${prefix}CancelBtn`).addEventListener('click', onCancel);
    document.getElementById(`${prefix}SaveBtn`).addEventListener('click', () => {
      const name = (document.getElementById(`${prefix}AccName`).value || '').replace(/[<>]/g, '').trim();
      if (!name) return;
      const type = document.getElementById(`${prefix}AccType`).value || 'Other';
      const emoji = (document.getElementById(`${prefix}AccEmoji`).value || '💳').trim() || '💳';
      const balance = parseFloat(document.getElementById(`${prefix}AccBalance`).value) || 0;
      const logoUrl = (document.getElementById(`${prefix}AccLogoUrl`).value || '').trim();
      onSave({ name, type, emoji, balance, logoUrl, badge: logoUrl ? null : draftBadge });
    });
  }

  function renderModal() {
    if (!activeConfig) return;
    const list = loadAccounts();
    const nameInput = document.getElementById(activeConfig.nameInputId);
    const currentSelected = nameInput ? nameInput.value : '';

    document.getElementById('fwAccModalTitle').textContent = isManageMode ? 'Manage Accounts' : 'Select Account';
    document.getElementById('fwAccEditIcon').textContent = isManageMode ? 'check' : 'edit';
    document.getElementById('fwAccEditLabel').textContent = isManageMode ? 'Done' : 'Edit';

    const body = document.getElementById('fwAccModalBody');

    if (!isManageMode) {
      const renderGridItems = () => {
        const gridWrap = document.getElementById('fwAccGridWrap');
        if (!gridWrap) return;
        const q = searchQuery.toLowerCase().trim();
        const indexed = list.map((acc, idx) => ({ acc, idx })).filter(({ acc }) =>
          !q || acc.name.toLowerCase().includes(q) || (acc.type || '').toLowerCase().includes(q)
        );
        if (indexed.length === 0) {
          gridWrap.innerHTML = '<div class="py-6 text-center text-xs text-slate-500">No matching accounts found</div>';
          return;
        }
        const tiles = indexed.map(({ acc, idx }) => {
          const isSel = acc.name === currentSelected;
          const balText = acc.balance ? `RM ${Number(acc.balance).toFixed(2)}` : acc.type;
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
                <div class="text-[10px] font-medium text-slate-500 truncate">${esc(balText)}</div>
              </div>
              ${isSel ? '<span class="material-symbols-outlined text-primary text-[18px] shrink-0">check_circle</span>' : ''}
            </button>
          `;
        }).join('');
        gridWrap.innerHTML = `<div class="grid grid-cols-1 sm:grid-cols-2 gap-2">${tiles}</div>`;
        gridWrap.querySelectorAll('.fw-acc-tile').forEach(btn => {
          btn.addEventListener('click', () => {
            const acc = list[parseInt(btn.getAttribute('data-acc-idx'), 10)];
            selectAndClose(acc);
          });
        });
      };

      body.innerHTML = `
        <div class="relative flex items-center">
          <span class="material-symbols-outlined absolute left-3 text-slate-400 text-[18px]">search</span>
          <input id="fwAccSearchInput" type="search" value="${esc(searchQuery)}"
            placeholder="Search banks, e-wallets, cash..."
            class="w-full rounded-xl border border-slate-300 bg-white pl-9 pr-3 py-2 text-xs font-medium text-slate-900 outline-none focus:border-primary" />
        </div>
        <div id="fwAccGridWrap"></div>
        <button type="button" id="fwAccQuickAddBtn"
          class="w-full py-2.5 rounded-xl border border-dashed border-slate-300 bg-slate-50/70 hover:border-primary hover:bg-indigo-50/50 text-xs font-bold text-primary flex items-center justify-center gap-1.5 transition-colors">
          <span class="material-symbols-outlined text-[16px]">add_circle</span>
          <span>Add Account</span>
        </button>
      `;

      renderGridItems();

      const searchEl = document.getElementById('fwAccSearchInput');
      if (searchEl) {
        searchEl.addEventListener('input', (e) => {
          searchQuery = e.target.value;
          renderGridItems();
        });
      }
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
            class="w-full py-2.5 rounded-xl border border-dashed border-primary/50 bg-indigo-50/40 hover:bg-indigo-50 text-primary text-xs font-bold flex items-center justify-center gap-1.5 transition-colors">
            <span class="material-symbols-outlined text-[16px]">add</span>
            <span>Add Custom Account</span>
          </button>`;

      const rows = list.map((acc, idx) => {
        if (editingIndex === idx) {
          return renderAccountForm('fwEdit', acc);
        }
        return `
          <div class="rounded-xl border border-slate-200 bg-white px-3 py-2.5 flex items-center justify-between gap-2">
            <div class="flex items-center gap-2.5 min-w-0 flex-1">
              ${renderLogoHtml(acc, 'sm')}
              <div class="min-w-0">
                <div class="text-xs font-semibold text-slate-900 truncate">${esc(acc.name)}</div>
                <div class="text-[10px] text-slate-500">${esc(acc.type)}${acc.balance ? ` · RM ${Number(acc.balance).toFixed(2)}` : ''}</div>
              </div>
            </div>
            <div class="flex items-center gap-0.5 shrink-0">
              <button type="button" data-acc-up="${idx}" ${idx === 0 ? 'disabled' : ''} title="Move up"
                class="p-1 rounded text-slate-400 hover:text-slate-700 disabled:opacity-25">
                <span class="material-symbols-outlined text-[16px]">arrow_upward</span>
              </button>
              <button type="button" data-acc-down="${idx}" ${idx === list.length - 1 ? 'disabled' : ''} title="Move down"
                class="p-1 rounded text-slate-400 hover:text-slate-700 disabled:opacity-25">
                <span class="material-symbols-outlined text-[16px]">arrow_downward</span>
              </button>
              <button type="button" data-acc-edit="${idx}" title="Edit account"
                class="p-1 rounded text-slate-500 hover:text-primary hover:bg-indigo-50">
                <span class="material-symbols-outlined text-[16px]">edit</span>
              </button>
              <button type="button" data-acc-del="${idx}" ${list.length <= 1 ? 'disabled' : ''} title="Delete account"
                class="p-1 rounded text-slate-400 hover:text-rose-600 hover:bg-rose-50 disabled:opacity-25">
                <span class="material-symbols-outlined text-[16px]">delete</span>
              </button>
            </div>
          </div>
        `;
      }).join('');

      body.innerHTML = `${addSection}<div class="space-y-2">${rows}</div>`;

      if (showAddForm) {
        wireFormEvents('fwNew', (data) => {
          const accounts = loadAccounts();
          const newAcc = {
            id: 'acc_' + Date.now(),
            name: data.name,
            type: data.type,
            emoji: data.emoji,
            logoUrl: data.logoUrl,
            badge: data.badge,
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
            logoUrl: data.logoUrl,
            badge: data.badge,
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
        });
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
          if (!confirm(`Delete account "${accounts[idx].name}"? Existing transactions will keep their saved label.`)) return;
          const removed = accounts.splice(idx, 1)[0];
          saveAccounts(accounts);
          if (currentSelected === removed.name) {
            renderDisplay(activeConfig, '', '');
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
    activeConfig = config;
    isManageMode = false;
    editingIndex = null;
    showAddForm = false;
    draftBadge = null;
    draftLogoUrl = '';
    searchQuery = '';
    const modal = ensureModal();
    renderModal();
    modal.classList.remove('hidden');
    modal.classList.add('flex');
  }

  function close() {
    if (!modalEl) return;
    modalEl.classList.add('hidden');
    modalEl.classList.remove('flex');
  }

  global.FinWiseAccountPicker = {
    getAccounts,
    getAccountNames,
    findAccountByName,
    renderDisplay,
    open,
    close
  };
})(window);
