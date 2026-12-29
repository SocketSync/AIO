const {
  isPlainObject,
  enforceBodySize,
  enforceMethod,
  validateNonEmptyString,
  validateArrayField
} = require('./_validation');

const DISCLAIMER =
  'AI reconciliation clues are probabilistic estimates based on your FinWise records and may not be exact. Always verify against your official MAE / TNG / bank statement.';

function round2(value) {
  return Math.round((Number(value) || 0) * 100) / 100;
}

function approxEq(a, b, tolerance = 0.05) {
  return Math.abs(Number(a) - Number(b)) <= tolerance;
}

function detectDeterministicClues({
  accountName,
  ledgerBalance,
  actualBalance,
  currency = 'RM',
  recentTransactions = [],
  transfers = [],
  pendingReimbursements = []
}) {
  const discrepancy = round2(Number(actualBalance) - Number(ledgerBalance));
  const absDiff = Math.abs(discrepancy);
  const clues = [];

  if (absDiff < 0.01) {
    return {
      matched: true,
      discrepancy: 0,
      clues: [
        {
          confidence: 'high',
          category: 'balanced',
          title: 'Account balance matches FinWise',
          detail: `${accountName} matches your FinWise ledger balance (${currency} ${round2(ledgerBalance).toFixed(2)}).`
        }
      ]
    };
  }

  const acctLower = String(accountName || '').trim().toLowerCase();

  // 1. Check unsettled reimbursements matching the discrepancy
  for (const r of pendingReimbursements) {
    if (!r || typeof r !== 'object') continue;
    const pendingAmt = Number(r.pendingAmount ?? r.pending ?? 0);
    if (pendingAmt > 0 && approxEq(pendingAmt, absDiff)) {
      const label = String(r.title || r.transactionTitle || 'Shared bill').slice(0, 80);
      clues.push({
        confidence: 'high',
        category: 'reimbursement',
        title: discrepancy > 0
          ? `Possible unrecorded payback: ${label}`
          : `Check payback entry: ${label}`,
        detail: discrepancy > 0
          ? `Your real balance is higher by ${currency} ${absDiff.toFixed(2)}, matching the pending payback on "${label}". Someone may have already repaid you without it being logged.`
          : `Your real balance is lower by ${currency} ${absDiff.toFixed(2)}, matching "${label}". Verify if a payback was marked received before the transfer arrived.`
      });
    }
  }

  // 2. Check recent transactions on this account matching absDiff
  const seenPairs = new Map();
  for (const tx of recentTransactions) {
    if (!tx || typeof tx !== 'object') continue;
    const txAmt = Number(tx.amount || 0);
    const txTitle = String(tx.title || tx.description || 'Transaction').slice(0, 80);
    const txDate = String(tx.date || '').slice(0, 10);
    const txAcc = String(tx.accountName || tx.account_name || '').trim().toLowerCase();

    if (txAmt > 0 && approxEq(txAmt, absDiff) && (!txAcc || txAcc === acctLower)) {
      clues.push({
        confidence: 'medium',
        category: 'transaction_match',
        title: `Exact amount match: ${txTitle} (${txDate || 'recent'})`,
        detail: discrepancy < 0
          ? `An expense of ${currency} ${txAmt.toFixed(2)} matches the shortage — could it have been charged twice or missed once?`
          : `A recorded expense of ${currency} ${txAmt.toFixed(2)} matches the surplus — could it have been logged twice or refunded?`
      });
    }

    if (txAmt > 0 && txDate) {
      const pairKey = `${txDate}|${txTitle.toLowerCase()}|${txAmt.toFixed(2)}`;
      const count = (seenPairs.get(pairKey) || 0) + 1;
      seenPairs.set(pairKey, count);
      if (count === 2) {
        clues.push({
          confidence: 'medium',
          category: 'duplicate_entry',
          title: `Possible duplicate entry: ${txTitle}`,
          detail: `Two identical ${currency} ${txAmt.toFixed(2)} records appeared on ${txDate}. Verify against your statement.`
        });
      }
    }
  }

  // 3. Check internal transfers matching absDiff
  for (const tr of transfers) {
    if (!tr || typeof tr !== 'object') continue;
    const trAmt = Number(tr.amount || 0);
    const fromAcc = String(tr.fromAccount || tr.from_account || '').trim();
    const toAcc = String(tr.toAccount || tr.to_account || '').trim();
    const involvesAccount =
      !acctLower ||
      fromAcc.toLowerCase() === acctLower ||
      toAcc.toLowerCase() === acctLower;

    if (involvesAccount && trAmt > 0 && approxEq(trAmt, absDiff)) {
      clues.push({
        confidence: 'medium',
        category: 'transfer_match',
        title: `Check transfer: ${fromAcc || 'Account'} → ${toAcc || 'Account'}`,
        detail: `An internal transfer of ${currency} ${trAmt.toFixed(2)} matches your ${currency} ${absDiff.toFixed(2)} difference. Check if a transfer direction was flipped, duplicated, or skipped.`
      });
    }
  }

  // 4. General fallback hypothesis
  clues.push({
    confidence: 'low',
    category: 'general',
    title: discrepancy > 0 ? 'Possible unrecorded top-up or refund' : 'Possible unrecorded small expense or fee',
    detail: discrepancy > 0
      ? `Your real ${accountName} balance is ${currency} ${absDiff.toFixed(2)} higher than FinWise. Check for bank interest, cashback, refunds, or an unlogged incoming transfer.`
      : `Your real ${accountName} balance is ${currency} ${absDiff.toFixed(2)} lower than FinWise. Check for unlogged snacks, tolls, bank/FX fees, or auto-debits.`
  });

  return {
    matched: false,
    discrepancy,
    clues: clues.slice(0, 6)
  };
}

