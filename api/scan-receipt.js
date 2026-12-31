/** AIO-117: Sanitizes extracted string fields from Gemini Vision receipt JSON responses. */
const crypto = require('crypto');
const {
  isPlainObject,
  enforceMethod,
  enforceVerifiedRateLimit,
  validateArrayField
} = require('./_validation');
const { createSlidingWindowLimiter } = require('./lib/abuse-guard');

const scanAuthLimiter = createSlidingWindowLimiter({ maxRequests: 15, windowMs: 60 * 1000 });
const scanAnonLimiter = createSlidingWindowLimiter({ maxRequests: 8, windowMs: 60 * 1000 });

const scanCache = new Map();
const SCAN_CACHE_TTL_MS = 10 * 60 * 1000;
const SCAN_CACHE_MAX = 50;
const modelDiscoveryCache = new Map();
const MODEL_DISCOVERY_TTL_MS = 30 * 60 * 1000;

function buildThinkingConfig(modelName) {
  const name = String(modelName || '').toLowerCase();
  if (
    name.startsWith('gemini-3.5') ||
    name.startsWith('gemini-3-') ||
    name.startsWith('gemini-3.1') ||
    name === 'gemini-flash-lite-latest'
  ) {
    return { thinkingLevel: 'MINIMAL' };
  }
  if (name.startsWith('gemini-2.5')) {
    return { thinkingBudget: 0 };
  }
  return undefined;
}

function extractGeminiResponseText(geminiData) {
  const candidateParts = Array.isArray(geminiData?.candidates?.[0]?.content?.parts)
    ? geminiData.candidates[0].content.parts
    : [];
  let rawText = candidateParts
    .filter((p) => p && !p.thought && typeof p.text === 'string')
    .map((p) => p.text)
    .join('')
    .trim();
  if (!rawText && typeof candidateParts[0]?.text === 'string') {
    rawText = candidateParts[0].text.trim();
  }
  return rawText;
}

async function discoverFallbackGeminiModels(geminiKey, triedModels, maxMs) {
  const keyHash = crypto.createHash('sha256').update(geminiKey).digest('hex');
  const cachedEntry = modelDiscoveryCache.get(keyHash);
  let candidates;
  if (cachedEntry && Date.now() - cachedEntry.ts <= MODEL_DISCOVERY_TTL_MS) {
    candidates = cachedEntry.models;
  } else {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), Math.min(2500, maxMs));
    try {
      const listRes = await fetch('https://generativelanguage.googleapis.com/v1beta/models', {
        method: 'GET',
        headers: { 'x-goog-api-key': geminiKey },
        signal: controller.signal
      });
      if (!listRes.ok) return [];
      const listData = await listRes.json();
      const rawModels = Array.isArray(listData?.models) ? listData.models : [];
      const excluded = ['tts', 'transcribe', 'lyria', 'robotics', 'computer-use', 'imagen', 'embedding'];
      candidates = rawModels
        .filter((m) => Array.isArray(m?.supportedGenerationMethods) && m.supportedGenerationMethods.includes('generateContent'))
        .map((m) => String(m.name || '').replace(/^models\//, '').trim())
        .filter((name) => name && !excluded.some((tag) => name.toLowerCase().includes(tag)));
      modelDiscoveryCache.set(keyHash, { models: candidates, ts: Date.now() });
    } catch (_) {
      return [];
    } finally {
      clearTimeout(timer);
    }
  }

  const remaining = candidates.filter((name) => !triedModels.has(name));
  const flashLite = remaining.filter((name) => name.toLowerCase().includes('flash-lite'));
  const flash = remaining.filter((name) => {
    const lower = name.toLowerCase();
    return lower.includes('flash') && !lower.includes('flash-lite');
  });
  return [...flashLite, ...flash].slice(0, 2);
}

