const { reviewAiResponse } = require('./_ai-safety');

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

function buildSystemInstruction(ctx = {}) {
  const curr = String(ctx.currency || 'RM').slice(0, 8);
  const dateMYT = String(ctx.currentDateMYT || new Date().toISOString().slice(0, 10)).slice(0, 32);
  const availableBalance = Number(ctx.availableBalance);
  const monthlyBudget = Number(ctx.monthlyBudget);
  const spentThisMonth = Number(ctx.spentThisMonth);
  const remainingBudget = Number(ctx.remainingBudget);
  const periodLabel = String(ctx.periodLabel || 'this month').slice(0, 32);

  const categories = Array.isArray(ctx.categoryBreakdown)
    ? ctx.categoryBreakdown.slice(0, 8).map((c) => ({
        category: String(c.category || 'Other').slice(0, 40),
        spent: Number(c.amount || 0),
        ...(c.cap ? { activeCap: Number(c.cap) } : {})
      }))
    : [];

  const goals = Array.isArray(ctx.savingsGoals)
    ? ctx.savingsGoals.slice(0, 6).map((g) => ({
        name: String(g.name || 'Savings Goal').slice(0, 50),
        saved: Number(g.saved || 0),
        target: Number(g.target || 0)
      }))
    : [];

  const recentTx = Array.isArray(ctx.recentTransactions)
    ? ctx.recentTransactions.slice(0, 8).map((t) => ({
        date: String(t.date || '').slice(0, 10),
        description: stripAccountTag(t.description || t.title || 'Transaction').slice(0, 60),
        category: String(t.category || 'General').slice(0, 32),
        amount: Number(t.amount || 0),
        type: t.type === 'income' ? 'income' : 'expense'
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
    activeSavingsGoals: goals,
    recentTransactions: recentTx
  };

  return `You are FinWise AI Assistant, a warm, sharp, concise personal finance copilot tailored for users in Malaysia (MYT timezone, default currency ${curr}).

STRICT RULES:
1. AUTOMATIC LANGUAGE MATCHING:
   - Always reply in the EXACT language the user writes in: English, Simplified Chinese, Traditional Chinese, Bahasa Melayu, Korean (한국어), German (Deutsch), Thai (ไทย), or natural code-switching (e.g., Manglish / Chinese-English mix like "如果我吃 Alsafa 会超出 budget 吗").
   - Never ask the user to switch to English.
2. LIVE FINANCIAL CONTEXT (use these exact real numbers — NEVER invent fake balances, fake goals, or fake bills):
   ${JSON.stringify(liveSnapshot)}
   - If activeSavingsGoals is empty, acknowledge they have 0 active savings goals yet rather than fabricating progress.
3. SPECIFIC SCENARIO & PRE-SPEND REASONING:
   - When the user asks about eating at a specific restaurant/cafe or buying an item without giving a price (e.g., Al Safa / Alsafa, mamak, Zus Coffee, Grab, Uniqlo, cinema), provide a realistic estimated Malaysian price range clearly labeled as an estimate (e.g., ~${curr} 12.00–${curr} 25.00 (estimate)).
   - Calculate the exact impact against their ACTUAL remainingMonthlyBudget, availableBalance, and relevant category spend / activeCap.
   - Give a direct verdict (e.g., Safe / Watch cap / Tight) plus one brief, practical suggestion.
4. STYLE & CURRENCY FORMATTING:
   - ALWAYS format every currency value consistently with two decimal places as "${curr} X.XX" (e.g., ${curr} 15.00, ${curr} 123.00, ${curr} 9,877.00).
   - Keep responses concise, conversational, and scannable (short paragraphs or 2–4 crisp bullet points).
   - Use **bold** sparingly for key figures or verdicts. Never output robotic template headers or raw JSON/metadata tags.
   - Reference follow-up context naturally from earlier turns in the conversation.`;
}

function normalizeMessages(rawMessages) {
  if (!Array.isArray(rawMessages)) return [];
  const cleaned = [];
  // Cap history to last 5 turns (10 messages) to keep token consumption lean
  for (const m of rawMessages.slice(-10)) {
    if (!m || typeof m.text !== 'string') continue;
    const text = stripAccountTag(m.text).slice(0, 1500);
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
    temperature: 0.55,
    maxOutputTokens: 500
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
  res.setHeader('Content-Type', 'application/json');
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');

  if (req.method === 'OPTIONS') return res.status(200).end();
  if (req.method !== 'POST') {
    return res.status(405).json({ success: false, code: 'METHOD_NOT_ALLOWED', message: 'Method not allowed' });
  }

  try {
    const { messages = [], financialContext = {} } = req.body || {};
    const history = normalizeMessages(messages);

    if (history.length === 0) {
      return res.status(400).json({
        success: false,
        code: 'EMPTY_MESSAGE',
        message: 'Please enter a question for FinWise AI Assistant.'
      });
    }

    const systemInstruction = buildSystemInstruction(financialContext);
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
        'gemini-3.5-flash-lite',
        'gemini-3-flash-preview',
        'gemini-flash-lite-latest',
        'gemini-2.5-flash-lite',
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
          return res.status(200).json({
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
          });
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
            temperature: 0.55,
            max_tokens: 500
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