async function generateGeminiSummary({
  accountName,
  ledgerBalance,
  actualBalance,
  discrepancy,
  currency,
  clues,
  language
}) {
  const geminiKey = (process.env.GEMINI_API_KEY || '').trim();
  if (!geminiKey || geminiKey.includes('your-gemini') || geminiKey.length <= 20) {
    return null;
  }

  const langRule = language && String(language).toLowerCase().includes('zh')
    ? 'Reply in Simplified Chinese.'
    : 'Match the user context (concise English by default).';

  const prompt = `You are FinWise Reconciliation Assistant. ${langRule}
The user checked their "${accountName}" account:
- FinWise Ledger Balance: ${currency} ${round2(ledgerBalance).toFixed(2)}
- Actual App/Bank Balance: ${currency} ${round2(actualBalance).toFixed(2)}
- Difference (Actual - Ledger): ${discrepancy >= 0 ? '+' : '-'}${currency} ${Math.abs(discrepancy).toFixed(2)}

Top deterministic clues found:
${JSON.stringify(clues)}

Summarize the 2-3 most plausible causes in 2-4 crisp sentences. Clearly state this is a speculative guess based only on recorded entries and advise checking the official statement.`;

  const models = [
    'gemini-3.5-flash-lite',
    'gemini-3-flash-preview',
    'gemini-flash-lite-latest',
    'gemini-2.5-flash-lite'
  ];

  for (const modelName of models) {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 7000);
    try {
      const generationConfig = { temperature: 0.35, maxOutputTokens: 280 };
      const lower = modelName.toLowerCase();
      if (lower.startsWith('gemini-3') || lower === 'gemini-flash-lite-latest') {
        generationConfig.thinkingConfig = { thinkingLevel: 'MINIMAL' };
      } else if (lower.startsWith('gemini-2.5')) {
        generationConfig.thinkingConfig = { thinkingBudget: 0 };
      }

      const response = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/${modelName}:generateContent`,
        {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': geminiKey
          },
          signal: controller.signal,
          body: JSON.stringify({
            contents: [{ parts: [{ text: prompt }] }],
            generationConfig
          })
        }
      );

      if (response.ok) {
        const data = await response.json();
        const parts = Array.isArray(data?.candidates?.[0]?.content?.parts)
          ? data.candidates[0].content.parts
          : [];
        const text = parts
          .filter(p => p && !p.thought && typeof p.text === 'string')
          .map(p => p.text)
          .join('')
          .trim();
        if (text) return { text, model: modelName };
      }
    } catch (_) {
      // Fallback to next model
    } finally {
      clearTimeout(timer);
    }
  }
  return null;
}

const handler = async (req, res) => {
  if (!enforceMethod(req, res, ['POST'])) return;

  try {
    if (!isPlainObject(req.body)) {
      return res.status(400).json({
        success: false,
        code: 'INVALID_BODY',
        message: 'Request body must be a JSON object.'
      });
    }

    const sizeCheck = enforceBodySize(req.body, 128 * 1024);
    if (!sizeCheck.ok) {
      return res.status(sizeCheck.status).json({
        success: false,
        code: sizeCheck.code,
        message: sizeCheck.message
      });
    }

    const accCheck = validateNonEmptyString(req.body.accountName, 'accountName', {
      maxLen: 100
    });
    if (!accCheck.ok) {
      return res.status(400).json({
        success: false,
        code: 'INVALID_ACCOUNT_NAME',
        message: accCheck.message
      });
    }

    const ledgerBalance = Number(req.body.ledgerBalance);
    const actualBalance = Number(req.body.actualBalance);
    if (!Number.isFinite(ledgerBalance) || !Number.isFinite(actualBalance)) {
      return res.status(400).json({
        success: false,
        code: 'INVALID_BALANCE',
        message: 'Fields "ledgerBalance" and "actualBalance" must be valid finite numbers.'
      });
    }

    const txCheck = validateArrayField(req.body.recentTransactions, 'recentTransactions', {
      maxItems: 100
    });
    if (!txCheck.ok) {
      return res.status(400).json({
        success: false,
        code: 'INVALID_TRANSACTIONS',
        message: txCheck.message
      });
    }

    const trCheck = validateArrayField(req.body.transfers, 'transfers', {
      maxItems: 50
    });
    if (!trCheck.ok) {
      return res.status(400).json({
        success: false,
        code: 'INVALID_TRANSFERS',
        message: trCheck.message
      });
    }

    const prCheck = validateArrayField(req.body.pendingReimbursements, 'pendingReimbursements', {
      maxItems: 50
    });
    if (!prCheck.ok) {
      return res.status(400).json({
        success: false,
        code: 'INVALID_REIMBURSEMENTS',
        message: prCheck.message
      });
    }

    const currency = typeof req.body.currency === 'string' && req.body.currency.trim().length <= 10
      ? req.body.currency.trim()
      : 'RM';

    const analysis = detectDeterministicClues({
      accountName: accCheck.value,
      ledgerBalance,
      actualBalance,
      currency,
      recentTransactions: txCheck.value,
      transfers: trCheck.value,
      pendingReimbursements: prCheck.value
    });

    let aiSummary = null;
    let engine = 'deterministic-reconciler';
    if (!analysis.matched) {
      const llm = await generateGeminiSummary({
        accountName: accCheck.value,
        ledgerBalance,
        actualBalance,
        discrepancy: analysis.discrepancy,
        currency,
        clues: analysis.clues,
        language: req.body.language
      });
      if (llm) {
        aiSummary = llm.text;
        engine = llm.model;
      }
    }

    if (!aiSummary) {
      aiSummary = analysis.matched
        ? `${accCheck.value} is reconciled (${currency} ${round2(actualBalance).toFixed(2)}). No discrepancy detected.`
        : `Found a ${analysis.discrepancy >= 0 ? '+' : '-'}${currency} ${Math.abs(analysis.discrepancy).toFixed(2)} difference on ${accCheck.value}. Top clue: ${analysis.clues[0].title} — ${analysis.clues[0].detail}`;
    }

    return res.status(200).json({
      success: true,
      engine,
      accountName: accCheck.value,
      currency,
      ledgerBalance: round2(ledgerBalance),
      actualBalance: round2(actualBalance),
      discrepancy: analysis.discrepancy,
      matched: analysis.matched,
      summary: aiSummary,
      clues: analysis.clues,
      disclaimer: DISCLAIMER
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      code: 'SERVER_ERROR',
      message: error.message || 'Failed to analyze account reconciliation.'
    });
  }
};

handler.detectDeterministicClues = detectDeterministicClues;
handler.DISCLAIMER = DISCLAIMER;

module.exports = handler;
