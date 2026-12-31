const crypto = require('crypto');
const { reviewAiResponse } = require('./_ai-safety');
const {
  isPlainObject,
  enforceBodySize,
  enforceMethod,
  enforceVerifiedRateLimit,
  validateArrayField
} = require('./_validation');
const { createSlidingWindowLimiter } = require('./lib/abuse-guard');

const insightsAuthLimiter = createSlidingWindowLimiter({ maxRequests: 15, windowMs: 60 * 1000 });
const insightsAnonLimiter = createSlidingWindowLimiter({ maxRequests: 8, windowMs: 60 * 1000 });

const insightCache = new Map();
const INSIGHT_CACHE_TTL_MS = 15 * 60 * 1000;
const INSIGHT_CACHE_MAX = 100;

function getCachedInsight(key) {
  const entry = insightCache.get(key);
  if (!entry) return null;
  if (Date.now() - entry.ts > INSIGHT_CACHE_TTL_MS) {
    insightCache.delete(key);
    return null;
  }
  return entry.value;
}

function setCachedInsight(key, value) {
  if (insightCache.size >= INSIGHT_CACHE_MAX) {
    const oldestKey = insightCache.keys().next().value;
    if (oldestKey !== undefined) insightCache.delete(oldestKey);
  }
  insightCache.set(key, { value, ts: Date.now() });
}

function getOrdinalDay(dateStr) {
  if (!dateStr) return 'recently';
  const parts = String(dateStr).slice(0, 10).split('-');
  if (parts.length !== 3) return dateStr;
  const day = parseInt(parts[2], 10);
  if (!Number.isFinite(day)) return dateStr;
  if (day > 3 && day < 21) return `${day}th`;
  switch (day % 10) {
    case 1: return `${day}st`;
    case 2: return `${day}nd`;
    case 3: return `${day}rd`;
    default: return `${day}th`;
  }
}

const ITEM_TOPIC_GROUPS = [
  { key: 'shoes', label: 'shoes', budgetCategory: 'Clothing', keywords: ['shoe', 'shoes', 'sneaker', 'sneakers', 'footwear', 'boots', 'sandal', 'trainers', 'running'] },
  { key: 'clothing', label: 'clothing items', budgetCategory: 'Clothing', keywords: ['shirt', 't-shirt', 'pants', 'jeans', 'jacket', 'hoodie', 'dress', 'socks', 'uniqlo', 'apparel'] },
  { key: 'coffee', label: 'coffee/drinks', budgetCategory: 'Food & Dining', keywords: ['coffee', 'latte', 'americano', 'espresso', 'cappuccino', 'macchiato', 'boba', 'matcha', 'tea', 'starbucks', 'zus'] },
  { key: 'snacks', label: 'snacks & treats', budgetCategory: 'Food & Dining', keywords: ['croissant', 'cake', 'pastry', 'donut', 'ice cream', 'chocolate', 'snack', 'bistro'] },
  { key: 'electronics', label: 'electronics accessories', budgetCategory: 'Shopping', keywords: ['cable', 'charger', 'earbuds', 'mouse', 'keyboard', 'battery', 'batteries', 'usb', 'lamp'] },
  { key: 'groceries', label: 'grocery essentials', budgetCategory: 'Groceries', keywords: ['milk', 'bread', 'eggs', 'banana', 'toothpaste', 'sourdough'] }
];

function detectTopicForItem(itemName, categoryName) {
  const lower = `${itemName || ''} ${categoryName || ''}`.toLowerCase();
  for (const group of ITEM_TOPIC_GROUPS) {
    if (group.keywords.some(kw => lower.includes(kw))) {
      return group;
    }
  }
  return null;
}

