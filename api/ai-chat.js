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

const chatAuthLimiter = createSlidingWindowLimiter({ maxRequests: 20, windowMs: 60 * 1000 });
const chatAnonLimiter = createSlidingWindowLimiter({ maxRequests: 10, windowMs: 60 * 1000 });

const chatCache = new Map();
const CHAT_CACHE_TTL_MS = 60 * 1000;
const CHAT_CACHE_MAX = 100;

function getChatCache(key) {
  const hit = chatCache.get(key);
  if (!hit) return null;
  if (Date.now() - hit.ts > CHAT_CACHE_TTL_MS) {
    chatCache.delete(key);
    return null;
  }
  return hit.value;
}

function setChatCache(key, value) {
  if (chatCache.size >= CHAT_CACHE_MAX) {
    const oldest = chatCache.keys().next().value;
    if (oldest !== undefined) chatCache.delete(oldest);
  }
  chatCache.set(key, { value, ts: Date.now() });
}

/**
 * FinWise Conversational Multilingual AI Advisor Endpoint (`POST /api/ai-chat`)
 * Connects directly to Gemini (multi-turn conversation + live financial context).
 */

function stripAccountTag(text) {
  return String(text || '').replace(/\n?\[\[fw_acc:.*?\]\]/g, '').trim();
}