function getCachedScan(key) {
  const entry = scanCache.get(key);
  if (!entry) return null;
  if (Date.now() - entry.ts > SCAN_CACHE_TTL_MS) {
    scanCache.delete(key);
    return null;
  }
  return entry.value;
}

function setCachedScan(key, value) {
  if (scanCache.size >= SCAN_CACHE_MAX) {
    const oldestKey = scanCache.keys().next().value;
    if (oldestKey !== undefined) scanCache.delete(oldestKey);
  }
  scanCache.set(key, { value, ts: Date.now() });
}

function sanitizeText(str, maxLen = 100) {
  return String(str == null ? '' : str).replace(/[<>]/g, '').trim().slice(0, maxLen);
}

/** AIO-117: Validates and normalizes extracted receipt line items against the expected JSON schema. */
function normalizeReceiptItems(rawReceiptItems, rawLegacyItems, fallbackCategory = 'Other Expenses', fallbackAmount = 0) {
  const normalized = [];

  if (Array.isArray(rawReceiptItems) && rawReceiptItems.length > 0) {
    for (const entry of rawReceiptItems) {
      if (!entry || typeof entry !== 'object') continue;
      const itemName = sanitizeText(entry.item_name || entry.name || entry.title || '', 120);
      if (!itemName) continue;
      const priceNum = Number(entry.price);
      const qtyNum = parseInt(entry.quantity, 10);
      normalized.push({
        item_name: itemName,
        price: Number.isFinite(priceNum) && priceNum >= 0 ? Math.round(priceNum * 100) / 100 : 0.00,
        quantity: Number.isFinite(qtyNum) && qtyNum >= 1 ? Math.min(qtyNum, 999) : 1,
        category: sanitizeText(entry.category || fallbackCategory || 'General', 60) || 'General'
      });
    }
  } else if (Array.isArray(rawLegacyItems) && rawLegacyItems.length > 0) {
    const count = rawLegacyItems.length;
    const estPrice = count > 0 && fallbackAmount > 0 ? Math.round((fallbackAmount / count) * 100) / 100 : 0.00;
    for (const label of rawLegacyItems) {
      if (typeof label === 'string' && label.trim()) {
        normalized.push({
          item_name: sanitizeText(label, 120),
          price: estPrice,
          quantity: 1,
          category: sanitizeText(fallbackCategory || 'General', 60) || 'General'
        });
      } else if (label && typeof label === 'object') {
        const itemName = sanitizeText(label.item_name || label.name || '', 120);
        if (!itemName) continue;
        const priceNum = Number(label.price);
        const qtyNum = parseInt(label.quantity, 10);
        normalized.push({
          item_name: itemName,
          price: Number.isFinite(priceNum) && priceNum >= 0 ? Math.round(priceNum * 100) / 100 : estPrice,
          quantity: Number.isFinite(qtyNum) && qtyNum >= 1 ? Math.min(qtyNum, 999) : 1,
          category: sanitizeText(label.category || fallbackCategory || 'General', 60) || 'General'
        });
      }
    }
  }

  return normalized.slice(0, 40);
}

function resolveDynamicCategory(rawCategory, allowedCategories) {
  const cleaned = sanitizeText(rawCategory || '', 60);
  if (Array.isArray(allowedCategories) && allowedCategories.length > 0) {
    if (cleaned) {
      const exact = allowedCategories.find(c => c === cleaned);
      if (exact) return exact;
      const ci = allowedCategories.find(c => c.toLowerCase() === cleaned.toLowerCase());
      if (ci) return ci;
    }
    return allowedCategories[0];
  }
  return cleaned || "Food & Dining";
}

function resolveDynamicAccount(rawAccount, allowedAccounts) {
  const cleaned = sanitizeText(rawAccount || '', 80);
  if (!Array.isArray(allowedAccounts) || allowedAccounts.length === 0) return null;
  if (!cleaned) return null;
  const exact = allowedAccounts.find(a => a === cleaned);
  if (exact) return exact;
  const ci = allowedAccounts.find(a => a.toLowerCase() === cleaned.toLowerCase());
  if (ci) return ci;
  const partial = allowedAccounts.find(a =>
    a.toLowerCase().includes(cleaned.toLowerCase()) ||
    cleaned.toLowerCase().includes(a.toLowerCase())
  );
  return partial || null;
}