function buildDeterministicInsight(recentTransactions = [], currentReceipt = null, currency = 'RM') {
  const now = new Date();
  const cutoffMs = now.getTime() - 14 * 86400000;

  const combined = Array.isArray(recentTransactions) ? [...recentTransactions] : [];
  if (currentReceipt && (currentReceipt.merchant || (Array.isArray(currentReceipt.receipt_items) && currentReceipt.receipt_items.length > 0))) {
    combined.unshift({
      id: 'current_scan',
      description: currentReceipt.merchant || currentReceipt.description || 'Recent Purchase',
      category: currentReceipt.category || 'Shopping',
      date: currentReceipt.date || now.toISOString().slice(0, 10),
      amount: Number(currentReceipt.amount || 0),
      type: 'expense',
      receipt_items: Array.isArray(currentReceipt.receipt_items) ? currentReceipt.receipt_items : []
    });
  }

  // Filter to expenses within the last 14 days
  const last14Days = combined.filter(tx => {
    if (!tx || tx.type === 'income') return false;
    const dStr = String(tx.date || tx.transaction_date || '').slice(0, 10);
    if (!dStr) return false;
    const ts = new Date(dStr + 'T12:00:00Z').getTime();
    return Number.isFinite(ts) && ts >= cutoffMs;
  });

  // Collect all itemized records with transaction dates
  const topicOccurrences = {};
  const categoryOccurrences = {};

  for (const tx of last14Days) {
    const dateStr = String(tx.date || tx.transaction_date || '').slice(0, 10);
    const items = Array.isArray(tx.receipt_items) ? tx.receipt_items : [];

    if (items.length > 0) {
      for (const item of items) {
        if (!item || !item.item_name) continue;
        const topic = detectTopicForItem(item.item_name, item.category || tx.category);
        if (topic) {
          if (!topicOccurrences[topic.key]) {
            topicOccurrences[topic.key] = { group: topic, entries: [] };
          }
          topicOccurrences[topic.key].entries.push({
            date: dateStr,
            itemName: item.item_name,
            price: Number(item.price || 0) * (parseInt(item.quantity, 10) || 1),
            category: item.category || topic.budgetCategory
          });
        }

        const subCat = String(item.category || tx.category || '').trim();
        if (subCat) {
          if (!categoryOccurrences[subCat]) categoryOccurrences[subCat] = [];
          categoryOccurrences[subCat].push({ date: dateStr, itemName: item.item_name, price: Number(item.price || 0) });
        }
      }
    } else {
      const topic = detectTopicForItem(tx.merchant || tx.description || tx.title, tx.category);
      if (topic) {
        if (!topicOccurrences[topic.key]) {
          topicOccurrences[topic.key] = { group: topic, entries: [] };
        }
        topicOccurrences[topic.key].entries.push({
          date: dateStr,
          itemName: tx.description || tx.title || topic.label,
          price: Number(tx.amount || 0),
          category: topic.budgetCategory
        });
      }
    }
  }

  // Prioritize strong duplicate detections (e.g., shoes, clothing, coffee, snacks)
  const rankedTopics = Object.values(topicOccurrences)
    .filter(bucket => {
      const uniqueDates = new Set(bucket.entries.map(e => e.date));
      return bucket.entries.length >= 2 && (uniqueDates.size >= 2 || bucket.entries.length >= 2);
    })
    .sort((a, b) => {
      // Prioritize Clothing/Shoes or higher spend
      const scoreA = (a.group.key === 'shoes' ? 500 : 0) + a.entries.reduce((s, e) => s + e.price, 0);
      const scoreB = (b.group.key === 'shoes' ? 500 : 0) + b.entries.reduce((s, e) => s + e.price, 0);
      return scoreB - scoreA;
    });

  if (rankedTopics.length > 0) {
    const top = rankedTopics[0];
    const sortedEntries = [...top.entries].sort((a, b) => a.date.localeCompare(b.date));
    const uniqueDates = [...new Set(sortedEntries.map(e => e.date))];
    const totalSpend = sortedEntries.reduce((s, e) => s + (Number(e.price) || 0), 0);
    const ordinalList = uniqueDates.slice(-3).map(d => `the ${getOrdinalDay(d)}`);
    const formattedDates = ordinalList.length === 2
      ? `${ordinalList[0]} and ${ordinalList[1]}`
      : ordinalList.length > 2
        ? `${ordinalList.slice(0, -1).join(', ')}, and ${ordinalList[ordinalList.length - 1]}`
        : `${ordinalList[0]} (${sortedEntries.length}x)`;

    const insight = `✨ FinWise noticed: You bought ${top.group.label} on ${formattedDates} of this month! Treating yourself is great, but keep an eye on your '${top.group.budgetCategory}' budget (${currency} ${totalSpend.toFixed(2)} spent) to avoid overspending this month~`;

    return {
      duplicateDetected: true,
      repeatedTopic: top.group.label,
      repeatedCategory: top.group.budgetCategory,
      occurrences: sortedEntries,
      insight
    };
  }

  // Fallback check: repeated sub-category in receipt_items across >= 2 receipts
  const repeatedCat = Object.entries(categoryOccurrences)
    .filter(([, list]) => new Set(list.map(x => x.date)).size >= 2)
    .sort((a, b) => b[1].length - a[1].length)[0];

  if (repeatedCat) {
    const [catName, list] = repeatedCat;
    const dates = [...new Set(list.map(x => x.date))].sort().slice(-2);
    const insight = `✨ FinWise noticed: You had ${list.length} '${catName}' item purchases on the ${getOrdinalDay(dates[0])} and the ${getOrdinalDay(dates[1])} within 14 days. Batching these trips could help keep your budget on track~`;
    return {
      duplicateDetected: true,
      repeatedTopic: catName.toLowerCase(),
      repeatedCategory: catName,
      occurrences: list,
      insight
    };
  }

  return {
    duplicateDetected: false,
    repeatedTopic: null,
    repeatedCategory: null,
    occurrences: [],
    insight: "✨ FinWise noticed: Your itemized receipt purchases over the last 14 days look well-balanced with no repetitive impulse buys. Keep up the mindful spending!"
  };
}