function sleep(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

function detectLatestUserLanguage(text) {
  const raw = String(text || '').trim();
  if (!raw) {
    return {
      code: 'auto',
      name: 'the exact language of the user\'s latest message',
      directive: 'Reply strictly in the exact language of the user\'s latest message.'
    };
  }

  // 1. Unambiguous script checks
  if (/[\uAC00-\uD7AF\u1100-\u11FF\u3130-\u318F]/.test(raw)) {
    return {
      code: 'ko',
      name: 'Korean (한국어)',
      directive: 'Reply STRICTLY in natural Korean (한국어). Label estimated prices in Korean (e.g., 예상 금액). Do NOT reply in English.'
    };
  }
  if (/[\u0E00-\u0E7F]/.test(raw)) {
    return {
      code: 'th',
      name: 'Thai (ไทย)',
      directive: 'Reply STRICTLY in natural Thai (ไทย). Label estimated prices in Thai (e.g., ประมาณการ). Do NOT reply in English.'
    };
  }
  if (/[\u4E00-\u9FFF]/.test(raw)) {
    const tradMatches = (raw.match(/[麼這為個會說預算費買錢還帳戶餘額餐廳請幫點裏經對與從無開關時機樣應該選擇嗎]/g) || []).length;
    const simpMatches = (raw.match(/[么这为个会说预算费买钱还账户余额餐厅请帮点里经对与从无开关时机样应该选择]/g) || []).length;
    const isTrad = tradMatches > simpMatches && /[麼這為個會說預費買錢還帳戶餘額餐廳請幫裏經對與從無開關時機樣應該選擇]/.test(raw);
    if (isTrad) {
      return {
        code: 'zh-TW',
        name: 'Traditional Chinese (繁體中文)',
        directive: 'Reply STRICTLY in natural Traditional Chinese (繁體中文). If the user mixes in common terms like "budget" or merchant names, keep those naturally while writing all explanations in Traditional Chinese. Label estimated prices in Chinese (e.g., 預估/估算). Do NOT switch to English.'
      };
    }
    return {
      code: 'zh-CN',
      name: 'Simplified Chinese (简体中文)',
      directive: 'Reply STRICTLY in natural Simplified Chinese (简体中文). If the user mixes in common terms like "budget" or merchant names, keep those naturally while writing all explanations in Simplified Chinese. Label estimated prices in Chinese (e.g., 预估/估算). Do NOT switch to English.'
    };
  }

  // 2. Latin-script language indicators (German & Bahasa Melayu)
  const lower = raw.toLowerCase();
  const hasGermanChars = /[äöüß]/.test(lower);
  const germanHits = (lower.match(/\b(ich|kann|kannst|wieviel|wie\s+viel|mein|meine|meinem|meinen|geld|ausgaben|sparen|essen|kaufen|monat|übrig|noch|für|mit|und|nicht|oder|ist|sind|habe|möchte|soll|sollte|bitte|hallo|guten|kosten|leistbar|leisten|restaurant|heute|abend)\b/g) || []).length;
  const strongGerman = /\b(kann\s+ich|wie\s+viel|wieviel|ausgaben|sparen|meinem|meine|übrig|leisten|möchte|heute\s+abend|guten\s+tag)\b/.test(lower);
  if (strongGerman || (hasGermanChars && germanHits >= 1) || germanHits >= 2) {
    return {
      code: 'de',
      name: 'German (Deutsch)',
      directive: 'Reply STRICTLY in natural German (Deutsch). Label estimated prices in German (e.g., Schätzung / geschätzt). Do NOT reply in English.'
    };
  }

  const malayStrong = /\b(saya|bolehkah|adakah|berapa|bajet|baki|belanja|perbelanjaan|simpanan|duit|makan\s+kat|boleh\s+tak|tak\s+cukup|cukup\s+tak|nak\s+beli|nak\s+makan|bulan\s+ini|terima\s+kasih|tolong|macam\s+mana)\b/.test(lower);
  const malayHits = (lower.match(/\b(saya|aku|boleh|tak|tidak|nak|mahu|makan|beli|duit|wang|bajet|baki|bulan|ini|simpan|simpanan|belanja|perbelanjaan|berapa|lagi|kalau|untuk|dengan|macam|mana|kat|dekat|hari|malam|esok|tolong|cukup|lebih|kurang|kedai|makanan)\b/g) || []).length;
  if (malayStrong || malayHits >= 2) {
    return {
      code: 'ms',
      name: 'Bahasa Melayu',
      directive: 'Reply STRICTLY in natural Bahasa Melayu. Keep merchant names and currency "RM X.XX" naturally, and label estimated prices in Bahasa Melayu (e.g., anggaran). Do NOT reply in English.'
    };
  }

  return {
    code: 'en',
    name: 'English',
    directive: 'Reply in natural, concise English (matching any casual Malaysian/English phrasing naturally). Label estimated prices clearly as estimates.'
  };
}

function buildSystemInstruction(ctx = {}, detectedLang = null) {
  const curr = String(ctx.currency || 'RM').slice(0, 8);
  const dateMYT = String(ctx.currentDateMYT || new Date().toISOString().slice(0, 10)).slice(0, 32);
  const availableBalance = Number(ctx.availableBalance);
  const monthlyBudget = Number(ctx.monthlyBudget);
  const spentThisMonth = Number(ctx.spentThisMonth);
  const remainingBudget = Number(ctx.remainingBudget);
  const periodLabel = String(ctx.periodLabel || 'this month').slice(0, 32);

  const categories = Array.isArray(ctx.categoryBreakdown)
    ? ctx.categoryBreakdown.slice(0, 6).map((c) => ({
        category: String(c.category || 'Other').slice(0, 40),
        spent: Number(c.amount || 0),
        ...(c.cap ? { activeCap: Number(c.cap) } : {})
      }))
    : [];

  const goals = Array.isArray(ctx.savingsGoals)
    ? ctx.savingsGoals.slice(0, 4).map((g) => ({
        name: String(g.name || 'Savings Goal').slice(0, 50),
        saved: Number(g.saved || 0),
        target: Number(g.target || 0)
      }))
    : [];

  const recentTx = Array.isArray(ctx.recentTransactions)
    ? ctx.recentTransactions.slice(0, 5).map((t) => ({
        date: String(t.date || '').slice(0, 10),
        description: stripAccountTag(t.description || t.title || 'Transaction').slice(0, 60),
        category: String(t.category || 'General').slice(0, 32),
        ...(t.account ? { account: String(t.account).slice(0, 32) } : {}),
        amount: Number(t.amount || 0),
        type: t.type === 'income' ? 'income' : 'expense'
      }))
    : [];

  const accountBalances = Array.isArray(ctx.accountBalances)
    ? ctx.accountBalances.slice(0, 6).map((a) => ({
        account: String(a.account || 'Cash').slice(0, 32),
        type: String(a.type || 'Cash').slice(0, 20),
        balance: Number(a.balance || 0)
      }))
    : [];

  const liveSnapshot = {
    currentDateMYT: dateMYT,
    currency: curr,
    availableBalance: Number.isFinite(availableBalance) ? Number(availableBalance.toFixed(2)) : 0,
    monthlyBudgetLimit: Number.isFinite(monthlyBudget) ? Number(monthlyBudget.toFixed(2)) : 0,
    spentInPeriod: Number.isFinite(spentThisMonth) ? Number(spentThisMonth.toFixed(2)) : 0,
    periodLabel,
    remainingMonthlyBudget: Number.isFinite(remainingBudget) ? Number(remainingBudget.toFixed(2)) : 0,
    categoryBreakdown: categories,
    ...(accountBalances.length > 0 ? { accountBalances } : {}),
    activeSavingsGoals: goals,
    recentTransactions: recentTx
  };

  const langInfo = detectedLang || {
    name: 'the exact language of the user\'s latest message',
    directive: 'Reply strictly in the exact language of the user\'s latest message.'
  };

  return `You are FinWise AI, a concise personal finance copilot for Malaysia (MYT, ${curr}).
LANGUAGE: Reply strictly in ${langInfo.name}. ${langInfo.directive} Match code-switching naturally; never ask to switch to English.
LIVE DATA (use ONLY these real numbers, never invent balances/goals/bills):
${JSON.stringify(liveSnapshot)}
RULES:
- If activeSavingsGoals is empty, say 0 active goals.
- For restaurants/items without a price, give a realistic MYR estimate labeled as an estimate, check impact vs remainingMonthlyBudget & availableBalance, and give a short verdict (Safe/Watch cap/Tight) + 1 tip.
- Format money as "${curr} X.XX". Stay crisp (2-4 short bullets or 1-2 short paragraphs). No raw JSON/XML.`;
}

function normalizeMessages(rawMessages) {
  if (!Array.isArray(rawMessages)) return [];
  const cleaned = [];
  // Cap history to last 3 turns (6 messages) × 600 chars to keep token consumption lean
  for (const m of rawMessages.slice(-6)) {
    if (!m || typeof m.text !== 'string') continue;
    const text = stripAccountTag(m.text).slice(0, 600);
    if (!text) continue;
    const role = m.role === 'model' || m.role === 'assistant' ? 'model' : 'user';
    cleaned.push({ role, text });
  }
  while (cleaned.length > 0 && cleaned[0].role !== 'user') {
    cleaned.shift();
  }
  return cleaned;
}

function parseUpstreamReason(rawText) {
  if (!rawText) return '';
  try {
    const parsed = JSON.parse(rawText);
    const msg = parsed?.error?.message || parsed?.message;
    if (msg) return String(msg).slice(0, 180);
  } catch (_) {}
  return String(rawText).replace(/\s+/g, ' ').trim().slice(0, 180);
}

async function callGeminiModel({ modelName, geminiKey, systemInstruction, geminiContents, timeoutMs }) {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);
  const endpoint = `https://generativelanguage.googleapis.com/v1beta/models/${modelName}:generateContent`;

  const generationConfig = {
    temperature: 0.5,
    maxOutputTokens: 320
  };
  // Minimize thinking tokens on Gemini 3.x / Flash-Lite and disable on 2.5 for instant chat latency
  const lowerModel = String(modelName || '').toLowerCase();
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

  try {
    const geminiRes = await fetch(endpoint, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'x-goog-api-key': geminiKey
      },
      signal: controller.signal,
      body: JSON.stringify({
        systemInstruction: {
          parts: [{ text: systemInstruction }]
        },
        contents: geminiContents,
        generationConfig
      })
    });

    if (geminiRes.ok) {
      const data = await geminiRes.json();
      const reply = (data?.candidates?.[0]?.content?.parts || [])
        .filter((p) => !p.thought && typeof p.text === 'string')
        .map((p) => p.text)
        .join('')
        .trim();
      if (reply) {
        return { ok: true, reply, model: modelName };
      }
      return {
        ok: false,
        status: 502,
        reason: `Empty reply (finishReason: ${data?.candidates?.[0]?.finishReason || 'unknown'})`
      };
    }

    const rawErr = await geminiRes.text().catch(() => '');
    const retryAfterHeader = parseInt(geminiRes.headers.get('retry-after') || '', 10);
    return {
      ok: false,
      status: geminiRes.status,
      retryAfterSeconds: Number.isFinite(retryAfterHeader) && retryAfterHeader > 0 ? retryAfterHeader : undefined,
      reason: parseUpstreamReason(rawErr) || geminiRes.statusText || `HTTP ${geminiRes.status}`
    };
  } catch (err) {
    const isAbort = err && err.name === 'AbortError';
    return {
      ok: false,
      status: isAbort ? 504 : 502,
      reason: isAbort ? `Timeout after ${Math.round(timeoutMs / 1000)}s` : (err.message || 'Network error')
    };
  } finally {
    clearTimeout(timer);
  }
}