function parseAmountValue(rawAmount) {
  if (typeof rawAmount === 'number' && Number.isFinite(rawAmount)) {
    return Math.abs(rawAmount);
  }
  const cleaned = String(rawAmount ?? '').replace(/,/g, '');
  const match = cleaned.match(/-?\d+(?:\.\d+)?/);
  if (!match) return 0.00;
  const num = Number.parseFloat(match[0]);
  return Number.isFinite(num) ? Math.abs(num) : 0.00;
}

function resolveValidIsoDate(rawDate, fallbackStr) {
  if (typeof rawDate !== 'string') return fallbackStr;
  const trimmed = rawDate.trim();
  if (!/^\d{4}-\d{2}-\d{2}$/.test(trimmed)) return fallbackStr;
  const [y, m, d] = trimmed.split('-').map(Number);
  const dt = new Date(Date.UTC(y, m - 1, d));
  if (
    dt.getUTCFullYear() !== y ||
    dt.getUTCMonth() !== m - 1 ||
    dt.getUTCDate() !== d
  ) {
    return fallbackStr;
  }
  return trimmed;
}

function buildScanResultPayload(parsed, engine, scanDuration, allowedCategories = null, allowedAccounts = null) {
  const parsedAmount = parseAmountValue(parsed.amount);
  const todayStr = new Date().toISOString().slice(0, 10);
  const resolvedCategory = resolveDynamicCategory(parsed.category, allowedCategories);
  const resolvedAccount = resolveDynamicAccount(parsed.account, allowedAccounts);
  const normalizedReceiptItems = normalizeReceiptItems(
    parsed.receipt_items,
    parsed.items,
    resolvedCategory,
    parsedAmount
  );
  const summaryItems = normalizedReceiptItems.length > 0
    ? normalizedReceiptItems.slice(0, 6).map(i => i.item_name)
    : (Array.isArray(parsed.items) ? parsed.items.slice(0, 6).map(i => sanitizeText(i, 80)) : []);

  return {
    success: true,
    engine,
    scanDuration,
    merchant: sanitizeText(parsed.merchant || "Store Purchase", 120),
    amount: parsedAmount,
    currency: sanitizeText(parsed.currency || "MYR", 10),
    category: sanitizeText(resolvedCategory, 60),
    date: resolveValidIsoDate(parsed.date, todayStr),
    receipt_items: normalizedReceiptItems,
    items: summaryItems,
    account: resolvedAccount
  };
}

/**
 * AIO-38: Vercel Serverless backend endpoint (`POST /api/scan-receipt`) that
 * submits receipt images to the Gemini Vision API fallback chain (with OpenAI
 * Vision failover and SHA-256 deduplication cache), normalizes extracted items,
 * and falls back to preset data if needed.
 */
