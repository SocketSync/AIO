/**
 * FinWise Unified Hub — Cash Flow Forecast, Behavioral Diagnostics & Gemini AI Chat Engine
 * Single canonical implementation shared by the unified Goals & Insights Hub (summary.html).
 * Zero duplicated chart/diagnostic/chat logic.
 */
(function (global) {
  'use strict';

  let forecastHorizonMonths = 3;
  let lastForecastModel = null;
  let selectedForecastIndex = 5;
  let currentTopSpendCategory = 'Food & Dining';
  let currentSuggestedCap = 300;

  let insightsChatHistory = [];
  let lastInsightsQuery = '';
  let insightsAiInFlight = false;
  let insightsCooldownInterval = null;
  let insightsCooldownRemaining = 0;

  let stateProvider = {
    getTransactions: () => [],
    getGoals: () => [],
    getCurrency: () => localStorage.getItem('finwise_currency') || 'RM',
    getMonthlyBudget: () => parseFloat(localStorage.getItem('finwise_monthly_budget')) || 2500.0,
    getSelectedMonth: () => '',
    reloadData: async () => {},
    switchTab: () => {}
  };

  function money(v) {
    return Number(v || 0).toLocaleString('en-MY', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  }

  function escapeHtml(str) {
    return String(str == null ? '' : str).replace(/[&<>"']/g, m => ({
      '&': '&amp;',
      '<': '&lt;',
      '>': '&gt;',
      '"': '&quot;',
      "'": '&#39;'
    })[m]);
  }

  function stripAccountTag(text) {
    return String(text || '').replace(/\n?\[\[fw_acc:.*?\]\]/g, '').trim();
  }

  function getEffectiveAmount(t) {
    if (global.FinWiseSplitOffset && typeof global.FinWiseSplitOffset.getEffectiveExpenseAmount === 'function') {
      return global.FinWiseSplitOffset.getEffectiveExpenseAmount(t);
    }
    return Number(t && t.amount) || 0;
  }

  function monthKey(date) {
    return `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}`;
  }

  function formatShortMonth(date, withYear) {
    return date.toLocaleDateString('en-US', withYear ? { month: 'short', year: '2-digit' } : { month: 'short' });
  }

  function formatSignedCashFlow(value, currency) {
    const amount = Number(value);
    if (!Number.isFinite(amount)) return 'Unavailable';
    const sign = amount > 0 ? '+' : amount < 0 ? '-' : '';
    return `${sign}${currency} ${money(Math.abs(amount))}`;
  }

  function formatCompactCashFlow(value) {
    const amount = Math.abs(Number(value));
    if (amount >= 1000000000) return `${(amount / 1000000000).toFixed(1)}B`;
    if (amount >= 1000000) return `${(amount / 1000000).toFixed(1)}M`;
    if (amount >= 1000) return `${(amount / 1000).toFixed(1)}K`;
    return Math.round(amount).toLocaleString('en-MY');
  }

  function showHubToast(message) {
    if (global.FWFeedback && typeof global.FWFeedback.showToast === 'function') {
      global.FWFeedback.showToast({ message, type: 'success' });
      return;
    }
    const box = document.getElementById('hubToastBanner');
    const txt = document.getElementById('hubToastText');
    if (box && txt) {
      txt.textContent = message;
      box.classList.remove('hidden');
      clearTimeout(showHubToast._t);
      showHubToast._t = setTimeout(() => box.classList.add('hidden'), 3200);
    }
  }

  function isLiquidCashTransaction(t) {
    if (!t || typeof t !== 'object') return false;
    if (t.is_investment === true || t.source === 'investing') return false;
    const accType = String(t.account_type || t.accountType || '').toLowerCase().trim();
    if (/^(investment|investing|brokerage|stocks?|moomoo|portfolio)$/.test(accType)) return false;
    const accName = String(t.account_name || t.accountName || t.account || '').toLowerCase().trim();
    if (/(moomoo|rakuten trade|ibkr|interactive brokers|investment portfolio)/.test(accName)) return false;
    const catId = String(t.category_id || t.categoryId || '').toLowerCase().trim();
    const catName = String(t.category || '').toLowerCase().trim();
    if (catId === 'investments' || catName === 'investments' || catName === 'investments & returns') return false;
    return true;
  }

  function getLiquidTransactions() {
    return (stateProvider.getTransactions() || []).filter(isLiquidCashTransaction);
  }

  function getActiveExpenseScope() {
    const allTransactions = getLiquidTransactions();
    const selectedMonth = stateProvider.getSelectedMonth() || monthKey(new Date());
    const expenses = allTransactions.filter(t => t && t.type === 'expense');
    const monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

    const selectedMonthExpenses = expenses.filter(t => t.date && t.date.startsWith(selectedMonth));
    if (selectedMonthExpenses.length > 0) {
      const [yr, mo] = selectedMonth.split('-');
      const label = selectedMonth === monthKey(new Date())
        ? 'this month'
        : `in ${monthNames[Math.max(0, (parseInt(mo, 10) || 1) - 1)]} ${yr}`;
      return {
        periodKey: selectedMonth,
        periodLabel: label,
        expenses: selectedMonthExpenses,
        periodTotal: selectedMonthExpenses.reduce((s, t) => s + getEffectiveAmount(t), 0)
      };
    }

    const datedExpenses = expenses.filter(t => t.date && /^\d{4}-\d{2}/.test(t.date));
    if (datedExpenses.length > 0) {
      const latestMonth = datedExpenses.map(t => t.date.slice(0, 7)).sort().pop();
      const latestExpenses = datedExpenses.filter(t => t.date.startsWith(latestMonth));
      const [yr, mo] = latestMonth.split('-');
      return {
        periodKey: latestMonth,
        periodLabel: `in ${monthNames[Math.max(0, (parseInt(mo, 10) || 1) - 1)]} ${yr}`,
        expenses: latestExpenses,
        periodTotal: latestExpenses.reduce((s, t) => s + getEffectiveAmount(t), 0)
      };
    }

    return { periodKey: selectedMonth, periodLabel: 'this month', expenses: [], periodTotal: 0 };
  }

  // ==================== 1. CASH FLOW FORECAST ====================
  function computeForecastModel() {
    const allTransactions = getLiquidTransactions();
    const curr = stateProvider.getCurrency();
    const budget = stateProvider.getMonthlyBudget();
    const now = new Date();
    const stepSize = forecastHorizonMonths === 6 ? 2 : 1;
    const offsets = [-2 * stepSize, -1 * stepSize, 0, 1 * stepSize, 2 * stepSize, 3 * stepSize];
    const months = offsets.map(offset => new Date(now.getFullYear(), now.getMonth() + offset, 1));
    const rangeLabel = `${formatShortMonth(months[2], true)} – ${formatShortMonth(months[5], true)}`;

    const netBalances = [0, 0, 0];
    let hasData = false;

    if (allTransactions.length > 0) {
      for (let i = 0; i < 3; i++) {
        const mk = monthKey(months[i]);
        const subset = allTransactions.filter(t => t.date && t.date.startsWith(mk));
        if (subset.length > 0) hasData = true;
        const inc = subset.filter(t => t.type === 'income').reduce((s, t) => s + Number(t.amount || 0), 0);
        const exp = subset.filter(t => t.type === 'expense').reduce((s, t) => s + getEffectiveAmount(t), 0);
        netBalances[i] = inc - exp;
      }
    }

    let predictedSurplus = 640.0;
    let confidence = 'High Confidence';
    if (hasData) {
      const currentMonthSubset = allTransactions.filter(t => t.date && t.date.startsWith(monthKey(months[2])));
      const totalInc = allTransactions.filter(t => t.type === 'income').reduce((s, t) => s + Number(t.amount || 0), 0);
      const totalExp = allTransactions.filter(t => t.type === 'expense').reduce((s, t) => s + getEffectiveAmount(t), 0);
      const monthCount = Math.max(1, Math.min(3, new Set(allTransactions.map(t => String(t.date || '').slice(0, 7))).size));
      const recentNet = currentMonthSubset.length > 0 ? netBalances[2] : (totalInc - totalExp) / monthCount;
      predictedSurplus = Number.isFinite(recentNet) && recentNet !== 0 ? recentNet : Math.max(budget * 0.2, 640.0);
      confidence = predictedSurplus >= 0 ? 'High Confidence' : 'Monitor Spend';
    }

    const anchor = hasData ? netBalances[2] : 440.0;
    const baseSeries = hasData ? netBalances : [180.0, 310.0, 440.0];
    const targetEnd = hasData ? predictedSurplus : 640.0;
    const spreadBase = Math.max(90.0, Math.abs(targetEnd) * 0.14);
    const series = [];

    for (let i = 0; i < 3; i++) {
      const val = baseSeries[i];
      series.push({
        label: formatShortMonth(months[i], true),
        shortLabel: formatShortMonth(months[i], false),
        net: val,
        lower: val,
        upper: val,
        isActual: true
      });
    }
    for (let step = 1; step <= 3; step++) {
      const val = anchor + (targetEnd - anchor) * (step / 3);
      const spread = spreadBase * (0.45 + 0.25 * step);
      series.push({
        label: formatShortMonth(months[2 + step], true),
        shortLabel: formatShortMonth(months[2 + step], false),
        net: val,
        lower: val - spread,
        upper: val + spread,
        isActual: false
      });
    }

    return {
      curr,
      rangeLabel,
      monthNames: months.map(m => formatShortMonth(m, false)),
      predictedSurplus: targetEnd,
      confidence,
      hasData,
      series
    };
  }

  function showForecastTooltip(index) {
    const tip = document.getElementById('forecastFloatingTooltip');
    const wrap = document.getElementById('forecastSvgWrap');
    const nodeIds = ['nodeM2', 'nodeM1', 'nodeM0', 'nodeP1', 'nodeP2', 'nodeP3'];
    const node = document.getElementById(nodeIds[index]);
    if (!tip || !wrap || !node || !lastForecastModel || !lastForecastModel.series[index]) return;
    const pt = lastForecastModel.series[index];
    const ptSign = pt.net >= 0 ? '+' : '-';
    const modeLabel = pt.isActual ? 'Actual Surplus' : 'Projected';
    const wrapRect = wrap.getBoundingClientRect();
    const nodeRect = node.getBoundingClientRect();
    const leftPx = Math.min(wrapRect.width - 68, Math.max(68, (nodeRect.left - wrapRect.left) + nodeRect.width / 2));
    const topPx = Math.max(38, (nodeRect.top - wrapRect.top) - 8);
    tip.innerHTML = `<span class="text-slate-300">${escapeHtml(pt.label)} · ${modeLabel}</span> <span class="text-emerald-300 font-extrabold ml-1">${ptSign}${escapeHtml(lastForecastModel.curr)} ${money(Math.abs(pt.net))}</span>`;
    tip.style.left = `${leftPx}px`;
    tip.style.top = `${topPx}px`;
    tip.classList.remove('hidden');
  }

  function hideForecastTooltip() {
    const tip = document.getElementById('forecastFloatingTooltip');
    if (tip) tip.classList.add('hidden');
  }

  function renderForecastCard(model) {
    lastForecastModel = model;
    const rangeEl = document.getElementById('forecastDateRange');
    const surplusEl = document.getElementById('forecastSurplusValue');
    const confEl = document.getElementById('forecastConfidencePill');
    const labelsEl = document.getElementById('forecastMonthLabels');
    const pillTextEl = document.getElementById('chartEndPillText');
    const pillRectEl = document.getElementById('chartEndPillRect');
    const actualPathEl = document.getElementById('chartActualPath');
    const forecastPathEl = document.getElementById('chartForecastPath');
    const bandEl = document.getElementById('chartConfidenceBand');
    const readoutEl = document.getElementById('forecastSelectedReadout');
    const summaryEl = document.getElementById('forecastAccessibleSummary');
    const axisLabels = document.querySelectorAll('#forecastYAxisLabels text');
    const svgEl = document.getElementById('forecastSvgChart');

    if (rangeEl) rangeEl.textContent = model.rangeLabel;
    if (confEl) {
      confEl.textContent = model.confidence;
      confEl.className = model.predictedSurplus >= 0
        ? 'px-2.5 py-1 rounded-full bg-white dark:bg-slate-900 text-secondary dark:text-emerald-300 text-[10px] font-bold shadow-2xs shrink-0 whitespace-nowrap border border-secondary/15 dark:border-emerald-700/50'
        : 'px-2.5 py-1 rounded-full bg-white dark:bg-slate-900 text-alert-coral dark:text-rose-300 text-[10px] font-bold shadow-2xs shrink-0 whitespace-nowrap border border-alert-coral/20 dark:border-rose-700/50';
    }

    const pts = Array.isArray(model.series) ? model.series : [];
    if (pts.length !== 6) return;

    const formatSigned = value => formatSignedCashFlow(value, model.curr);
    const current = pts[2];
    const ending = pts[5];
    const summary = `Cash flow forecast from ${model.rangeLabel}. Current month: ${formatSigned(current.net)}. Forecast end: ${formatSigned(ending.net)}.`;
    if (summaryEl) summaryEl.textContent = summary;
    if (svgEl) svgEl.setAttribute('aria-label', summary);
    if (surplusEl) surplusEl.textContent = formatSigned(model.predictedSurplus);

    const chartWidth = 560;
    const rightPadding = 12;
    const xs = [88, 180, 272, 360, 448, 532];
    let minV = Infinity, maxV = -Infinity;
    for (const p of pts) {
      minV = Math.min(minV, p.lower);
      maxV = Math.max(maxV, p.upper);
    }
    if (Math.abs(maxV - minV) < 10) {
      minV -= 50;
      maxV += 50;
    } else {
      const pad = (maxV - minV) * 0.14;
      minV -= pad;
      maxV += pad;
    }
    axisLabels.forEach((label, index) => {
      const value = maxV - ((maxV - minV) / 3) * index;
      label.textContent = `${model.curr} ${value < 0 ? '-' : ''}${formatCompactCashFlow(value)}`;
    });
    const mapY = (v) => 152 - ((v - minV) / (maxV - minV)) * 116;

    const actualY = pts.slice(0, 3).map(p => mapY(p.net));
    if (actualPathEl) {
      actualPathEl.setAttribute('fill', 'none');
      actualPathEl.setAttribute('stroke-linecap', 'round');
      actualPathEl.setAttribute('stroke-linejoin', 'round');
      actualPathEl.setAttribute('d', `M ${xs[0]} ${actualY[0].toFixed(1)} L ${xs[1]} ${actualY[1].toFixed(1)} L ${xs[2]} ${actualY[2].toFixed(1)}`);
    }
    const forecastY = pts.slice(2).map(p => mapY(p.net));
    if (forecastPathEl) {
      forecastPathEl.setAttribute('fill', 'none');
      forecastPathEl.setAttribute('stroke-linecap', 'round');
      forecastPathEl.setAttribute('stroke-linejoin', 'round');
      forecastPathEl.setAttribute('d', `M ${xs[2]} ${forecastY[0].toFixed(1)} L ${xs[3]} ${forecastY[1].toFixed(1)} L ${xs[4]} ${forecastY[2].toFixed(1)} L ${xs[5]} ${forecastY[3].toFixed(1)}`);
    }
    if (bandEl) {
      const upperPts = [2, 3, 4, 5].map(i => `${xs[i]},${mapY(pts[i].upper).toFixed(1)}`);
      const lowerPts = [5, 4, 3, 2].map(i => `${xs[i]},${mapY(pts[i].lower).toFixed(1)}`);
      bandEl.setAttribute('points', [...upperPts, ...lowerPts].join(' '));
    }
    const nodeIds = ['nodeM2', 'nodeM1', 'nodeM0', 'nodeP1', 'nodeP2', 'nodeP3'];
    nodeIds.forEach((id, idx) => {
      const el = document.getElementById(id);
      if (!el) return;
      el.setAttribute('cx', String(xs[idx]));
      el.setAttribute('cy', mapY(pts[idx].net).toFixed(1));
      el.setAttribute('r', idx === selectedForecastIndex ? '7' : (idx === 2 || idx === 5 ? '6' : '5'));
    });

    if (labelsEl) {
      labelsEl.innerHTML = model.monthNames.map((name, idx) => {
        const isSel = idx === selectedForecastIndex;
        const baseCls = idx === 2
          ? 'text-[10px] font-bold text-primary dark:text-blue-300 truncate rounded py-1 cursor-pointer'
          : idx > 2
            ? 'text-[10px] font-bold text-secondary dark:text-emerald-300 truncate rounded py-1 cursor-pointer'
            : 'text-[10px] text-text-muted dark:text-slate-400 truncate rounded py-1 cursor-pointer';
        const selCls = isSel ? ' bg-primary/10 dark:bg-blue-950/60 ring-1 ring-primary/30 dark:ring-blue-500/40' : '';
        return `<button type="button" onclick="FinWiseHubInsights.selectForecastMonth(${idx}, true)" class="${baseCls}${selCls}">${escapeHtml(name)}</button>`;
      }).join('');
    }

    if (readoutEl && pts[selectedForecastIndex]) {
      const pt = pts[selectedForecastIndex];
      const modeLabel = pt.isActual ? 'Actual Surplus' : 'Projected';
      readoutEl.innerHTML = `<span class="font-semibold text-text-muted dark:text-slate-300">${escapeHtml(pt.label)} (${modeLabel})</span><span class="font-bold ${pt.isActual ? 'text-primary dark:text-blue-300' : 'text-secondary dark:text-emerald-300'}">${escapeHtml(formatSigned(pt.net))}</span>`;
    }

    const sign = model.predictedSurplus > 0 ? '+' : model.predictedSurplus < 0 ? '-' : '';
    const shortPill = `${sign}${model.curr} ${formatCompactCashFlow(model.predictedSurplus)}`;
    if (pillTextEl && pillRectEl) {
      pillTextEl.textContent = shortPill;
      const w = Math.min(168, Math.max(76, shortPill.length * 7.5 + 22));
      const lastPointX = xs[xs.length - 1];
      const pillX = Math.max(8, Math.min(lastPointX - w / 2, chartWidth - rightPadding - w));
      pillRectEl.setAttribute('x', String(Math.round(pillX)));
      pillRectEl.setAttribute('width', String(Math.round(w)));
      pillTextEl.setAttribute('x', String(Math.round(pillX + w / 2)));
    }
  }

  function setForecastHorizon(horizon) {
    forecastHorizonMonths = horizon === 6 ? 6 : 3;
    const btn3 = document.getElementById('horizonBtn3M');
    const btn6 = document.getElementById('horizonBtn6M');
    const sub = document.getElementById('forecastHorizonSubtitle');
    if (btn3) {
      btn3.className = forecastHorizonMonths === 3
        ? 'px-2 py-0.5 rounded-full bg-primary dark:bg-blue-600 text-white shadow-2xs transition-all cursor-pointer'
        : 'px-2 py-0.5 rounded-full text-text-muted dark:text-slate-400 hover:text-text-primary dark:hover:text-white transition-all cursor-pointer';
    }
    if (btn6) {
      btn6.className = forecastHorizonMonths === 6
        ? 'px-2 py-0.5 rounded-full bg-primary dark:bg-blue-600 text-white shadow-2xs transition-all cursor-pointer'
        : 'px-2 py-0.5 rounded-full text-text-muted dark:text-slate-400 hover:text-text-primary dark:hover:text-white transition-all cursor-pointer';
    }
    if (sub) sub.textContent = `${forecastHorizonMonths}-Month dynamic trajectory model`;
    hideForecastTooltip();
    renderForecastCard(computeForecastModel());
  }

  function selectForecastMonth(index, showTip) {
    if (!lastForecastModel || !Array.isArray(lastForecastModel.series)) return;
    selectedForecastIndex = Math.max(0, Math.min(lastForecastModel.series.length - 1, index));
    renderForecastCard(lastForecastModel);
    if (showTip) showForecastTooltip(selectedForecastIndex);
  }

  // ==================== 2. BEHAVIORAL DIAGNOSTICS ====================
  function renderDiagnosticCards() {
    const allTransactions = getLiquidTransactions();
    const savingsGoals = stateProvider.getGoals() || [];
    const curr = stateProvider.getCurrency();
    const scope = getActiveExpenseScope();
    const activeExpenseSet = scope.expenses;
    const totalIncome = allTransactions.filter(t => t.type === 'income').reduce((s, t) => s + Number(t.amount || 0), 0);
    const totalExpense = allTransactions.filter(t => t.type === 'expense').reduce((s, t) => s + getEffectiveAmount(t), 0);
    const netBalance = totalIncome - totalExpense;
    const scopedExpenseTotal = scope.periodTotal;

    const catTotals = {};
    for (const tx of activeExpenseSet) {
      const cat = tx.category || 'Other Expenses';
      catTotals[cat] = (catTotals[cat] || 0) + getEffectiveAmount(tx);
    }
    const sortedCats = Object.entries(catTotals).sort((a, b) => b[1] - a[1]);

    const habitBadgeEl = document.getElementById('habitBadge');
    const habitDescEl = document.getElementById('habitDescription');
    const habitFooterEl = document.getElementById('habitFooterLabel');
    const habitBtnEl = document.getElementById('habitActionBtn');

    if (sortedCats.length > 0) {
      const [topCat, topAmt] = sortedCats[0];
      currentTopSpendCategory = topCat;
      currentSuggestedCap = Math.max(50, Math.round((topAmt * 0.85) / 10) * 10);
      const sharePct = scopedExpenseTotal > 0 ? Math.round((topAmt / scopedExpenseTotal) * 100) : 100;
      if (habitBadgeEl) {
        habitBadgeEl.textContent = `${sharePct}% of Spend`;
        habitBadgeEl.className = 'px-2.5 py-0.5 rounded-full bg-alert-coral-subtle dark:bg-rose-950/60 text-alert-coral dark:text-rose-300 text-[10px] font-bold shrink-0 whitespace-nowrap';
      }
      if (habitDescEl) {
        habitDescEl.textContent = `${topCat} is your top spending category ${scope.periodLabel} (${curr} ${money(topAmt)}). Setting a ${curr} ${money(currentSuggestedCap)} cap helps keep monthly outflow controlled.`;
      }
      if (habitFooterEl) habitFooterEl.textContent = `Top Category · ${topCat}`;
    } else {
      currentTopSpendCategory = 'Discretionary';
      currentSuggestedCap = Math.max(100, Math.round((stateProvider.getMonthlyBudget() * 0.25) / 10) * 10);
      if (habitBadgeEl) {
        habitBadgeEl.textContent = 'Healthy Start';
        habitBadgeEl.className = 'px-2.5 py-0.5 rounded-full bg-growth-mint-subtle dark:bg-emerald-950/60 text-secondary dark:text-emerald-300 text-[10px] font-bold shrink-0 whitespace-nowrap';
      }
      if (habitDescEl) {
        habitDescEl.textContent = `No expenses recorded yet ${scope.periodLabel}. Set a proactive ${curr} ${money(currentSuggestedCap)} discretionary cap to protect your ${curr} ${money(netBalance)} balance.`;
      }
      if (habitFooterEl) habitFooterEl.textContent = 'Proactive Spending Guard';
    }

    const capStorageKey = `finwise_category_cap_${currentTopSpendCategory.toLowerCase().replace(/[^a-z0-9]/g, '_')}`;
    const capActive = Boolean(localStorage.getItem(capStorageKey));
    if (habitBtnEl) {
      if (capActive) {
        habitBtnEl.textContent = '✓ Cap Applied';
        habitBtnEl.className = 'px-3 py-1.5 rounded-lg bg-secondary dark:bg-emerald-600 text-white text-xs font-bold transition-colors shrink-0 whitespace-nowrap cursor-pointer';
      } else {
        habitBtnEl.textContent = 'Set Category Cap';
        habitBtnEl.className = 'px-3 py-1.5 rounded-lg bg-primary dark:bg-blue-600 text-white text-xs font-bold hover:bg-primary-container dark:hover:bg-blue-500 transition-colors shrink-0 whitespace-nowrap active:scale-95 cursor-pointer';
      }
    }

    const recurringTx = activeExpenseSet.find(t =>
      /(?:wifi|broadband|internet|electric|water|utility|netflix|spotify|phone|subscription|bill|rent|insurance)/i.test(`${t.description} ${t.category}`)
    );
    const recBadgeEl = document.getElementById('recurringBadge');
    const recDescEl = document.getElementById('recurringDescription');
    const recAmtEl = document.getElementById('recurringAmount');
    if (recurringTx) {
      if (recBadgeEl) recBadgeEl.textContent = 'Detected';
      if (recDescEl) {
        recDescEl.textContent = `Recurring expense "${stripAccountTag(recurringTx.description)}" (${curr} ${money(recurringTx.amount)}) detected ${scope.periodLabel}. Available balance (${curr} ${money(netBalance)}) covers it.`;
      }
      if (recAmtEl) recAmtEl.textContent = `${curr} ${money(recurringTx.amount)}`;
    } else {
      if (recBadgeEl) recBadgeEl.textContent = netBalance >= 0 ? 'Healthy' : 'Low Buffer';
      if (recDescEl) {
        recDescEl.textContent = `Available balance is ${curr} ${money(netBalance)} with ${curr} ${money(scopedExpenseTotal)} spent ${scope.periodLabel}. No overdue recurring bills detected.`;
      }
      if (recAmtEl) recAmtEl.textContent = `${curr} ${money(netBalance)}`;
    }

    const activeGoal = savingsGoals.find(g => (Number(g.current_saved_amount) || 0) < (Number(g.target_amount) || 0)) || savingsGoals[0];
    const optBadgeEl = document.getElementById('optimizationBadge');
    const optDescEl = document.getElementById('optimizationDescription');
    const optGoalNameEl = document.getElementById('optimizationGoalName');
    const optProgLabelEl = document.getElementById('optimizationProgressLabel');
    const optProgBarEl = document.getElementById('optimizationProgressBar');
    const optTrackEl = document.getElementById('optimizationProgressTrack');
    const optNoGoalCta = document.getElementById('optimizationNoGoalCta');

    if (activeGoal) {
      const saved = Number(activeGoal.current_saved_amount) || 0;
      const target = Math.max(1, Number(activeGoal.target_amount) || 1);
      const pct = Math.min(100, Math.round((saved / target) * 100));
      if (optBadgeEl) optBadgeEl.textContent = `${pct}% Funded`;
      if (optDescEl) {
        optDescEl.textContent = `Your active goal "${activeGoal.goal_name}" has ${curr} ${money(Math.max(0, target - saved))} remaining to reach its ${curr} ${money(target)} target.`;
      }
      if (optGoalNameEl) optGoalNameEl.textContent = `Goal Progress · ${activeGoal.goal_name}`;
      if (optProgLabelEl) optProgLabelEl.textContent = `${pct}% · ${curr} ${Math.round(saved).toLocaleString('en-MY')} / ${curr} ${Math.round(target).toLocaleString('en-MY')}`;
      if (optProgBarEl) optProgBarEl.style.width = `${Math.max(4, pct)}%`;
      if (optTrackEl) optTrackEl.classList.remove('hidden');
      if (optNoGoalCta) optNoGoalCta.classList.add('hidden');
    } else {
      if (optBadgeEl) optBadgeEl.textContent = '0 Goals';
      if (optDescEl) optDescEl.textContent = 'No active savings goal yet. Create one in Budget & Goals to track real-time savings velocity.';
      if (optGoalNameEl) optGoalNameEl.textContent = 'No active savings goal yet';
      if (optProgLabelEl) optProgLabelEl.textContent = '0% · 0 Active';
      if (optProgBarEl) optProgBarEl.style.width = '0%';
      if (optTrackEl) optTrackEl.classList.add('hidden');
      if (optNoGoalCta) optNoGoalCta.classList.remove('hidden');
    }
  }

  function applyCategoryCap() {
    const curr = stateProvider.getCurrency();
    const capStorageKey = `finwise_category_cap_${currentTopSpendCategory.toLowerCase().replace(/[^a-z0-9]/g, '_')}`;
    if (localStorage.getItem(capStorageKey)) {
      localStorage.removeItem(capStorageKey);
      showHubToast(`${currentTopSpendCategory} spending cap removed.`);
    } else {
      localStorage.setItem(capStorageKey, String(currentSuggestedCap));
      showHubToast(`✓ ${curr} ${money(currentSuggestedCap)} cap applied for ${currentTopSpendCategory}!`);
    }
    if (global.FinWiseNotifications && typeof global.FinWiseNotifications.refreshBadge === 'function') {
      global.FinWiseNotifications.refreshBadge();
    }
    renderDiagnosticCards();
  }

  async function refreshDiagnostics() {
    const icon = document.getElementById('diagnosticRefreshIcon');
    const lbl = document.getElementById('diagnosticUpdatedLabel');
    if (icon) icon.classList.add('animate-spin');
    try {
      await stateProvider.reloadData();
    } finally {
      setTimeout(() => {
        if (icon) icon.classList.remove('animate-spin');
        if (lbl) lbl.textContent = 'Updated just now';
        showHubToast('Insights refreshed with live account data.');
      }, 240);
    }
  }

  // ==================== 3. GEMINI AI CHAT (FULL-HEIGHT TAB) ====================
  function getCurrentDateMYT() {
    try {
      const parts = new Intl.DateTimeFormat('en-CA', {
        timeZone: 'Asia/Kuala_Lumpur',
        year: 'numeric',
        month: '2-digit',
        day: '2-digit'
      }).formatToParts(new Date());
      const map = {};
      parts.forEach(p => { map[p.type] = p.value; });
      if (map.year && map.month && map.day) return `${map.year}-${map.month}-${map.day}`;
    } catch (_) {}
    return new Date().toISOString().slice(0, 10);
  }

  function buildLiveFinancialContext() {
    const allTransactions = getLiquidTransactions();
    const savingsGoals = stateProvider.getGoals() || [];
    const curr = stateProvider.getCurrency();
    const budget = stateProvider.getMonthlyBudget();
    const scope = getActiveExpenseScope();
    const totalIncome = allTransactions.filter(t => t.type === 'income').reduce((s, t) => s + Number(t.amount || 0), 0);
    const totalExpense = allTransactions.filter(t => t.type === 'expense').reduce((s, t) => s + getEffectiveAmount(t), 0);
    const availableBalance = totalIncome - totalExpense;
    const spentThisMonth = scope.periodTotal;
    const remainingBudget = Math.max(0, budget - spentThisMonth);

    const catTotals = {};
    for (const tx of scope.expenses) {
      const cat = tx.category || 'Other Expenses';
      catTotals[cat] = (catTotals[cat] || 0) + getEffectiveAmount(tx);
    }

    const categoryBreakdown = Object.entries(catTotals)
      .sort((a, b) => b[1] - a[1])
      .map(([category, amount]) => {
        const capKey = `finwise_category_cap_${category.toLowerCase().replace(/[^a-z0-9]/g, '_')}`;
        const capVal = Number(localStorage.getItem(capKey));
        return {
          category,
          amount: Number(amount.toFixed(2)),
          ...(Number.isFinite(capVal) && capVal > 0 ? { cap: capVal } : {})
        };
      });

    const normalizedAll = (global.FinWiseAccountPicker && typeof global.FinWiseAccountPicker.normalizeTransactions === 'function')
      ? global.FinWiseAccountPicker.normalizeTransactions(allTransactions)
      : allTransactions;

    const recentTransactions = normalizedAll.slice(0, 8).map(t => ({
      date: String(t.date || '').slice(0, 10),
      description: stripAccountTag(t.description || t.title || 'Transaction').slice(0, 60),
      category: String(t.category || 'General'),
      account: String(t.account_name || t.accountName || 'Cash'),
      amount: Number(t.amount || 0),
      type: t.type === 'income' ? 'income' : 'expense'
    }));

    const accountBalances = (global.FinWiseAccountPicker && typeof global.FinWiseAccountPicker.computeAccountBalances === 'function')
      ? Object.values(global.FinWiseAccountPicker.computeAccountBalances(normalizedAll)).map(b => ({
          account: b.account_name,
          type: b.account_type,
          balance: Number(b.balance.toFixed(2)),
          count: b.count
        }))
      : [];

    return {
      currency: curr,
      currentDateMYT: getCurrentDateMYT(),
      availableBalance: Number(availableBalance.toFixed(2)),
      monthlyBudget: Number(budget.toFixed(2)),
      spentThisMonth: Number(spentThisMonth.toFixed(2)),
      remainingBudget: Number(remainingBudget.toFixed(2)),
      periodLabel: scope.periodLabel,
      categoryBreakdown,
      accountBalances,
      savingsGoals: savingsGoals.map(g => ({
        name: String(g.goal_name || 'Savings Goal'),
        saved: Number(g.current_saved_amount || 0),
        target: Number(g.target_amount || 0)
      })),
      recentTransactions
    };
  }

  function formatAiMarkdownSafe(rawText) {
    const escaped = escapeHtml(String(rawText || '').trim());
    const lines = escaped.split(/\r?\n/);
    const htmlParts = [];
    let inList = false;

    for (const rawLine of lines) {
      const line = rawLine.trim();
      const bulletMatch = line.match(/^[-*•]\s+(.+)$/);
      if (bulletMatch) {
        if (!inList) {
          htmlParts.push('<ul class="list-disc pl-4 space-y-1 my-1">');
          inList = true;
        }
        const formatted = bulletMatch[1].replace(/\*\*(.+?)\*\*/g, '<strong class="font-bold text-slate-900 dark:text-white">$1</strong>');
        htmlParts.push(`<li>${formatted}</li>`);
      } else {
        if (inList) {
          htmlParts.push('</ul>');
          inList = false;
        }
        if (line) {
          const formatted = line.replace(/\*\*(.+?)\*\*/g, '<strong class="font-bold text-slate-900 dark:text-white">$1</strong>');
          htmlParts.push(`<p class="leading-relaxed">${formatted}</p>`);
        }
      }
    }
    if (inList) htmlParts.push('</ul>');
    return htmlParts.join('');
  }

  function renderChatThread() {
    const list = document.getElementById('hubChatMessages');
    const emptyEl = document.getElementById('hubChatEmptyState');
    const clearBtn = document.getElementById('hubChatClearBtn');
    if (!list) return;

    const hasMsgs = insightsChatHistory.length > 0;
    if (emptyEl) emptyEl.classList.toggle('hidden', hasMsgs);
    if (clearBtn) clearBtn.classList.toggle('hidden', !hasMsgs);

    list.innerHTML = insightsChatHistory.map(msg => {
      if (msg.role === 'user') {
        return `
          <div class="flex justify-end">
            <div class="max-w-[85%] rounded-2xl rounded-br-sm bg-primary dark:bg-blue-600 text-white px-3.5 py-2 text-xs leading-relaxed shadow-2xs break-words">
              ${escapeHtml(msg.text)}
            </div>
          </div>
        `;
      }
      return `
        <div class="flex items-start gap-2">
          <div class="w-6 h-6 rounded-full bg-primary/10 dark:bg-blue-500/20 text-primary dark:text-blue-300 flex items-center justify-center shrink-0 mt-0.5">
            <span class="material-symbols-outlined text-[14px]">auto_awesome</span>
          </div>
          <div class="max-w-[88%] rounded-2xl rounded-bl-sm bg-slate-50 dark:bg-[#0F172A] border border-slate-200/80 dark:border-slate-700/80 px-3.5 py-2 text-xs text-slate-800 dark:text-slate-100 space-y-1 break-words">
            ${formatAiMarkdownSafe(msg.text)}
          </div>
        </div>
      `;
    }).join('');
    if (list.parentElement) list.parentElement.scrollTop = list.parentElement.scrollHeight;
    list.scrollTop = list.scrollHeight;
  }

  function clearCooldown() {
    if (insightsCooldownInterval) {
      clearInterval(insightsCooldownInterval);
      insightsCooldownInterval = null;
    }
    insightsCooldownRemaining = 0;
    const retryBtn = document.getElementById('hubChatRetryBtn');
    const submitBtn = document.getElementById('hubChatSubmitBtn');
    if (retryBtn) {
      retryBtn.disabled = false;
      retryBtn.textContent = 'Retry';
      retryBtn.classList.remove('opacity-50', 'cursor-not-allowed');
    }
    if (submitBtn && !insightsAiInFlight) {
      submitBtn.disabled = false;
      submitBtn.classList.remove('opacity-50');
    }
  }

  function setLoading(isLoading) {
    insightsAiInFlight = isLoading;
    const input = document.getElementById('hubChatInput');
    const submitBtn = document.getElementById('hubChatSubmitBtn');
    const loadRow = document.getElementById('hubChatLoadingRow');
    const badge = document.getElementById('hubChatEngineBadge');
    if (input) input.disabled = isLoading;
    if (submitBtn) {
      submitBtn.disabled = isLoading;
      submitBtn.classList.toggle('opacity-50', isLoading);
    }
    if (loadRow) loadRow.classList.toggle('hidden', !isLoading);
    if (isLoading && badge) badge.textContent = 'Thinking...';
  }

  function renderError(message) {
    clearCooldown();
    setLoading(false);
    const errRow = document.getElementById('hubChatErrorRow');
    const errText = document.getElementById('hubChatErrorText');
    const badge = document.getElementById('hubChatEngineBadge');
    if (errRow) errRow.classList.remove('hidden');
    if (errText) errText.textContent = message;
    if (badge) badge.textContent = 'Retry Needed';
  }

  function startCooldown(seconds) {
    clearCooldown();
    insightsCooldownRemaining = Math.max(5, Math.min(60, parseInt(seconds, 10) || 15));
    const errRow = document.getElementById('hubChatErrorRow');
    const errText = document.getElementById('hubChatErrorText');
    const retryBtn = document.getElementById('hubChatRetryBtn');
    const submitBtn = document.getElementById('hubChatSubmitBtn');
    const badge = document.getElementById('hubChatEngineBadge');
    if (errRow) errRow.classList.remove('hidden');
    if (badge) badge.textContent = 'Cooling Down';

    const tick = () => {
      if (errText) {
        errText.textContent = insightsCooldownRemaining > 0
          ? `Gemini AI rate limit (429). Ready in ${insightsCooldownRemaining}s...`
          : 'Cooldown complete — tap Retry to send.';
      }
      if (retryBtn) {
        retryBtn.disabled = insightsCooldownRemaining > 0;
        retryBtn.textContent = insightsCooldownRemaining > 0 ? `Wait ${insightsCooldownRemaining}s` : 'Retry';
      }
      if (submitBtn) submitBtn.disabled = insightsCooldownRemaining > 0;
      if (insightsCooldownRemaining <= 0) {
        clearCooldown();
        return;
      }
      insightsCooldownRemaining -= 1;
    };
    tick();
    insightsCooldownInterval = setInterval(tick, 1000);
  }

  function getAiChatEndpoint() {
    const proto = global.location.protocol;
    const host = global.location.hostname;
    if (proto === 'file:' || ((host === 'localhost' || host === '127.0.0.1') && global.location.port !== '3000')) {
      return 'https://www.finwise-app.xyz/api/ai-chat';
    }
    return '/api/ai-chat';
  }

  async function askAi(query, options) {
    options = options || {};
    if (insightsAiInFlight) return;
    const cleanQuery = String(query || '').trim();
    if (!cleanQuery) return;

    lastInsightsQuery = cleanQuery;
    const errRow = document.getElementById('hubChatErrorRow');
    const badge = document.getElementById('hubChatEngineBadge');
    if (errRow) errRow.classList.add('hidden');

    if (!options.skipAppendUser) {
      insightsChatHistory.push({ role: 'user', text: cleanQuery });
      if (insightsChatHistory.length > 10) insightsChatHistory = insightsChatHistory.slice(-10);
    }
    renderChatThread();
    setLoading(true);

    const endpoint = getAiChatEndpoint();
    const controller = new AbortController();
    const timeoutId = setTimeout(() => controller.abort(), 30000);

    try {
      const res = await fetch(endpoint, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        signal: controller.signal,
        body: JSON.stringify({
          messages: insightsChatHistory.slice(-10).map(m => ({ role: m.role, text: m.text })),
          financialContext: buildLiveFinancialContext()
        })
      });
      const rawText = await res.text();
      let data = null;
      try { data = rawText ? JSON.parse(rawText) : null; } catch (_) {}

      if (res.ok && data && data.reply) {
        clearCooldown();
        insightsChatHistory.push({ role: 'model', text: data.reply });
        if (insightsChatHistory.length > 10) insightsChatHistory = insightsChatHistory.slice(-10);
        setLoading(false);
        if (badge) {
          const m = String(data.model || '').toLowerCase();
          badge.textContent = m.includes('flash-lite') ? 'Gemini Flash-Lite' : (m.includes('flash') ? 'Gemini Flash' : 'Powered by Gemini');
        }
        renderChatThread();
        return;
      }

      if (res.status === 429 || (data && data.code === 'RATE_LIMITED')) {
        setLoading(false);
        startCooldown((data && data.retryAfterSeconds) || 15);
        return;
      }

      const hint = (data && data.message)
        ? `HTTP ${res.status} · ${data.message}`
        : `HTTP ${res.status} ${res.statusText || 'Error'} · Unable to get AI reply.`;
      renderError(hint);
    } catch (err) {
      const isTimeout = err && err.name === 'AbortError';
      renderError(isTimeout ? 'Timeout (30s) · Please tap Retry.' : `Network error calling ${endpoint}.`);
    } finally {
      clearTimeout(timeoutId);
    }
  }

  function handleChatSubmit(event) {
    event.preventDefault();
    const input = document.getElementById('hubChatInput');
    const query = (input ? input.value : '').trim();
    if (!query) return;
    if (input) input.value = '';
    askAi(query);
  }

  function sendQuickPrompt(text) {
    const input = document.getElementById('hubChatInput');
    if (input) input.value = '';
    askAi(text);
  }

  function retryLastQuery() {
    if (!lastInsightsQuery || insightsAiInFlight) return;
    const lastMsg = insightsChatHistory[insightsChatHistory.length - 1];
    const alreadyAppended = lastMsg && lastMsg.role === 'user' && lastMsg.text === lastInsightsQuery;
    askAi(lastInsightsQuery, { skipAppendUser: alreadyAppended });
  }

  function clearChat() {
    clearCooldown();
    insightsChatHistory = [];
    lastInsightsQuery = '';
    const errRow = document.getElementById('hubChatErrorRow');
    const loadRow = document.getElementById('hubChatLoadingRow');
    if (errRow) errRow.classList.add('hidden');
    if (loadRow) loadRow.classList.add('hidden');
    renderChatThread();
  }

  // ==================== 4. AI MONTHLY FINANCIAL SUMMARY (AIO-230) ====================
  let lastMonthlySummarySig = '';
  let monthlySummaryInFlight = false;

  function getMonthlySummaryEndpoint() {
    const proto = global.location.protocol;
    const host = global.location.hostname;
    if (proto === 'file:' || ((host === 'localhost' || host === '127.0.0.1') && global.location.port !== '3000')) {
      return 'https://www.finwise-app.xyz/api/ai-monthly-summary';
    }
    return '/api/ai-monthly-summary';
  }

  async function refreshMonthlySummary(forceRefresh) {
    const card = document.getElementById('aiMonthlySummaryCard');
    if (!card || monthlySummaryInFlight) return;

    const curr = stateProvider.getCurrency();
    const budget = stateProvider.getMonthlyBudget();
    const monthStr = stateProvider.getSelectedMonth() || monthKey(new Date());
    const allTx = stateProvider.getTransactions() || [];
    const monthTx = allTx.filter(t => t && t.date && String(t.date).startsWith(monthStr));

    const totalIncome = monthTx.filter(t => t.type === 'income').reduce((s, t) => s + Number(t.amount || 0), 0);
    const expenseRows = monthTx.filter(t => t.type === 'expense');
    const totalExpenses = expenseRows.reduce((s, t) => s + getEffectiveAmount(t), 0);
    const netSavings = totalIncome - totalExpenses;

    const catMap = {};
    for (const tx of expenseRows) {
      const cat = tx.category || 'Other Expenses';
      catMap[cat] = (catMap[cat] || 0) + getEffectiveAmount(tx);
    }
    const topEntry = Object.entries(catMap).sort((a, b) => b[1] - a[1])[0] || null;

    const incEl = document.getElementById('monthlyAiIncome');
    const expEl = document.getElementById('monthlyAiExpense');
    const netEl = document.getElementById('monthlyAiNet');
    const topEl = document.getElementById('monthlyAiTopCat');
    const topPillEl = document.getElementById('monthlyAiTopCatPill');
    const metaEl = document.getElementById('monthlyAiMeta');
    const loadEl = document.getElementById('monthlyAiLoading');
    const emptyEl = document.getElementById('monthlyAiEmpty');
    const errEl = document.getElementById('monthlyAiError');
    const errTextEl = document.getElementById('monthlyAiErrorText');
    const bodyEl = document.getElementById('monthlyAiBody');
    const headEl = document.getElementById('monthlyAiHeadline');
    const textEl = document.getElementById('monthlyAiNarrative');
    const tipEl = document.getElementById('monthlyAiTip');
    const iconEl = document.getElementById('monthlyAiRefreshIcon');

    if (incEl) incEl.textContent = `+${curr} ${money(totalIncome)}`;
    if (expEl) expEl.textContent = `-${curr} ${money(totalExpenses)}`;
    if (netEl) netEl.textContent = `${netSavings < 0 ? '-' : ''}${curr} ${money(Math.abs(netSavings))}`;
    if (topEl) topEl.textContent = topEntry ? topEntry[0] : '—';
    if (topPillEl) topPillEl.classList.toggle('hidden', !topEntry);

    if (monthTx.length === 0) {
      if (loadEl) loadEl.classList.add('hidden');
      if (errEl) errEl.classList.add('hidden');
      if (bodyEl) bodyEl.classList.add('hidden');
      if (emptyEl) emptyEl.classList.remove('hidden');
      if (metaEl) metaEl.textContent = `${monthStr} · Empty month`;
      lastMonthlySummarySig = `${monthStr}|empty`;
      return;
    }

    const sig = `${monthStr}|${totalIncome.toFixed(2)}|${totalExpenses.toFixed(2)}|${monthTx.length}|${budget}`;
    if (!forceRefresh && sig === lastMonthlySummarySig) return;
    lastMonthlySummarySig = sig;

    if (emptyEl) emptyEl.classList.add('hidden');
    if (errEl) errEl.classList.add('hidden');
    if (bodyEl) bodyEl.classList.add('hidden');
    if (loadEl) loadEl.classList.remove('hidden');
    if (iconEl) iconEl.classList.add('animate-spin');
    monthlySummaryInFlight = true;

    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 22000);
    try {
      const res = await fetch(getMonthlySummaryEndpoint(), {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        signal: controller.signal,
        body: JSON.stringify({
          month: monthStr,
          currency: curr,
          monthlyBudget: budget,
          forceRefresh: Boolean(forceRefresh),
          transactions: monthTx.slice(0, 200).map(t => ({
            type: t.type === 'income' ? 'income' : 'expense',
            amount: Number(t.amount || 0),
            effectiveAmount: t.type === 'expense' ? getEffectiveAmount(t) : Number(t.amount || 0),
            category: String(t.category || 'Other Expenses'),
            date: String(t.date || '').slice(0, 10)
          }))
        })
      });
      const data = await res.json().catch(() => null);
      if (!res.ok || !data || !data.success || !data.narrative) {
        throw new Error((data && data.message) || `HTTP ${res.status}`);
      }
      if (headEl) headEl.textContent = data.narrative.headline || 'Monthly Financial Summary';
      if (textEl) textEl.textContent = data.narrative.summary || '';
      if (tipEl) {
        tipEl.textContent = data.narrative.actionTip ? `Tip: ${data.narrative.actionTip}` : '';
        tipEl.classList.toggle('hidden', !data.narrative.actionTip);
      }
      if (metaEl) {
        metaEl.textContent = data.degraded
          ? `${monthStr} · Smart Offline Summary`
          : `${monthStr} · ${data.engine || 'Gemini Flash-Lite'}`;
      }
      if (bodyEl) bodyEl.classList.remove('hidden');
    } catch (err) {
      if (errTextEl) {
        const msg = err && err.name === 'AbortError'
          ? 'Monthly summary timed out. Tap Retry.'
          : `Unable to load AI monthly summary (${err && err.message ? err.message : 'network error'}).`;
        errTextEl.textContent = msg;
      }
      if (errEl) errEl.classList.remove('hidden');
    } finally {
      clearTimeout(timer);
      monthlySummaryInFlight = false;
      if (loadEl) loadEl.classList.add('hidden');
      if (iconEl) iconEl.classList.remove('animate-spin');
    }
  }

  function configure(provider) {
    stateProvider = { ...stateProvider, ...(provider || {}) };
  }

  function renderAll() {
    renderForecastCard(computeForecastModel());
    renderDiagnosticCards();
    renderChatThread();
    refreshMonthlySummary(false);
  }

  global.FinWiseHubInsights = {
    configure,
    renderAll,
    refreshMonthlySummary,
    setForecastHorizon,
    selectForecastMonth,
    showForecastTooltip,
    hideForecastTooltip,
    applyCategoryCap,
    refreshDiagnostics,
    handleChatSubmit,
    sendQuickPrompt,
    retryLastQuery,
    clearChat
  };
})(window);
