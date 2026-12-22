/**
 * AIO-286: FinWise Interactive Category Grid Picker & CRUD Manager
 * Persists custom Expense & Income categories (with emojis) in localStorage.
 */
(function (global) {
  const STORAGE_KEY = 'finwise_custom_categories_v1';
  const QUICK_EMOJIS = ['🍜', '🚕', '🛒', '🛍️', '🎬', '💡', '💊', '📚', '📦', '💰', '💻', '📈', '✨', '☕', '🏠', '✈️', '🎁', '🐾'];

  const DEFAULT_CATEGORIES = {
    expense: [
      { name: 'Food & Dining', emoji: '🍜' },
      { name: 'Transportation', emoji: '🚕' },
      { name: 'Groceries', emoji: '🛒' },
      { name: 'Shopping', emoji: '🛍️' },
      { name: 'Entertainment', emoji: '🎬' },
      { name: 'Bills & Utilities', emoji: '💡' },
      { name: 'Health & Wellness', emoji: '💊' },
      { name: 'Education & Self-Care', emoji: '📚' },
      { name: 'Other Expenses', emoji: '📦' }
    ],
    income: [
      { name: 'Salary', emoji: '💰' },
      { name: 'Freelance', emoji: '💻' },
      { name: 'Investments', emoji: '📈' },
      { name: 'Other Income', emoji: '✨' }
    ]
  };

  function esc(str) {
    return String(str == null ? '' : str)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;');
  }

  function loadStore() {
    try {
      const raw = localStorage.getItem(STORAGE_KEY);
      if (raw) {
        const parsed = JSON.parse(raw);
        if (parsed && Array.isArray(parsed.expense) && parsed.expense.length > 0 &&
            Array.isArray(parsed.income) && parsed.income.length > 0) {
          return parsed;
        }
      }
    } catch (_) {}
    const seeded = JSON.parse(JSON.stringify(DEFAULT_CATEGORIES));
    saveStore(seeded);
    return seeded;
  }

  function saveStore(data) {
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(data));
    } catch (_) {}
  }

  function getCategories(type) {
    const store = loadStore();
    return store[type === 'income' ? 'income' : 'expense'] || store.expense;
  }

  function getCategoryNames(type) {
    return getCategories(type).map(c => c.name);
  }

  function findCategory(type, name) {
    const list = getCategories(type);
    if (!name) return list[0];
    return list.find(c => c.name === name) ||
      list.find(c => c.name.toLowerCase() === String(name).toLowerCase()) ||
      list[0];
  }

  let modalEl = null;
  let activeConfig = null;
  let isManageMode = false;
  let editingIndex = null;
  let showAddForm = false;
  let searchQuery = '';

  function ensureModal() {
    if (modalEl) return modalEl;
    modalEl = document.createElement('div');
    modalEl.id = 'finwiseCategoryPickerModal';
    modalEl.className = 'hidden fixed inset-0 z-[90] items-end sm:items-center justify-center bg-slate-950/65 backdrop-blur-sm p-3';
    modalEl.addEventListener('click', function (e) {
      if (e.target === modalEl) close();
    });
    modalEl.innerHTML = `
      <div class="w-full max-w-md rounded-2xl bg-white dark:bg-[#0F172A] border border-slate-200 dark:border-slate-700/80 shadow-2xl overflow-hidden flex flex-col max-h-[82vh]">
        <div class="fw-modal-header flex items-center justify-between px-4 py-3 border-b border-slate-200 dark:border-slate-800 bg-white dark:bg-[#0F172A]">
          <div class="flex items-center gap-2">
            <span id="fwCatModalTitle" class="text-sm font-bold text-slate-900 dark:text-slate-100">Select Category</span>
            <span id="fwCatTypeBadge" class="text-[10px] font-bold uppercase px-2 py-0.5 rounded-full bg-indigo-50 dark:bg-slate-800 text-primary dark:text-indigo-300"></span>
          </div>
          <div class="flex items-center gap-1.5">
            <button type="button" id="fwCatEditToggleBtn" title="Manage Categories"
              class="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-lg text-xs font-semibold text-primary hover:bg-indigo-50 dark:text-blue-400 dark:hover:bg-slate-800 transition-colors">
              <span class="material-symbols-outlined text-[16px]" id="fwCatEditIcon">edit</span>
              <span id="fwCatEditLabel">Edit</span>
            </button>
            <button type="button" id="fwCatCloseBtn" aria-label="Close category selector"
              class="p-1.5 rounded-lg text-slate-500 hover:text-slate-800 hover:bg-slate-100 dark:text-slate-300 dark:hover:text-white dark:hover:bg-slate-800 transition-colors">
              <span class="material-symbols-outlined text-[18px]" aria-hidden="true">close</span>
            </button>
          </div>
        </div>
        <div id="fwCatModalBody" class="fw-modal-scroll p-4 overflow-y-auto space-y-3 bg-white dark:bg-[#0F172A]"></div>
      </div>
    `;
    document.body.appendChild(modalEl);
    document.getElementById('fwCatCloseBtn').addEventListener('click', close);
    document.addEventListener('keydown', function (e) {
      if (e.key === 'Escape' && modalEl && !modalEl.classList.contains('hidden')) {
        close();
      }
    });
    document.getElementById('fwCatEditToggleBtn').addEventListener('click', function () {
      isManageMode = !isManageMode;
      editingIndex = null;
      showAddForm = false;
      renderModal();
    });
    return modalEl;
  }

  function renderDisplay(config, selectedName) {
    const input = document.getElementById(config.inputId);
    const display = document.getElementById(config.displayId);
    const type = config.getType ? config.getType() : 'expense';
    const cat = findCategory(type, selectedName || (input ? input.value : ''));
    if (input && cat) input.value = cat.name;
    if (display && cat) {
      display.innerHTML = `<span class="text-base leading-none">${esc(cat.emoji)}</span><span class="truncate font-medium text-slate-900">${esc(cat.name)}</span>`;
    }
  }

  function selectAndClose(name) {
    if (!activeConfig) return;
    renderDisplay(activeConfig, name);
    if (typeof activeConfig.onChange === 'function') {
      activeConfig.onChange(name);
    }
    close();
  }

  function renderEmojiPills(targetInputId) {
    return QUICK_EMOJIS.map(em => `
      <button type="button" aria-label="Choose category icon ${em}" onclick="document.getElementById('${targetInputId}').value='${em}'"
        class="w-7 h-7 rounded-lg border border-slate-200 hover:border-primary hover:bg-indigo-50 flex items-center justify-center text-sm transition-colors">${em}</button>
    `).join('');
  }

  function renderModal() {
    if (!activeConfig) return;
    const type = activeConfig.getType ? activeConfig.getType() : 'expense';
    const list = getCategories(type);
    const input = document.getElementById(activeConfig.inputId);
    const currentSelected = input ? input.value : '';

    document.getElementById('fwCatModalTitle').textContent = isManageMode ? 'Manage Categories' : 'Select Category';
    const badge = document.getElementById('fwCatTypeBadge');
    badge.textContent = type === 'income' ? 'Income' : 'Expense';
    badge.className = type === 'income'
      ? 'text-[10px] font-bold uppercase px-2 py-0.5 rounded-full bg-emerald-50 text-emerald-700'
      : 'text-[10px] font-bold uppercase px-2 py-0.5 rounded-full bg-rose-50 text-rose-700';

    document.getElementById('fwCatEditIcon').textContent = isManageMode ? 'check' : 'edit';
    document.getElementById('fwCatEditLabel').textContent = isManageMode ? 'Done' : 'Edit';

    const body = document.getElementById('fwCatModalBody');
    if (!isManageMode) {
      const renderGrid = () => {
        const q = searchQuery.trim().toLowerCase();
        const filteredList = q
          ? list.filter(cat => cat.name.toLowerCase().includes(q))
          : list;
        const tiles = filteredList.map(cat => {
          const isSel = cat.name === currentSelected;
          return `
            <button type="button" data-cat-name="${esc(cat.name)}"
              class="fw-cat-tile rounded-xl border p-2.5 flex flex-col items-center justify-center gap-1 text-center transition-all ${
                isSel
                  ? 'border-primary bg-indigo-50/80 ring-1 ring-primary shadow-xs'
                  : 'border-slate-200 bg-white hover:border-primary/60 hover:bg-slate-50'
              }">
              <span class="text-2xl leading-none">${esc(cat.emoji)}</span>
              <span class="text-[11px] font-semibold text-slate-800 line-clamp-2 leading-tight">${esc(cat.name)}</span>
            </button>
          `;
        }).join('');

        const emptyMsg = filteredList.length === 0
          ? `<div class="col-span-3 rounded-xl border border-slate-200 bg-slate-50 p-3 text-center text-xs text-slate-500">No categories match "${esc(searchQuery.trim())}"</div>`
          : '';

        const gridEl = document.getElementById('fwCatGrid');
        if (!gridEl) return;
        gridEl.innerHTML = `
          ${tiles}
          ${emptyMsg}
          <button type="button" id="fwCatQuickAddTile"
            class="rounded-xl border border-dashed border-slate-300 bg-slate-50/70 hover:border-primary hover:bg-indigo-50/50 p-2.5 flex flex-col items-center justify-center gap-1 text-center transition-all">
            <span class="w-7 h-7 rounded-full bg-primary/10 text-primary flex items-center justify-center font-bold text-base" aria-hidden="true">+</span>
            <span class="text-[11px] font-semibold text-primary">Add</span>
          </button>
        `;
        gridEl.querySelectorAll('.fw-cat-tile').forEach(btn => {
          btn.addEventListener('click', () => selectAndClose(btn.getAttribute('data-cat-name')));
        });
        document.getElementById('fwCatQuickAddTile').addEventListener('click', () => {
          isManageMode = true;
          showAddForm = true;
          editingIndex = null;
          renderModal();
        });
      };

      body.innerHTML = `
        <div class="relative">
          <span class="material-symbols-outlined text-[16px] text-slate-400 absolute left-3 top-1/2 -translate-y-1/2 pointer-events-none">search</span>
          <input id="fwCatSearchInput" type="search" value="${esc(searchQuery)}" placeholder="Search categories..."
            aria-label="Search categories"
            class="w-full pl-9 pr-3 py-2 rounded-xl border border-slate-200 bg-slate-50/80 text-xs font-medium text-slate-800 outline-none focus:border-primary focus:bg-white transition-all" />
        </div>
        <div id="fwCatGrid" class="grid grid-cols-3 gap-2"></div>
      `;

      renderGrid();
      const searchInput = document.getElementById('fwCatSearchInput');
      if (searchInput) {
        searchInput.addEventListener('input', function (e) {
          searchQuery = e.target.value || '';
          renderGrid();
        });
      }
    } else {
      const addFormHtml = showAddForm ? `
        <div class="rounded-xl border border-indigo-200 bg-indigo-50/40 p-3 space-y-2.5">
          <div class="text-xs font-bold text-primary">New ${type === 'income' ? 'Income' : 'Expense'} Category</div>
          <div class="flex items-center gap-2">
            <input id="fwNewCatEmoji" type="text" aria-label="New category emoji" maxlength="4" value="🏷️"
              class="w-14 text-center rounded-lg border border-slate-300 bg-white py-2 text-base outline-none focus:border-primary" />
            <input id="fwNewCatName" type="text" aria-label="New category name" maxlength="40" placeholder="Category name (e.g. Pets, Gym)"
              class="flex-1 rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-medium outline-none focus:border-primary" />
          </div>
          <div class="flex flex-wrap gap-1">${renderEmojiPills('fwNewCatEmoji')}</div>
          <div class="flex justify-end gap-2 pt-1">
            <button type="button" id="fwCancelAddBtn" class="px-3 py-1.5 rounded-lg text-xs font-semibold text-slate-600 hover:bg-slate-200/70">Cancel</button>
            <button type="button" id="fwConfirmAddBtn" class="px-3 py-1.5 rounded-lg text-xs font-bold bg-primary text-white hover:bg-primary-container">Add Category</button>
          </div>
        </div>
      ` : `
        <button type="button" id="fwOpenAddBtn"
          class="w-full py-2.5 rounded-xl border border-dashed border-primary/50 bg-indigo-50/40 hover:bg-indigo-50 text-primary text-xs font-bold flex items-center justify-center gap-1.5 transition-colors">
          <span class="material-symbols-outlined text-[16px]">add</span>
          <span>Add Custom Category</span>
        </button>
      `;

      const rowsHtml = list.map((cat, idx) => {
        if (editingIndex === idx) {
          return `
            <div class="rounded-xl border border-primary/50 bg-indigo-50/30 p-2.5 space-y-2">
              <div class="flex items-center gap-2">
                <input id="fwEditCatEmoji" type="text" aria-label="Category emoji" maxlength="4" value="${esc(cat.emoji)}"
                  class="w-12 text-center rounded-lg border border-slate-300 bg-white py-1.5 text-base outline-none focus:border-primary" />
                <input id="fwEditCatName" type="text" aria-label="Category name" maxlength="40" value="${esc(cat.name)}"
                  class="flex-1 rounded-lg border border-slate-300 bg-white px-2.5 py-1.5 text-xs font-medium outline-none focus:border-primary" />
              </div>
              <div class="flex flex-wrap gap-1">${renderEmojiPills('fwEditCatEmoji')}</div>
              <div class="flex justify-end gap-2">
                <button type="button" data-cancel-edit class="px-2.5 py-1 rounded-lg text-xs font-semibold text-slate-600 hover:bg-slate-200/70">Cancel</button>
                <button type="button" data-save-edit="${idx}" class="px-2.5 py-1 rounded-lg text-xs font-bold bg-primary text-white">Save</button>
              </div>
            </div>
          `;
        }
        return `
          <div class="rounded-xl border border-slate-200 bg-white px-3 py-2 flex items-center justify-between gap-2">
            <div class="flex items-center gap-2.5 min-w-0 flex-1">
              <span class="text-lg leading-none shrink-0">${esc(cat.emoji)}</span>
              <span class="text-xs font-semibold text-slate-800 truncate">${esc(cat.name)}</span>
            </div>
            <div class="flex items-center gap-0.5 shrink-0">
              <button type="button" data-move-up="${idx}" ${idx === 0 ? 'disabled' : ''} title="Move up"
                class="p-1 rounded text-slate-400 hover:text-slate-700 disabled:opacity-25">
                <span class="material-symbols-outlined text-[16px]" aria-hidden="true">arrow_upward</span>
              </button>
              <button type="button" data-move-down="${idx}" ${idx === list.length - 1 ? 'disabled' : ''} title="Move down"
                class="p-1 rounded text-slate-400 hover:text-slate-700 disabled:opacity-25">
                <span class="material-symbols-outlined text-[16px]" aria-hidden="true">arrow_downward</span>
              </button>
              <button type="button" data-edit-idx="${idx}" title="Rename or change emoji"
                class="p-1 rounded text-slate-500 hover:text-primary hover:bg-indigo-50">
                <span class="material-symbols-outlined text-[16px]" aria-hidden="true">edit</span>
              </button>
              <button type="button" data-del-idx="${idx}" ${list.length <= 1 ? 'disabled' : ''} title="Delete category"
                class="p-1 rounded text-slate-400 hover:text-rose-600 hover:bg-rose-50 disabled:opacity-25">
                <span class="material-symbols-outlined text-[16px]" aria-hidden="true">delete</span>
              </button>
            </div>
          </div>
        `;
      }).join('');

      body.innerHTML = `${addFormHtml}<div class="space-y-2">${rowsHtml}</div>`;

      if (showAddForm) {
        document.getElementById('fwCancelAddBtn').addEventListener('click', () => {
          showAddForm = false;
          renderModal();
        });
        document.getElementById('fwConfirmAddBtn').addEventListener('click', () => {
          const emoji = (document.getElementById('fwNewCatEmoji').value || '🏷️').trim() || '🏷️';
          const name = (document.getElementById('fwNewCatName').value || '').replace(/[<>]/g, '').trim();
          if (!name) return;
          const store = loadStore();
          const key = type === 'income' ? 'income' : 'expense';
          if (!store[key].some(c => c.name.toLowerCase() === name.toLowerCase())) {
            store[key].push({ name, emoji });
            saveStore(store);
          }
          showAddForm = false;
          renderDisplay(activeConfig, name);
          renderModal();
        });
        document.getElementById('fwNewCatName').addEventListener('keydown', (e) => {
          if (e.key === 'Enter') {
            e.preventDefault();
            document.getElementById('fwConfirmAddBtn')?.click();
          }
        });
      } else {
        document.getElementById('fwOpenAddBtn').addEventListener('click', () => {
          showAddForm = true;
          editingIndex = null;
          renderModal();
        });
      }

      body.querySelectorAll('[data-edit-idx]').forEach(btn => {
        btn.addEventListener('click', () => {
          editingIndex = parseInt(btn.getAttribute('data-edit-idx'), 10);
          showAddForm = false;
          renderModal();
        });
      });

      body.querySelectorAll('[data-cancel-edit]').forEach(btn => {
        btn.addEventListener('click', () => {
          editingIndex = null;
          renderModal();
        });
      });

      body.querySelectorAll('[data-save-edit]').forEach(btn => {
        btn.addEventListener('click', () => {
          const idx = parseInt(btn.getAttribute('data-save-edit'), 10);
          const emoji = (document.getElementById('fwEditCatEmoji').value || '🏷️').trim() || '🏷️';
          const name = (document.getElementById('fwEditCatName').value || '').replace(/[<>]/g, '').trim();
          if (!name) return;
          const store = loadStore();
          const key = type === 'income' ? 'income' : 'expense';
          const oldName = store[key][idx].name;
          store[key][idx] = { name, emoji };
          saveStore(store);
          editingIndex = null;
          if (currentSelected === oldName) {
            renderDisplay(activeConfig, name);
          } else {
            renderDisplay(activeConfig, currentSelected);
          }
          renderModal();
        });
      });

      body.querySelectorAll('[data-del-idx]').forEach(btn => {
        btn.addEventListener('click', () => {
          const idx = parseInt(btn.getAttribute('data-del-idx'), 10);
          const store = loadStore();
          const key = type === 'income' ? 'income' : 'expense';
          if (store[key].length <= 1) return;
          const removed = store[key].splice(idx, 1)[0];
          saveStore(store);
          if (currentSelected === removed.name) {
            renderDisplay(activeConfig, store[key][0].name);
          }
          renderModal();
        });
      });

      body.querySelectorAll('[data-move-up]').forEach(btn => {
        btn.addEventListener('click', () => {
          const idx = parseInt(btn.getAttribute('data-move-up'), 10);
          if (idx <= 0) return;
          const store = loadStore();
          const key = type === 'income' ? 'income' : 'expense';
          const tmp = store[key][idx - 1];
          store[key][idx - 1] = store[key][idx];
          store[key][idx] = tmp;
          saveStore(store);
          renderModal();
        });
      });

      body.querySelectorAll('[data-move-down]').forEach(btn => {
        btn.addEventListener('click', () => {
          const idx = parseInt(btn.getAttribute('data-move-down'), 10);
          const store = loadStore();
          const key = type === 'income' ? 'income' : 'expense';
          if (idx >= store[key].length - 1) return;
          const tmp = store[key][idx + 1];
          store[key][idx + 1] = store[key][idx];
          store[key][idx] = tmp;
          saveStore(store);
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
    searchQuery = '';
    const modal = ensureModal();
    renderModal();
    modal.classList.remove('hidden');
    modal.classList.add('flex');
  }

  function close() {
    searchQuery = '';
    if (!modalEl) return;
    modalEl.classList.add('hidden');
    modalEl.classList.remove('flex');
  }

  global.FinWiseCategoryPicker = {
    getCategories,
    getCategoryNames,
    findCategory,
    renderDisplay,
    open,
    close
  };
})(window);
