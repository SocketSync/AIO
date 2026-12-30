/**
 * AIO-237: Reusable Report Date-Range Selector & Filter Engine
 * Supports presets (This Month, Last 30 Days, This Quarter, Year to Date) and Custom start/end dates
 * with strict validation (startDate <= endDate) and transaction filtering.
 * Compatible with both browser (window.FinWiseReportDateRange) and Node tests (module.exports).
 */
(function (root) {
  'use strict';

  const ISO_DATE_RE = /^\d{4}-\d{2}-\d{2}$/;

  const PRESETS = [
    { id: 'this_month', label: 'This Month' },
    { id: 'last_30_days', label: 'Last 30 Days' },
    { id: 'this_quarter', label: 'Quarter' },
    { id: 'ytd', label: 'Year to Date' },
    { id: 'custom', label: 'Custom' }
  ];

  function toIsoDate(date) {
    const d = date instanceof Date ? date : new Date(date);
    if (Number.isNaN(d.getTime())) return '';
    const y = d.getFullYear();
    const m = String(d.getMonth() + 1).padStart(2, '0');
    const day = String(d.getDate()).padStart(2, '0');
    return `${y}-${m}-${day}`;
  }

  function isValidIsoDate(value) {
    if (typeof value !== 'string' || !ISO_DATE_RE.test(value)) return false;
    const [y, m, d] = value.split('-').map(Number);
    const dt = new Date(Date.UTC(y, m - 1, d));
    return dt.getUTCFullYear() === y && (dt.getUTCMonth() + 1) === m && dt.getUTCDate() === d;
  }

  function resolvePresetRange(presetId, referenceDate) {
    const ref = referenceDate instanceof Date && !Number.isNaN(referenceDate.getTime())
      ? new Date(referenceDate.getFullYear(), referenceDate.getMonth(), referenceDate.getDate())
      : new Date();

    const year = ref.getFullYear();
    const month = ref.getMonth();

    switch (presetId) {
      case 'last_30_days': {
        const start = new Date(year, month, ref.getDate() - 29);
        return { preset: 'last_30_days', label: 'Last 30 Days', startDate: toIsoDate(start), endDate: toIsoDate(ref) };
      }
      case 'this_quarter': {
        const qStartMonth = Math.floor(month / 3) * 3;
        const start = new Date(year, qStartMonth, 1);
        const end = new Date(year, qStartMonth + 3, 0);
        return { preset: 'this_quarter', label: `Q${Math.floor(month / 3) + 1} ${year}`, startDate: toIsoDate(start), endDate: toIsoDate(end) };
      }
      case 'ytd': {
        const start = new Date(year, 0, 1);
        return { preset: 'ytd', label: `YTD ${year}`, startDate: toIsoDate(start), endDate: toIsoDate(ref) };
      }
      case 'this_month':
      default: {
        const start = new Date(year, month, 1);
        const end = new Date(year, month + 1, 0);
        return { preset: 'this_month', label: 'This Month', startDate: toIsoDate(start), endDate: toIsoDate(end) };
      }
    }
  }

  function validateDateRange(startDate, endDate) {
    if (!isValidIsoDate(startDate)) {
      return { valid: false, code: 'INVALID_START_DATE', message: 'Please select a valid start date (YYYY-MM-DD).' };
    }
    if (!isValidIsoDate(endDate)) {
      return { valid: false, code: 'INVALID_END_DATE', message: 'Please select a valid end date (YYYY-MM-DD).' };
    }
    if (startDate > endDate) {
      return { valid: false, code: 'START_AFTER_END', message: 'Start date must be on or before end date.' };
    }
    return { valid: true, startDate, endDate, message: '' };
  }

  function filterTransactionsByRange(transactions, range) {
    if (!Array.isArray(transactions)) return [];
    const check = validateDateRange(range && range.startDate, range && range.endDate);
    if (!check.valid) return [];
    return transactions.filter((tx) => {
      if (!tx || typeof tx !== 'object') return false;
      const d = String(tx.date || tx.transaction_date || '').slice(0, 10);
      if (!ISO_DATE_RE.test(d)) return false;
      return d >= check.startDate && d <= check.endDate;
    });
  }

  function formatRangeLabel(range) {
    if (!range || !range.startDate || !range.endDate) return 'Select Date Range';
    const fmt = (iso) => {
      const [y, m, d] = iso.split('-').map(Number);
      const dt = new Date(y, m - 1, d);
      return dt.toLocaleDateString('en-MY', { day: 'numeric', month: 'short', year: 'numeric' });
    };
    return `${fmt(range.startDate)} – ${fmt(range.endDate)}`;
  }

  function createState(initialPreset, referenceDate) {
    const initial = resolvePresetRange(initialPreset || 'this_month', referenceDate);
    return {
      preset: initial.preset,
      startDate: initial.startDate,
      endDate: initial.endDate,
      error: ''
    };
  }

  function mountSelector(container, options) {
    if (!container || typeof document === 'undefined') return null;
    const opts = options || {};
    const onChange = typeof opts.onChange === 'function' ? opts.onChange : function () {};
    const state = createState(opts.initialPreset || 'this_month', opts.referenceDate);

    if (opts.initialStartDate && opts.initialEndDate) {
      const v = validateDateRange(opts.initialStartDate, opts.initialEndDate);
      if (v.valid) {
        state.preset = opts.initialPreset || 'custom';
        state.startDate = v.startDate;
        state.endDate = v.endDate;
      }
    }

    function render() {
      const presetButtons = PRESETS.map((p) => {
        const active = state.preset === p.id;
        const cls = active
          ? 'px-2.5 py-1.5 rounded-xl text-[11px] font-bold bg-primary dark:bg-blue-600 text-white shadow-2xs transition-all cursor-pointer whitespace-nowrap'
          : 'px-2.5 py-1.5 rounded-xl text-[11px] font-semibold bg-surface-container-low dark:bg-slate-800 text-text-muted dark:text-slate-300 border border-slate-200/80 dark:border-slate-700 hover:text-text-primary dark:hover:text-white transition-all cursor-pointer whitespace-nowrap';
        return `<button type="button" data-range-preset="${p.id}" class="${cls}">${p.label}</button>`;
      }).join('');

      container.innerHTML = `
        <div class="space-y-2.5">
          <div class="flex flex-wrap items-center justify-between gap-2">
            <span class="text-[11px] font-bold uppercase tracking-wider text-text-muted dark:text-slate-400">Report Date Range</span>
            <span data-range-label class="text-[11px] font-semibold text-primary dark:text-blue-300">${formatRangeLabel(state)}</span>
          </div>
          <div class="flex flex-wrap items-center gap-1.5">${presetButtons}</div>
          <div class="grid grid-cols-1 sm:grid-cols-2 gap-2 pt-1">
            <label class="block min-w-0">
              <span class="text-[10px] font-semibold uppercase tracking-wide text-text-muted dark:text-slate-400 block mb-1">Start Date</span>
              <div class="min-w-0 overflow-hidden rounded-xl">
                <input type="date" data-range-start value="${state.startDate}" aria-label="Report start date"
                  class="w-full max-w-full min-w-0 box-border block appearance-none text-left h-10 rounded-xl border border-slate-200 dark:border-slate-700 bg-white dark:bg-slate-900 px-3 text-xs font-semibold text-text-primary dark:text-slate-100 outline-none focus:border-primary dark:focus:border-blue-500">
              </div>
            </label>
            <label class="block min-w-0">
              <span class="text-[10px] font-semibold uppercase tracking-wide text-text-muted dark:text-slate-400 block mb-1">End Date</span>
              <div class="min-w-0 overflow-hidden rounded-xl">
                <input type="date" data-range-end value="${state.endDate}" aria-label="Report end date"
                  class="w-full max-w-full min-w-0 box-border block appearance-none text-left h-10 rounded-xl border border-slate-200 dark:border-slate-700 bg-white dark:bg-slate-900 px-3 text-xs font-semibold text-text-primary dark:text-slate-100 outline-none focus:border-primary dark:focus:border-blue-500">
              </div>
            </label>
          </div>
          <div data-range-error class="${state.error ? '' : 'hidden'} rounded-xl bg-rose-50 dark:bg-rose-950/40 border border-rose-200 dark:border-rose-800/70 px-3 py-2 text-[11px] font-semibold text-rose-700 dark:text-rose-300">
            ${state.error}
          </div>
        </div>
      `;

      container.querySelectorAll('[data-range-preset]').forEach((btn) => {
        btn.addEventListener('click', () => {
          const preset = btn.getAttribute('data-range-preset');
          if (preset === 'custom') {
            state.preset = 'custom';
            render();
            return;
          }
          const resolved = resolvePresetRange(preset, opts.referenceDate);
          state.preset = resolved.preset;
          state.startDate = resolved.startDate;
          state.endDate = resolved.endDate;
          state.error = '';
          render();
          onChange({ ...state, valid: true });
        });
      });

      const startInput = container.querySelector('[data-range-start]');
      const endInput = container.querySelector('[data-range-end]');
      const handleCustomChange = () => {
        const nextStart = startInput ? startInput.value : state.startDate;
        const nextEnd = endInput ? endInput.value : state.endDate;
        state.preset = 'custom';
        state.startDate = nextStart;
        state.endDate = nextEnd;
        const check = validateDateRange(nextStart, nextEnd);
        state.error = check.valid ? '' : check.message;
        render();
        onChange({ ...state, valid: check.valid });
      };

      if (startInput) startInput.addEventListener('change', handleCustomChange);
      if (endInput) endInput.addEventListener('change', handleCustomChange);
    }

    render();
    onChange({ ...state, valid: true });

    return {
      getState: () => ({ ...state, valid: validateDateRange(state.startDate, state.endDate).valid }),
      setPreset: (presetId) => {
        const resolved = resolvePresetRange(presetId, opts.referenceDate);
        state.preset = resolved.preset;
        state.startDate = resolved.startDate;
        state.endDate = resolved.endDate;
        state.error = '';
        render();
        onChange({ ...state, valid: true });
      },
      setCustomRange: (startDate, endDate) => {
        const check = validateDateRange(startDate, endDate);
        state.preset = 'custom';
        state.startDate = startDate;
        state.endDate = endDate;
        state.error = check.valid ? '' : check.message;
        render();
        onChange({ ...state, valid: check.valid });
        return check;
      }
    };
  }

  const api = {
    PRESETS,
    toIsoDate,
    isValidIsoDate,
    resolvePresetRange,
    validateDateRange,
    filterTransactionsByRange,
    formatRangeLabel,
    createState,
    mountSelector
  };

  if (typeof module !== 'undefined' && module.exports) {
    module.exports = api;
  }
  if (root) {
    root.FinWiseReportDateRange = api;
  }
})(typeof window !== 'undefined' ? window : globalThis);
