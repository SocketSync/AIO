/**
 * FinWise Conversational Multilingual AI Advisor Endpoint (`POST /api/ai-chat`)
 * Connects directly to Gemini (multi-turn conversation + live financial context).
 */

function stripAccountTag(text) {
  return String(text || '').replace(/\n?\[\[fw_acc:.*?\]\]/g, '').trim();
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
    ? ctx.categoryBreakdown.slice(0, 12).map((c) => ({
        category: String(c.category || 'Other').slice(0, 40),
        spent: Number(c.amount || 0),
        ...(c.cap ? { activeCap: Number(c.cap) } : {})
      }))
    : [];

  const goals = Array.isArray(ctx.savingsGoals)
    ? ctx.savingsGoals.slice(0, 8).map((g) => ({
        name: String(g.name || 'Savings Goal').slice(0, 50),
        saved: Number(g.saved || 0),
        target: Number(g.target || 0)
      }))
    : [];

  const recentTx = Array.isArray(ctx.recentTransactions)
    ? ctx.recentTransactions.slice(0, 10).map((t) => ({
        date: String(t.date || '').slice(0, 10),
        description: stripAccountTag(t.description || t.title || 'Transaction').slice(0, 70),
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
   - When the user asks about eating at a specific restaurant/cafe or buying an item without giving a price (e.g., Al Safa / Alsafa, mamak, Zus Coffee, Grab, Uniqlo, cinema), provide a realistic estimated Malaysian price range clearly labeled as an estimate (e.g., ~${curr} 12–25).
   - Calculate the exact impact against their ACTUAL remainingMonthlyBudget, availableBalance, and relevant category spend / activeCap.
   - Give a direct verdict (e.g., Safe / Watch cap / Tight) plus one brief, practical suggestion.
4. STYLE & FORMATTING:
   - Keep responses concise, conversational, and scannable (short paragraphs or 2–4 crisp bullet points).
   - Use **bold** sparingly for key figures or verdicts. Never output robotic template headers or raw JSON/metadata tags.
   - You may reference follow-up context naturally from earlier turns in the conversation.`;
}

function normalizeMessages(rawMessages) {
  if (!Array.isArray(rawMessages)) return [];
  const cleaned = [];
  for (const m of rawMessages.slice(-14)) {
    if (!m || typeof m.text !== 'string') continue;
    const text = stripAccountTag(m.text).slice(0, 2000);
    if (!text) continue;
    const role = m.role === 'model' || m.role === 'assistant' ? 'model' : 'user';
    cleaned.push({ role, text });
  }
  // Ensure Gemini conversation starts with a user turn
  while (cleaned.length > 0 && cleaned[0].role !== 'user') {
    cleaned.shift();
  }
  return cleaned;
}

module.exports = async (req, res) => {
  res.setHeader('Content-Type', 'application/json');
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');

  if (req.method === 'OPTIONS') return res.status(200).end();
  if (req.method !== 'POST') {
    return res.status(405).json({ success: false, message: 'Method not allowed' });
  }

  try {
    const { messages = [], financialContext = {} } = req.body || {};
    const history = normalizeMessages(messages);

    if (history.length === 0) {
      return res.status(400).json({
        success: false,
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
        message: 'Gemini API key is not configured on the server yet.'
      });
    }

    let lastStatus = null;
    let lastErrorDetail = '';

    if (hasGeminiKey) {
      const geminiModels = [
        'gemini-2.5-flash',
        'gemini-2.5-flash-lite',
        'gemini-2.0-flash',
        'gemini-flash-latest'
      ];

      const geminiContents = history.map((m) => ({
        role: m.role === 'model' ? 'model' : 'user',
        parts: [{ text: m.text }]
      }));

      for (const modelName of geminiModels) {
        try {
          const controller = new AbortController();
          const timeout = setTimeout(() => controller.abort(), 14000);
          const endpoint = `https://generativelanguage.googleapis.com/v1beta/models/${modelName}:generateContent?key=${geminiKey}`;

          let geminiRes;
          try {
            geminiRes = await fetch(endpoint, {
              method: 'POST',
              headers: { 'Content-Type': 'application/json' },
              signal: controller.signal,
              body: JSON.stringify({
                systemInstruction: {
                  parts: [{ text: systemInstruction }]
                },
                contents: geminiContents,
                generationConfig: {
                  temperature: 0.55,
                  maxOutputTokens: 520
                }
              })
            });
          } finally {
            clearTimeout(timeout);
          }

          if (geminiRes.ok) {
            const data = await geminiRes.json();
            const reply = (data?.candidates?.[0]?.content?.parts || [])
              .map((p) => p.text || '')
              .join('')
              .trim();
            if (reply) {
              return res.status(200).json({
                success: true,
                engine: 'Gemini AI',
                model: modelName,
                reply
              });
            }
          } else {
            lastStatus = geminiRes.status;
            const errBody = await geminiRes.text().catch(() => '');
            lastErrorDetail = errBody.slice(0, 160);
            if (geminiRes.status === 403) {
              break;
            }
          }
        } catch (err) {
          lastErrorDetail = err.message || 'Network timeout';
        }
      }
    }

    if (hasOpenAiKey) {
      try {
        const controller = new AbortController();
        const timeout = setTimeout(() => controller.abort(), 14000);
        const openAiMessages = [
          { role: 'system', content: systemInstruction },
          ...history.map((m) => ({
            role: m.role === 'model' ? 'assistant' : 'user',
            content: m.text
          }))
        ];

        let openAiRes;
        try {
          openAiRes = await fetch('https://api.openai.com/v1/chat/completions', {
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
              max_tokens: 520
            })
          });
        } finally {
          clearTimeout(timeout);
        }

        if (openAiRes.ok) {
          const data = await openAiRes.json();
          const reply = (data?.choices?.[0]?.message?.content || '').trim();
          if (reply) {
            return res.status(200).json({
              success: true,
              engine: 'AI Advisor',
              model: 'gpt-4o-mini',
              reply
            });
          }
        }
      } catch (err) {
        lastErrorDetail = err.message || lastErrorDetail;
      }
    }

    const userFacingMsg = lastStatus === 429
      ? 'Gemini AI is temporarily busy (rate limit reached). Please wait a few seconds and tap Retry.'
      : 'Could not reach Gemini AI right now. Please check your connection and tap Retry.';

    return res.status(502).json({
      success: false,
      message: userFacingMsg,
      detail: lastErrorDetail || undefined
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Unexpected error while contacting FinWise AI.'
    });
  }
};