module.exports = async (req, res) => {
  if (!enforceMethod(req, res, ['POST'])) return;

  const scanStart = Date.now();

  try {
    if (req.body !== undefined && req.body !== null && !isPlainObject(req.body)) {
      return res.status(400).json({
        success: false,
        code: 'INVALID_BODY',
        message: 'Request body must be a JSON object.'
      });
    }

    const {
      imageBase64,
      mimeType = 'image/jpeg',
      filename = '',
      categories = null,
      accounts = null,
    } = req.body || {};

    if (!(await enforceVerifiedRateLimit(req, res, {
      authLimiter: scanAuthLimiter,
      anonLimiter: scanAnonLimiter,
      endpointName: 'scan-receipt',
    }))) return;

    const catCheck = validateArrayField(categories, 'categories', { maxItems: 60 });
    if (!catCheck.ok) {
      return res.status(400).json({
        success: false,
        code: 'INVALID_CATEGORIES',
        message: catCheck.message
      });
    }

    const accCheck = validateArrayField(accounts, 'accounts', { maxItems: 60 });
    if (!accCheck.ok) {
      return res.status(400).json({
        success: false,
        code: 'INVALID_ACCOUNTS',
        message: accCheck.message
      });
    }

    const allowedCategories = Array.isArray(categories)
      ? categories.map(c => sanitizeText(c, 60)).filter(Boolean).slice(0, 40)
      : null;
    const allowedAccounts = Array.isArray(accounts)
      ? accounts.map(a => sanitizeText(a, 80)).filter(Boolean).slice(0, 40)
      : null;

    const geminiKey = (process.env.GEMINI_API_KEY || '').trim();
    const hasValidKey = geminiKey && !geminiKey.includes('your-gemini') && geminiKey.length > 20;
    const openaiKey = (process.env.OPENAI_API_KEY || '').trim();
    const hasValidOpenAiKey = openaiKey && !openaiKey.includes('your-openai') && openaiKey.length > 20;

    // Validate payload type, MIME type, and size — reject images larger than 10MB base64 (~7.5MB raw)
    if (imageBase64 !== undefined && imageBase64 !== null) {
      if (typeof imageBase64 !== 'string') {
        return res.status(400).json({
          success: false,
          message: 'Invalid imageBase64 payload: expected base64 string.'
        });
      }
      if (imageBase64.length > 10 * 1024 * 1024) {
        return res.status(413).json({
          success: false,
          message: 'Image is too large (max 10MB). Please use a smaller image or reduce photo quality.'
        });
      }
    }

    const ALLOWED_MIME_TYPES = new Set([
      'image/jpeg',
      'image/jpg',
      'image/png',
      'image/webp',
      'image/heic',
      'image/heif',
      'application/pdf'
    ]);
    let normalizedMimeType = typeof mimeType === 'string' ? mimeType.trim().toLowerCase() : '';
    if (normalizedMimeType) {
      if (!ALLOWED_MIME_TYPES.has(normalizedMimeType)) {
        return res.status(400).json({
          success: false,
          message: 'Unsupported receipt MIME type. Allowed types: JPG, PNG, WebP, HEIC, or PDF.'
        });
      }
      if (normalizedMimeType === 'image/jpg') {
        normalizedMimeType = 'image/jpeg';
      }
    }

    if ((hasValidKey || hasValidOpenAiKey) && imageBase64) {
      try {
        const cleanBase64 = imageBase64.replace(/^data:[^;]+;base64,/, '');
        const effectiveMimeType = normalizedMimeType || 'image/jpeg';
        const deadlineMs = scanStart + 24000;
        const categorySignature = allowedCategories ? allowedCategories.join('|') : 'default';
        const accountSignature = allowedAccounts ? allowedAccounts.join('|') : 'default';
        const cacheKey = crypto.createHash('sha256').update(`${effectiveMimeType}:${categorySignature}:${accountSignature}:${cleanBase64}`).digest('hex');
        const cached = getCachedScan(cacheKey);
        if (cached) {
          return res.status(200).json({ ...cached, cached: true });
        }

        const categoryPromptLine = (allowedCategories && allowedCategories.length > 0)
          ? `3. Category: pick the closest matching category ONLY from this exact list: ${allowedCategories.map(c => `"${c}"`).join(', ')}. If uncertain, use "${allowedCategories[0]}".`
          : `3. Category from: "Food & Dining", "Groceries", "Shopping", "Transportation", "Entertainment", "Bills & Utilities", "Health & Wellness", "Education & Self-Care", "Salary", "Freelance", "Investments", "Other Expenses".`;
        const accountPromptLine = (allowedAccounts && allowedAccounts.length > 0)
          ? `\n7. "account": if a payment method is clearly shown on the receipt, pick the closest match from [${allowedAccounts.map(a => `"${a}"`).join(', ')}]; otherwise null.`
          : '';

        const prompt = `Extract receipt/invoice JSON for FinWise:
1. Exact merchant/store name.
2. Final total amount paid (look for TOTAL/JUMLAH/GRAND TOTAL/AMOUNT DUE, including tax & rounding).
${categoryPromptLine}
4. Date in YYYY-MM-DD format.
5. "receipt_items": array of { "item_name", "price", "quantity", "category" } (use [] for simple transfers).
6. "items": up to 6 brief item strings.${accountPromptLine}
Return pure JSON only with keys: merchant, amount, currency, category, date, receipt_items, items, account.`;

        const modelsToTry = [
          'gemini-3.5-flash-lite',
          'gemini-3-flash-preview',
          'gemini-flash-lite-latest',
          'gemini-2.5-flash-lite',
          'gemini-2.5-flash'
        ];
        const triedModels = new Set();
        let lastError = null;
        let lastErrorStatus = null;
        let geminiInvalidKey = false;
        let geminiRateLimitStatus = null;
        let allStaticReturned404 = modelsToTry.length > 0;

        const attemptGeminiModel = async (modelName) => {
          const remainingMs = deadlineMs - Date.now();
          if (remainingMs < 1000) {
            lastError = lastError || 'Vision budget timeout exceeded';
            return { stop: true, payload: null, status: null };
          }
          triedModels.add(modelName);
          const controller = new AbortController();
          const fetchTimeout = setTimeout(() => controller.abort(), Math.min(9000, remainingMs));
          try {
            const endpoint = `https://generativelanguage.googleapis.com/v1beta/models/${modelName}:generateContent`;
            const generationConfig = {
              temperature: 0.1,
              maxOutputTokens: 1500,
              responseMimeType: 'application/json',
              responseSchema: {
                type: 'OBJECT',
                properties: {
                  merchant: { type: 'STRING' },
                  amount: { type: 'NUMBER' },
                  category: { type: 'STRING' },
                  date: { type: 'STRING' },
                  receipt_items: {
                    type: 'ARRAY',
                    items: {
                      type: 'OBJECT',
                      properties: {
                        item_name: { type: 'STRING' },
                        price: { type: 'NUMBER' },
                        quantity: { type: 'INTEGER' },
                        category: { type: 'STRING' }
                      }
                    }
                  }
                },
                required: ['merchant', 'amount', 'category']
              }
            };
            const thinkingConfig = buildThinkingConfig(modelName);
            if (thinkingConfig) {
              generationConfig.thinkingConfig = thinkingConfig;
            }

            const geminiRes = await fetch(endpoint, {
              method: 'POST',
              headers: {
                'Content-Type': 'application/json',
                'x-goog-api-key': geminiKey
              },
              signal: controller.signal,
              body: JSON.stringify({
                contents: [{
                  parts: [
                    { text: prompt },
                    {
                      inlineData: {
                        mimeType: effectiveMimeType,
                        data: cleanBase64
                      }
                    }
                  ]
                }],
                generationConfig
              })
            });

            if (geminiRes.ok) {
              const geminiData = await geminiRes.json();
              let rawText = extractGeminiResponseText(geminiData);
              rawText = rawText.replace(/```json/gi, '').replace(/```/g, '').trim();
              const jsonMatch = rawText.match(/\{[\s\S]*\}/);
              if (jsonMatch) {
                const parsed = JSON.parse(jsonMatch[0]);
                const scanDuration = ((Date.now() - scanStart) / 1000).toFixed(1);
                const payload = buildScanResultPayload(parsed, `gemini (${modelName})`, scanDuration, allowedCategories, allowedAccounts);
                setCachedScan(cacheKey, payload);
                return { stop: true, payload, status: 200 };
              }
              lastError = `Malformed AI JSON response from ${modelName}`;
              return { stop: false, payload: null, status: 200 };
            }

            const errBody = await geminiRes.text();
            console.warn(`Gemini model ${modelName} error (${geminiRes.status}):`, errBody);
            lastError = `${geminiRes.status}: ${errBody}`;
            lastErrorStatus = geminiRes.status;

            if (geminiRes.status === 400 && errBody.includes('API_KEY_INVALID')) {
              geminiInvalidKey = true;
              return { stop: true, payload: null, status: 400 };
            }
            if (geminiRes.status === 403) {
              geminiRateLimitStatus = geminiRes.status;
              return { stop: true, payload: null, status: 403 };
            }
            if (geminiRes.status === 429) {
              geminiRateLimitStatus = 429;
              return { stop: false, payload: null, status: 429 };
            }
            return { stop: false, payload: null, status: geminiRes.status };
          } catch (modelErr) {
            console.warn(`Gemini fetch error on ${modelName}:`, modelErr.message);
            lastError = modelErr.message;
            return { stop: false, payload: null, status: null };
          } finally {
            clearTimeout(fetchTimeout);
          }
        };

        if (hasValidKey) {
          for (const modelName of modelsToTry) {
            const attempt = await attemptGeminiModel(modelName);
            if (attempt.payload) {
              return res.status(200).json(attempt.payload);
            }
            if (attempt.status !== 404) {
              allStaticReturned404 = false;
            }
            if (attempt.stop) {
              break;
            }
          }

          if (
            allStaticReturned404 &&
            !geminiInvalidKey &&
            !geminiRateLimitStatus &&
            deadlineMs - Date.now() >= 3000
          ) {
            const discoveredModels = await discoverFallbackGeminiModels(
              geminiKey,
              triedModels,
              deadlineMs - Date.now()
            );
            for (const discoveredModel of discoveredModels) {
              const attempt = await attemptGeminiModel(discoveredModel);
              if (attempt.payload) {
                return res.status(200).json(attempt.payload);
              }
              if (attempt.stop) {
                break;
              }
            }
          }
        }

        // Failover to OpenAI Vision for image payloads when Gemini is unconfigured, rate-limited, or failed
        const remainingForOpenAi = deadlineMs - Date.now();
        if (hasValidOpenAiKey && effectiveMimeType.startsWith('image/') && remainingForOpenAi >= 1000) {
          const controller = new AbortController();
          const openAiTimeout = setTimeout(() => controller.abort(), Math.min(9000, remainingForOpenAi));
          try {
            const openAiRes = await fetch('https://api.openai.com/v1/chat/completions', {
              method: 'POST',
              headers: {
                'Content-Type': 'application/json',
                'Authorization': `Bearer ${openaiKey}`
              },
              signal: controller.signal,
              body: JSON.stringify({
                model: 'gpt-4o-mini',
                temperature: 0.1,
                max_tokens: 1500,
                response_format: { type: 'json_object' },
                messages: [{
                  role: 'user',
                  content: [
                    { type: 'text', text: prompt },
                    {
                      type: 'image_url',
                      image_url: {
                        url: `data:${effectiveMimeType};base64,${cleanBase64}`,
                        detail: 'auto'
                      }
                    }
                  ]
                }]
              })
            });

            if (openAiRes.ok) {
              const openAiData = await openAiRes.json();
              let rawText = openAiData?.choices?.[0]?.message?.content || '';
              rawText = rawText.replace(/```json/gi, '').replace(/```/g, '').trim();
              const jsonMatch = rawText.match(/\{[\s\S]*\}/);
              if (jsonMatch) {
                const parsed = JSON.parse(jsonMatch[0]);
                const scanDuration = ((Date.now() - scanStart) / 1000).toFixed(1);
                const payload = buildScanResultPayload(parsed, 'openai (gpt-4o-mini)', scanDuration, allowedCategories, allowedAccounts);
                setCachedScan(cacheKey, payload);
                return res.status(200).json(payload);
              }
              lastError = 'Malformed AI JSON response from OpenAI';
            } else {
              const errBody = await openAiRes.text();
              if (!hasValidKey || !lastErrorStatus) {
                lastErrorStatus = openAiRes.status;
              }
              lastError = `OpenAI ${openAiRes.status}: ${errBody}`;
            }
          } catch (openAiErr) {
            console.warn('OpenAI Vision failover error:', openAiErr.message);
            lastError = openAiErr.message;
          } finally {
            clearTimeout(openAiTimeout);
          }
        }

        if (geminiInvalidKey) {
          return res.status(200).json({
            success: false,
            invalidApiKey: true,
            message: "The Gemini API Key provided is invalid. Please verify it in Google AI Studio."
          });
        }
        if (geminiRateLimitStatus) {
          const scanDuration = ((Date.now() - scanStart) / 1000).toFixed(1);
          return res.status(200).json({
            success: false,
            rateLimited: true,
            scanDuration: scanDuration,
            message: geminiRateLimitStatus === 429
              ? "Gemini API rate limit reached. Please wait a moment and try again."
              : "Gemini API quota exceeded. Please check your Google AI Studio billing."
          });
        }

        if (lastError) {
          const scanDuration = ((Date.now() - scanStart) / 1000).toFixed(1);
          return res.status(200).json({
            success: false,
            allModelsFailed: true,
            scanDuration: scanDuration,
            message: `All AI vision models are currently unavailable. The receipt was not processed. Last error: ${lastErrorStatus || 'timeout'}`
          });
        }
      } catch (visionErr) {
        console.error("Vision processing error:", visionErr);
        const scanDuration = ((Date.now() - scanStart) / 1000).toFixed(1);
        return res.status(200).json({
          success: false,
          allModelsFailed: true,
          scanDuration: scanDuration,
          message: 'Receipt vision processing failed. Please retry.'
        });
      }
    }

    // Smart Fallback Presets with structured itemized receipt_items
    const presets = [
      {
        merchant: "AEON Mall Supermarket",
        amount: 224.00,
        category: "Shopping",
        receipt_items: [
          { item_name: "Nike Sneakers", price: 199.00, quantity: 1, category: "Clothing" },
          { item_name: "Colgate Toothpaste", price: 12.50, quantity: 2, category: "Groceries" }
        ]
      },
      {
        merchant: "Village Grocer",
        amount: 68.40,
        category: "Groceries",
        receipt_items: [
          { item_name: "Organic Bananas", price: 11.90, quantity: 1, category: "Groceries" },
          { item_name: "Farm Fresh Milk 2L", price: 16.50, quantity: 2, category: "Groceries" },
          { item_name: "Sourdough Bread", price: 13.50, quantity: 1, category: "Groceries" },
          { item_name: "Free-Range Eggs (10s)", price: 10.00, quantity: 1, category: "Groceries" }
        ]
      },
      {
        merchant: "MR.DIY Home & Hardware",
        amount: 54.70,
        category: "Shopping",
        receipt_items: [
          { item_name: "LED Desk Lamp", price: 32.90, quantity: 1, category: "Home & Living" },
          { item_name: "AA Alkaline Batteries (8s)", price: 11.90, quantity: 1, category: "Electronics" },
          { item_name: "Microfiber Cleaning Cloth", price: 4.95, quantity: 2, category: "Home & Living" }
        ]
      },
      {
        merchant: "Starbucks Coffee",
        amount: 26.50,
        category: "Food & Dining",
        receipt_items: [
          { item_name: "Caramel Macchiato (Venti)", price: 17.50, quantity: 1, category: "Food & Dining" },
          { item_name: "Almond Croissant", price: 9.00, quantity: 1, category: "Food & Dining" }
        ]
      },
      {
        merchant: "Shell Petrol Station",
        amount: 75.00,
        category: "Transportation",
        receipt_items: [
          { item_name: "Fuel RON95", price: 71.50, quantity: 1, category: "Transportation" },
          { item_name: "100 Plus Isotonic Can", price: 3.50, quantity: 1, category: "Food & Dining" }
        ]
      },
      {
        merchant: "Watsons Pharmacy",
        amount: 43.80,
        category: "Health & Wellness",
        receipt_items: [
          { item_name: "Panadol ActiFast (20s)", price: 14.90, quantity: 1, category: "Health & Wellness" },
          { item_name: "Cetaphil Gentle Cleanser", price: 28.90, quantity: 1, category: "Health & Wellness" }
        ]
      },
      {
        merchant: "Uniqlo Mid Valley",
        amount: 149.90,
        category: "Shopping",
        receipt_items: [
          { item_name: "AIRism Oversized T-Shirt", price: 59.90, quantity: 2, category: "Clothing" },
          { item_name: "No-Show Socks 3-Pack", price: 30.10, quantity: 1, category: "Clothing" }
        ]
      },
      {
        merchant: "School Canteen Stall 3",
        amount: 12.50,
        category: "Food & Dining",
        receipt_items: [
          { item_name: "Nasi Lemak Ayam Berempah", price: 8.50, quantity: 1, category: "Food & Dining" },
          { item_name: "Iced Milo", price: 4.00, quantity: 1, category: "Food & Dining" }
        ]
      },
      {
        merchant: "DuitNow Bank Transfer",
        amount: 150.00,
        category: "Other Expenses",
        receipt_items: []
      }
    ];

    let pick = presets[0];
    const lowerName = (filename || '').toLowerCase();
    if (lowerName.includes('aeon') || lowerName.includes('shoe') || lowerName.includes('sneaker')) {
      pick = presets[0];
    } else if (lowerName.includes('grocer') || lowerName.includes('jaya') || lowerName.includes('lotus')) {
      pick = presets[1];
    } else if (lowerName.includes('diy') || lowerName.includes('hardware')) {
      pick = presets[2];
    } else if (lowerName.includes('starbuck') || lowerName.includes('coffee') || lowerName.includes('cafe')) {
      pick = presets[3];
    } else if (lowerName.includes('shell') || lowerName.includes('petrol') || lowerName.includes('petron')) {
      pick = presets[4];
    } else if (lowerName.includes('watson') || lowerName.includes('guardian') || lowerName.includes('pharmacy')) {
      pick = presets[5];
    } else if (lowerName.includes('uniqlo') || lowerName.includes('cloth') || lowerName.includes('shirt')) {
      pick = presets[6];
    } else if (lowerName.includes('canteen') || lowerName.includes('lunch') || lowerName.includes('food')) {
      pick = presets[7];
    } else if (lowerName.includes('transfer') || lowerName.includes('duitnow')) {
      pick = presets[8];
    } else {
      pick = presets[Math.floor(Math.random() * (presets.length - 1))];
    }

    const todayStr = new Date().toISOString().slice(0, 10);
    const scanDuration = ((Date.now() - scanStart) / 1000).toFixed(1);
    const itemNames = pick.receipt_items.map(i => i.item_name);

    return res.status(200).json({
      success: true,
      engine: 'smart-receipt-ai (demo mode)',
      scanDuration: scanDuration,
      needsApiKey: !hasValidKey && !hasValidOpenAiKey,
      merchant: pick.merchant,
      amount: pick.amount,
      category: pick.category,
      date: todayStr,
      receipt_items: pick.receipt_items,
      items: itemNames
    });
  } catch (error) {
    console.error('Receipt scan handler error:', error && error.message ? error.message : error);
    return res.status(500).json({
      success: false,
      message: 'Internal error processing receipt.'
    });
  }
};

module.exports._clearCache = () => {
  scanCache.clear();
  modelDiscoveryCache.clear();
  scanAuthLimiter.reset();
  scanAnonLimiter.reset();
};