module.exports = async (req, res) => {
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

    const msgCheck = validateArrayField(req.body.messages, 'messages', {
      maxItems: 50,
      required: true
    });
    if (!msgCheck.ok) {
      return res.status(400).json({
        success: false,
        code: 'INVALID_MESSAGES',
        message: msgCheck.message
      });
    }

    if (req.body.financialContext !== undefined && req.body.financialContext !== null && !isPlainObject(req.body.financialContext)) {
      return res.status(400).json({
        success: false,
        code: 'INVALID_CONTEXT',
        message: 'Field "financialContext" must be an object.'
      });
    }

    const { messages = [], financialContext = {} } = req.body;
    const history = normalizeMessages(messages);

    if (history.length === 0) {
      return res.status(400).json({
        success: false,
        code: 'EMPTY_MESSAGE',
        message: 'Please enter a question for FinWise AI Assistant.'
      });
    }

    if (!(await enforceVerifiedRateLimit(req, res, {
      authLimiter: chatAuthLimiter,
      anonLimiter: chatAnonLimiter,
      endpointName: 'ai-chat',
    }))) return;

    const latestUserTurn = [...history].reverse().find((m) => m.role === 'user') || history[history.length - 1];
    const detectedLang = detectLatestUserLanguage(latestUserTurn ? latestUserTurn.text : '');
    const systemInstruction = buildSystemInstruction(financialContext, detectedLang);
    const cacheKey = crypto
      .createHash('sha256')
      .update(JSON.stringify({ history, sys: systemInstruction }))
      .digest('hex');
    const cachedReply = getChatCache(cacheKey);
    if (cachedReply) {
      return res.status(200).json({ ...cachedReply, cached: true });
    }

    const geminiKey = (process.env.GEMINI_API_KEY || '').trim();
    const hasGeminiKey = geminiKey && !geminiKey.includes('your-gemini') && geminiKey.length > 20;
    const openaiKey = (process.env.OPENAI_API_KEY || '').trim();
    const hasOpenAiKey = openaiKey && !openaiKey.includes('your-openai') && openaiKey.length > 20;

    if (!hasGeminiKey && !hasOpenAiKey) {
      return res.status(503).json({
        success: false,
        code: 'AI_NOT_CONFIGURED',
        message: 'GEMINI_API_KEY is missing on the server.'
      });
    }

    const deadlineMs = Date.now() + 24000;
    const attempts = [];

    if (hasGeminiKey) {
      const geminiModels = [
        'gemini-2.5-flash-lite',
        'gemini-flash-lite-latest',
        'gemini-3-flash-preview',
        'gemini-2.5-flash'
      ];

      const geminiContents = history.map((m) => ({
        role: m.role === 'model' ? 'model' : 'user',
        parts: [{ text: m.text }]
      }));

      for (const modelName of geminiModels) {
        const remainingMs = deadlineMs - Date.now();
        if (remainingMs < 1500) break;

        const result = await callGeminiModel({
          modelName,
          geminiKey,
          systemInstruction,
          geminiContents,
          timeoutMs: Math.min(8000, remainingMs)
        });

        if (result.ok) {
          const safetyReview = reviewAiResponse(result.reply, { context: financialContext });
          const responsePayload = {
            success: true,
            engine: result.model.includes('flash-lite') ? 'Gemini Flash-Lite' : 'Powered by Gemini',
            model: result.model,
            reply: safetyReview.reviewedText,
            safetyReview: {
              safe: safetyReview.safe,
              severity: safetyReview.severity,
              flagCount: safetyReview.flagCount,
              flags: safetyReview.flags,
              disclaimer: safetyReview.disclaimer
            }
          };
          setChatCache(cacheKey, responsePayload);
          return res.status(200).json(responsePayload);
        }

        attempts.push({
          model: modelName,
          status: result.status,
          retryAfterSeconds: result.retryAfterSeconds,
          reason: result.reason
        });

        if (result.status === 401 || result.status === 403) {
          break;
        }
        if (result.status === 503 && deadlineMs - Date.now() > 2500) {
          await sleep(350);
        }
      }

      // One quick second-chance retry on the best non-404 Flash-Lite model if Google had a brief 503 spike
      const sawTransient503 = attempts.some((a) => a.status === 503);
      if (sawTransient503 && deadlineMs - Date.now() > 4500) {
        const retryModel = (attempts.find((a) => a.status === 503 && a.model.includes('flash-lite')) || { model: 'gemini-2.5-flash-lite' }).model;
        await sleep(500);
        const retryResult = await callGeminiModel({
          modelName: retryModel,
          geminiKey,
          systemInstruction,
          geminiContents,
          timeoutMs: Math.min(6000, deadlineMs - Date.now())
        });
        if (retryResult.ok) {
          const safetyReview = reviewAiResponse(retryResult.reply, { context: financialContext });
          return res.status(200).json({
            success: true,
            engine: 'Gemini Flash-Lite',
            model: retryResult.model,
            reply: safetyReview.reviewedText,
            safetyReview: {
              safe: safetyReview.safe,
              severity: safetyReview.severity,
              flagCount: safetyReview.flagCount,
              flags: safetyReview.flags,
              disclaimer: safetyReview.disclaimer
            }
          });
        }
        attempts.push({ model: `${retryModel} (retry)`, status: retryResult.status, reason: retryResult.reason });
      }
    }

    if (hasOpenAiKey && deadlineMs - Date.now() > 2000) {
      const controller = new AbortController();
      const timer = setTimeout(() => controller.abort(), Math.min(10000, deadlineMs - Date.now()));
      try {
        const openAiMessages = [
          { role: 'system', content: systemInstruction },
          ...history.map((m) => ({
            role: m.role === 'model' ? 'assistant' : 'user',
            content: m.text
          }))
        ];
        const openAiRes = await fetch('https://api.openai.com/v1/chat/completions', {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            Authorization: `Bearer ${openaiKey}`
          },
          signal: controller.signal,
          body: JSON.stringify({
            model: 'gpt-4o-mini',
            messages: openAiMessages,
            temperature: 0.5,
            max_tokens: 320
          })
        });
        if (openAiRes.ok) {
          const data = await openAiRes.json();
          const reply = (data?.choices?.[0]?.message?.content || '').trim();
          if (reply) {
            const safetyReview = reviewAiResponse(reply, { context: financialContext });
            return res.status(200).json({
              success: true,
              engine: 'AI Advisor',
              model: 'gpt-4o-mini',
              reply: safetyReview.reviewedText,
              safetyReview: {
                safe: safetyReview.safe,
                severity: safetyReview.severity,
                flagCount: safetyReview.flagCount,
                flags: safetyReview.flags,
                disclaimer: safetyReview.disclaimer
              }
            });
          }
        } else {
          const rawErr = await openAiRes.text().catch(() => '');
          attempts.push({ model: 'gpt-4o-mini', status: openAiRes.status, reason: parseUpstreamReason(rawErr) });
        }
      } catch (err) {
        attempts.push({ model: 'gpt-4o-mini', status: err.name === 'AbortError' ? 504 : 502, reason: err.message || 'Network error' });
      } finally {
        clearTimeout(timer);
      }
    }

    const lastAttempt = attempts[attempts.length - 1] || { status: 502, reason: 'No upstream response' };
    const sawAuthErr = attempts.some((a) => a.status === 401 || a.status === 403);
    const sawRateLimit = attempts.some((a) => a.status === 429);
    const sawOverload = attempts.some((a) => a.status === 503);
    const sawTimeout = attempts.every((a) => a.status === 504);

    let httpStatus = 502;
    let code = 'UPSTREAM_ERROR';
    let message = `Gemini request failed (${lastAttempt.status}): ${lastAttempt.reason}`;

    const rateLimitAttempt = attempts.find((a) => a.status === 429);
    let retryAfterSeconds = undefined;
    if (sawAuthErr) {
      httpStatus = 403;
      code = 'INVALID_API_KEY';
      message = 'Gemini API key was rejected (HTTP 403). Verify GEMINI_API_KEY in Vercel environment variables.';
    } else if (sawRateLimit) {
      httpStatus = 429;
      code = 'RATE_LIMITED';
      retryAfterSeconds = Math.min(60, Math.max(10, (rateLimitAttempt && rateLimitAttempt.retryAfterSeconds) || 15));
      message = `Gemini AI is cooling down due to rate limits. Please wait ${retryAfterSeconds}s before retrying.`;
    } else if (sawOverload) {
      httpStatus = 503;
      code = 'GEMINI_HIGH_DEMAND';
      message = 'Gemini servers are experiencing temporary high demand (HTTP 503). Please tap Retry in a moment.';
    } else if (sawTimeout) {
      httpStatus = 504;
      code = 'UPSTREAM_TIMEOUT';
      message = 'Gemini timed out before replying (HTTP 504). Please tap Retry.';
    }

    return res.status(httpStatus).json({
      success: false,
      code,
      upstreamStatus: lastAttempt.status,
      ...(retryAfterSeconds ? { retryAfterSeconds } : {}),
      message,
      attempts
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      code: 'SERVER_ERROR',
      message: error.message || 'Unexpected error while contacting FinWise AI.'
    });
  }
};
