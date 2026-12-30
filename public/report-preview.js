/**
 * AIO-238: Financial Report Preview Data & Rendering Engine
 * Computes filtered totals, category breakdown, and sanitized transaction rows
 * for a selected date range (startDate <= endDate).
 */
(function (root) {
  'use strict';

  const ISO_DATE_RE = /^\d{4}-\d{2}-\d{2}$/;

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
        if (!tx || typeof tx !== 'object') return false;
        const d = String(tx.date || tx.transaction_date || '').slice(0, 10);
        return ISO_DATE_RE.test(d) && d >= startDate && d <= endDate;
      })
      .map((tx) => {
        const type = tx.type === 'income' ? 'income' : 'expense';
        const amt = round2(tx.effectiveAmount != null ? tx.effectiveAmount : tx.amount);
        const rawAccount = tx.account_name || tx.accountName || tx.account || 'Cash';
        const cleanAccount = stripAccountTag(rawAccount) || 'Cash';
        return {
          id: String(tx.id || ''),
          date: String(tx.date || tx.transaction_date || '').slice(0, 10),
          description: stripAccountTag(tx.description || tx.title || 'Transaction') || 'Transaction',
          category: String(tx.category || (type === 'income' ? 'Income' : 'Other Expenses')),
          account: cleanAccount,
          type,
          amount: amt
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
    stripAccountTag,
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