/**
 * AIO-121: Serverless API endpoint (`POST /api/ai-purchase-insights`) that analyzes
 * recent transactions and receipt line items via Gemini to generate personalized spending insights.
 */
module.exports = async (req, res) => {
  if (!enforceMethod(req, res, ['POST'])) return;

  try {
    if (req.body !== undefined && req.body !== null && !isPlainObject(req.body)) {
      return res.status(400).json({
        success: false,
        code: 'INVALID_BODY',
        message: 'Request body must be a JSON object.'
      });
    }

    const body = req.body || {};
    const sizeCheck = enforceBodySize(body, 256 * 1024);
    if (!sizeCheck.ok) {
      return res.status(sizeCheck.status).json({
        success: false,
        code: sizeCheck.code,
        message: sizeCheck.message
      });
    }

    const txCheck = validateArrayField(body.recentTransactions, 'recentTransactions', {
      maxItems: 200
    });
    if (!txCheck.ok) {
      return res.status(400).json({
        success: false,
        code: 'INVALID_TRANSACTIONS',
        message: txCheck.message
      });
    }

    if (body.currentReceipt !== undefined && body.currentReceipt !== null && !isPlainObject(body.currentReceipt)) {
      return res.status(400).json({
        success: false,
        code: 'INVALID_RECEIPT',
        message: 'Field "currentReceipt" must be an object or null.'
      });
    }

    if (body.currency !== undefined && (typeof body.currency !== 'string' || body.currency.trim().length > 10)) {
      return res.status(400).json({
        success: false,
        code: 'INVALID_CURRENCY',
        message: 'Field "currency" must be a string of at most 10 characters.'
      });
    }

    if (!(await enforceVerifiedRateLimit(req, res, {
      authLimiter: insightsAuthLimiter,
      anonLimiter: insightsAnonLimiter,
      endpointName: 'ai-purchase-insights',
    }))) return;

    const { recentTransactions = [], currentReceipt = null, currency = 'RM' } = body;
    const deterministic = buildDeterministicInsight(recentTransactions, currentReceipt, currency);

    const geminiKey = (process.env.GEMINI_API_KEY || '').trim();
    const hasValidKey = geminiKey && !geminiKey.includes('your-gemini') && geminiKey.length > 20;
    const openaiKey = (process.env.OPENAI_API_KEY || '').trim();
    const hasValidOpenAiKey = openaiKey && !openaiKey.includes('your-openai') && openaiKey.length > 20;

    // Collect compact 14-day receipt summary for LLM prompt if AI is configured
    const now = Date.now();
    const last14Summary = (Array.isArray(recentTransactions) ? recentTransactions : [])
      .filter(tx => {
        if (!tx || tx.type === 'income') return false;
        const dStr = String(tx.date || '').slice(0, 10);
        const ts = new Date(dStr + 'T12:00:00Z').getTime();
        return Number.isFinite(ts) && ts >= now - 14 * 86400000;
      })
      .slice(0, 15)
      .map(tx => ({
        date: String(tx.date || '').slice(0, 10),
        merchant: String(tx.merchant || tx.description || tx.title || '').replace(/\n?\[\[fw_acc:.*?\]\]/g, '').trim().slice(0, 60),
        category: String(tx.category || '').slice(0, 32),
        amount: Number(tx.amount) || 0,
        items: (Array.isArray(tx.receipt_items) ? tx.receipt_items : [])
          .slice(0, 8)
          .map(it => ({
            n: String(it.item_name || it.name || '').replace(/\n?\[\[fw_acc:.*?\]\]/g, '').trim().slice(0, 50),
            p: Number(it.price) || 0,
            q: parseInt(it.quantity, 10) || 1
          }))
      }));

    const hasAnyItemizedData = last14Summary.some(t => t.items.length > 0) ||
      (currentReceipt && Array.isArray(currentReceipt.receipt_items) && currentReceipt.receipt_items.length > 0);

    if ((hasValidKey || hasValidOpenAiKey) &&
        (hasAnyItemizedData || last14Summary.length >= 3)) {
      const compactReceipt = currentReceipt
        ? {
            merchant: String(currentReceipt.merchant || '').slice(0, 60),
            category: String(currentReceipt.category || '').slice(0, 32),
            date: String(currentReceipt.date || '').slice(0, 10),
            items: (Array.isArray(currentReceipt.receipt_items) ? currentReceipt.receipt_items : [])
              .slice(0, 8)
              .map(it => ({
                n: String(it.item_name || it.name || '').slice(0, 50),
                p: Number(it.price) || 0,
                q: parseInt(it.quantity, 10) || 1
              }))
          }
        : null;

      const cacheKey = crypto
        .createHash('sha256')
        .update(JSON.stringify({ currency, last14Summary, compactReceipt }))
        .digest('hex');
      const cached = getCachedInsight(cacheKey);
      if (cached) {
        return res.status(200).json({ ...cached, cached: true });
      }

      const prompt = `You are FinWise, a warm, friendly personal finance assistant.
Analyze the user's purchases from the last 14 days, including transaction amounts, categories, merchants, and dates.
Look for repeated merchants, spending patterns, or a practical opportunity to save. Give one specific, actionable insight.
Start with "✨ FinWise noticed:" and keep it to 1-2 sentences (currency: ${currency}).

Last 14 days purchases: ${JSON.stringify(last14Summary)}
Today's receipt, if provided: ${JSON.stringify(compactReceipt)}

Respond with plain text only.`;

      if (hasValidKey) {
        const geminiModels = [
          'gemini-3.5-flash-lite',
          'gemini-3-flash-preview',
          'gemini-flash-lite-latest',
          'gemini-2.5-flash-lite'
        ];
        for (const modelName of geminiModels) {
          try {
            const controller = new AbortController();
            const timeout = setTimeout(() => controller.abort(), 7000);
            const endpoint = `https://generativelanguage.googleapis.com/v1beta/models/${modelName}:generateContent`;
            const generationConfig = { temperature: 0.35, maxOutputTokens: 240 };
            const lowerModel = modelName.toLowerCase();
            if (
              lowerModel.startsWith('gemini-3.5') ||
              lowerModel.startsWith('gemini-3-') ||
              lowerModel.startsWith('gemini-3.1') ||
              lowerModel === 'gemini-flash-lite-latest'
            ) {
              generationConfig.thinkingConfig = { thinkingLevel: 'MINIMAL' };
            } else if (lowerModel.startsWith('gemini-2.5')) {
              generationConfig.thinkingConfig = { thinkingBudget: 0 };
            }

            let geminiRes;
            try {
              geminiRes = await fetch(endpoint, {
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
              });
            } finally {
              clearTimeout(timeout);
            }

            if (geminiRes.ok) {
              const data = await geminiRes.json();
              const parts = Array.isArray(data?.candidates?.[0]?.content?.parts)
                ? data.candidates[0].content.parts
                : [];
              let llmText = parts
                .filter((p) => p && !p.thought && typeof p.text === 'string')
                .map((p) => p.text)
                .join('')
                .trim();
              if (!llmText && typeof parts[0]?.text === 'string') {
                llmText = parts[0].text.trim();
              }
              if (llmText) {
                const candidateInsight = llmText.startsWith('✨') ? llmText : `✨ FinWise noticed: ${llmText}`;
                const safetyReview = reviewAiResponse(candidateInsight, {
                  context: { recentTransactions: last14Summary, currentReceipt: compactReceipt }
                });
                const responsePayload = {
                  success: true,
                  engine: 'gemini-insights',
                  ...deterministic,
                  insight: safetyReview.reviewedText,
                  safetyReview: {
                    safe: safetyReview.safe,
                    severity: safetyReview.severity,
                    flagCount: safetyReview.flagCount,
                    flags: safetyReview.flags,
                    disclaimer: safetyReview.disclaimer
                  }
                };
                setCachedInsight(cacheKey, responsePayload);
                return res.status(200).json(responsePayload);
              }
            } else if (geminiRes.status === 403 || geminiRes.status === 429) {
              console.warn(`Gemini insight rate/quota limit (${geminiRes.status}) on ${modelName}`);
              break;
            }
          } catch (e) {
            console.warn(`Gemini purchase insight fallback (${modelName}):`, e.message);
          }
        }
      }

      if (hasValidOpenAiKey) {
        try {
          const controller = new AbortController();
          const timeout = setTimeout(() => controller.abort(), 7000);
          let openAiRes;
          try {
            openAiRes = await fetch('https://api.openai.com/v1/chat/completions', {
              method: 'POST',
              headers: {
                'Content-Type': 'application/json',
                'Authorization': `Bearer ${openaiKey}`
              },
              signal: controller.signal,
              body: JSON.stringify({
                model: 'gpt-4o-mini',
                messages: [{ role: 'user', content: prompt }],
                temperature: 0.3,
                max_tokens: 140
              })
            });
          } finally {
            clearTimeout(timeout);
          }

          if (openAiRes.ok) {
            const openAiData = await openAiRes.json();
            const llmText = (openAiData?.choices?.[0]?.message?.content || '').trim();
            if (llmText) {
              const candidateInsight = llmText.startsWith('✨') ? llmText : `✨ FinWise noticed: ${llmText}`;
              const safetyReview = reviewAiResponse(candidateInsight, {
                context: { recentTransactions: last14Summary, currentReceipt: compactReceipt }
              });
              const responsePayload = {
                success: true,
                engine: 'openai-insights',
                ...deterministic,
                insight: safetyReview.reviewedText,
                safetyReview: {
                  safe: safetyReview.safe,
                  severity: safetyReview.severity,
                  flagCount: safetyReview.flagCount,
                  flags: safetyReview.flags,
                  disclaimer: safetyReview.disclaimer
                }
              };
              setCachedInsight(cacheKey, responsePayload);
              return res.status(200).json(responsePayload);
            }
          }
        } catch (e) {
          console.warn('OpenAI purchase insight fallback notice:', e.message);
        }
      }
    }

    const detSafety = reviewAiResponse(deterministic.insight, {
      context: { recentTransactions: last14Summary }
    });
    return res.status(200).json({
      success: true,
      engine: 'smart-pattern-agent',
      ...deterministic,
      insight: detSafety.reviewedText,
      safetyReview: {
        safe: detSafety.safe,
        severity: detSafety.severity,
        flagCount: detSafety.flagCount,
        flags: detSafety.flags,
        disclaimer: detSafety.disclaimer
      }
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to analyze purchase insights'
    });
  }
};

