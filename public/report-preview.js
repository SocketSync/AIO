/**
 * AIO-238: Financial Report Preview Data & Rendering Engine
 * Single source of truth for filtered totals, net split-bill expense amounts,
 * resolved category names, resolved saved accounts, and sanitized rows.
 */
(function (root) {
  'use strict';

  const ISO_DATE_RE = /^\d{4}-\d{2}-\d{2}$/;

  const ID_TO_CATEGORY_MAP = {
    food_dining: 'Food & Dining',
    transportation: 'Transportation',
    groceries: 'Groceries',
    shopping: 'Shopping',
    entertainment: 'Entertainment',
    bills_utilities: 'Bills & Utilities',
    health_wellness: 'Health & Wellness',
    education: 'Education & Self-Care',
    salary: 'Salary',
    freelance: 'Freelance',
    investments: 'Investments',
    other: 'Other Expenses'
  };

  function stripAccountTag(text) {
    return String(text || '').replace(/\n?\[\[fw_acc:.*?\]\]/g, '').trim();
  }

  function round2(n) {
    const v = Number(n);
    return Number.isFinite(v) ? Math.round(v * 100) / 100 : 0;
  }

  function formatMoney(v, curr) {
    const c = curr || 'RM';
    const num = Math.abs(round2(v));
    return `${v < 0 ? '-' : ''}${c} ${num.toLocaleString('en-MY', {
      minimumFractionDigits: 2,
      maximumFractionDigits: 2
    })}`;
  }

  function escapeHtml(str) {
    return String(str == null ? '' : str).replace(/[&<>"']/g, (m) => ({
      '&': '&amp;',
      '<': '&lt;',
      '>': '&gt;',
      '"': '&quot;',
      "'": '&#39;'
    })[m]);
  }

  function isLiquidCashTransaction(tx) {
    if (!tx || typeof tx !== 'object') return false;
    if (tx.is_investment === true || tx.source === 'investing') return false;
    const accType = String(tx.account_type || tx.accountType || '').toLowerCase().trim();
    if (/^(investment|investing|brokerage|stocks?|moomoo|portfolio)$/.test(accType)) return false;
    const accName = String(tx.account_name || tx.accountName || tx.account || '').toLowerCase().trim();
    if (/(moomoo|rakuten trade|ibkr|interactive brokers|investment portfolio)/.test(accName)) return false;
    return true;
  }

  function resolveCategory(tx, type) {
    const rawCat = String(tx && tx.category ? tx.category : '').trim();
    if (rawCat) {
      return ID_TO_CATEGORY_MAP[rawCat] || rawCat;
    }
    const catId = String(tx && (tx.category_id || tx.categoryId) ? (tx.category_id || tx.categoryId) : '').trim();
    if (catId && ID_TO_CATEGORY_MAP[catId]) {
      return ID_TO_CATEGORY_MAP[catId];
    }
    return type === 'income' ? 'Income' : 'Other Expenses';
  }

  function resolveAccount(tx) {
    if (root && root.FinWiseAccountPicker && typeof root.FinWiseAccountPicker.resolveTransactionAccount === 'function') {
      try {
        const resolved = root.FinWiseAccountPicker.resolveTransactionAccount(tx);
        if (resolved && resolved.name) {
          return stripAccountTag(resolved.name) || 'Cash';
        }
      } catch (_) {}
    }
    const rawAccount = (tx && (tx.account_name || tx.accountName || tx.account)) || 'Cash';
    return stripAccountTag(rawAccount) || 'Cash';
  }

  function resolveEffectiveAmount(tx, type) {
    const gross = round2(tx && tx.amount != null ? tx.amount : 0);
    if (type === 'income') {
      return { amount: gross, grossAmount: gross, isSplitAdjusted: false };
    }
    if (tx && tx.effectiveAmount != null && Number.isFinite(Number(tx.effectiveAmount))) {
      const eff = round2(tx.effectiveAmount);
      return { amount: eff, grossAmount: gross, isSplitAdjusted: gross > eff + 0.005 };
    }
    if (root && root.FinWiseSplitOffset && typeof root.FinWiseSplitOffset.getEffectiveExpenseAmount === 'function') {
      try {
        const eff = round2(root.FinWiseSplitOffset.getEffectiveExpenseAmount(tx));
        return { amount: eff, grossAmount: gross, isSplitAdjusted: gross > eff + 0.005 };
      } catch (_) {}
    }
    return { amount: gross, grossAmount: gross, isSplitAdjusted: false };
  }

  function computeReportPreviewModel(transactions, options) {
    const opts = options || {};
    const startDate = String(opts.startDate || '').slice(0, 10);
    const endDate = String(opts.endDate || '').slice(0, 10);
    const currency = String(opts.currency || 'RM');

    if (!ISO_DATE_RE.test(startDate) || !ISO_DATE_RE.test(endDate) || startDate > endDate) {
      return {
        valid: false,
        error: 'Start date must be on or before end date.',
        currency,
        startDate,
        endDate,
        totalIncome: 0,
        totalExpenses: 0,
        netCashflow: 0,
        savingsRate: 0,
        categoryBreakdown: [],
        rows: []
      };
    }

    const list = Array.isArray(transactions) ? transactions : [];
    const filtered = list
      .filter((tx) => {
        if (!isLiquidCashTransaction(tx)) return false;
        const d = String(tx.date || tx.transaction_date || '').slice(0, 10);
        return ISO_DATE_RE.test(d) && d >= startDate && d <= endDate;
      })
      .map((tx) => {
        const type = tx.type === 'income' ? 'income' : 'expense';
        const resolvedAmt = resolveEffectiveAmount(tx, type);
        return {
          id: String(tx.id || ''),
          date: String(tx.date || tx.transaction_date || '').slice(0, 10),
          description: stripAccountTag(tx.description || tx.title || 'Transaction') || 'Transaction',
          category: resolveCategory(tx, type),
          account: resolveAccount(tx),
          type,
          amount: resolvedAmt.amount,
          grossAmount: resolvedAmt.grossAmount,
          isSplitAdjusted: resolvedAmt.isSplitAdjusted
        };
      })
      .sort((a, b) => b.date.localeCompare(a.date));

    let totalIncome = 0;
    let totalExpenses = 0;
    const catTotals = {};

    for (const row of filtered) {
      if (row.type === 'income') {
        totalIncome = round2(totalIncome + row.amount);
      } else {
        totalExpenses = round2(totalExpenses + row.amount);
        catTotals[row.category] = round2((catTotals[row.category] || 0) + row.amount);
      }
    }

    const netCashflow = round2(totalIncome - totalExpenses);
    const savingsRate = totalIncome > 0
      ? Math.max(0, Math.round((netCashflow / totalIncome) * 100))
      : 0;

    const categoryBreakdown = Object.entries(catTotals)
      .sort((a, b) => b[1] - a[1])
      .map(([category, amount]) => ({
        category,
        amount: round2(amount),
        sharePct: totalExpenses > 0 ? Math.round((amount / totalExpenses) * 100) : 0
      }));

    return {
      valid: true,
      error: '',
      currency,
      startDate,
      endDate,
      totalIncome,
      totalExpenses,
      netCashflow,
      savingsRate,
      categoryBreakdown,
      rows: filtered
    };
  }

  function buildCsvFromModel(model) {
    if (!model || !model.valid || !Array.isArray(model.rows)) return '';
    const lines = ['Date,Description,Category,Account,Type,Amount'];
    for (const r of model.rows) {
      const desc = String(r.description || '').replace(/"/g, '""');
      const cat = String(r.category || '').replace(/"/g, '""');
      const acc = String(r.account || 'Cash').replace(/"/g, '""');
      lines.push(`"${r.date}","${desc}","${cat}","${acc}","${r.type}","${Number(r.amount || 0).toFixed(2)}"`);
    }
    return lines.join('\n') + '\n';
  }

  const api = {
    ID_TO_CATEGORY_MAP,
    stripAccountTag,
    isLiquidCashTransaction,
    resolveCategory,
    resolveAccount,
    resolveEffectiveAmount,
    formatMoney,
    escapeHtml,
    computeReportPreviewModel,
    buildCsvFromModel
  };

  if (typeof module !== 'undefined' && module.exports) {
    module.exports = api;
  }
  if (root) {
    root.FinWiseReportPreview = api;
  }
})(typeof window !== 'undefined' ? window : globalThis);
