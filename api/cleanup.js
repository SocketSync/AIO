const crypto = require('crypto');

/**
 * AIO-140: Secured Vercel Cron endpoint (`GET` / `POST /api/cleanup`) that triggers
 * `public.purge_soft_deleted_records(retention_days)` via Supabase PostgREST RPC.
 */
module.exports = async (req, res) => {
  res.setHeader('Content-Type', 'application/json');
  res.setHeader('Cache-Control', 'no-store');

  if (req.method === 'OPTIONS') {
    res.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
    res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');
    return res.status(200).end();
  }

  if (req.method !== 'GET' && req.method !== 'POST') {
    return res.status(405).json({ success: false, message: 'Method not allowed' });
  }

  const cronSecret = (process.env.CRON_SECRET || '').trim();
  const supabaseUrl = (process.env.SUPABASE_URL || '').trim().replace(/\/+$/, '');
  const serviceRoleKey = (process.env.SUPABASE_SERVICE_ROLE_KEY || '').trim();

  if (!cronSecret || !supabaseUrl || !serviceRoleKey) {
    return res.status(503).json({
      success: false,
      message: 'Cleanup service is not configured.'
    });
  }

  const authHeader = String((req.headers && (req.headers.authorization || req.headers.Authorization)) || '');
  const expectedHeader = `Bearer ${cronSecret}`;
  const providedBuf = Buffer.from(authHeader, 'utf8');
  const expectedBuf = Buffer.from(expectedHeader, 'utf8');

  if (
    providedBuf.length !== expectedBuf.length ||
    !crypto.timingSafeEqual(providedBuf, expectedBuf)
  ) {
    return res.status(401).json({ success: false, message: 'Unauthorized' });
  }

  const rawRetention = req.body && typeof req.body === 'object'
    ? req.body.retentionDays
    : undefined;
  const parsedRetention = Number.parseInt(rawRetention, 10);
  const retentionDays = Number.isFinite(parsedRetention) && parsedRetention >= 1 && parsedRetention <= 3650
    ? parsedRetention
    : 30;

  const controller = new AbortController();
  const timeoutId = setTimeout(() => controller.abort(), 10000);

  try {
    const response = await fetch(`${supabaseUrl}/rest/v1/rpc/purge_soft_deleted_records`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'apikey': serviceRoleKey,
        'Authorization': `Bearer ${serviceRoleKey}`
      },
      signal: controller.signal,
      body: JSON.stringify({ retention_days: retentionDays })
    });

    if (!response.ok) {
      return res.status(502).json({
        success: false,
        message: 'Database cleanup RPC failed.'
      });
    }

    const result = await response.json();
    return res.status(200).json({
      success: true,
      retentionDays,
      result
    });
  } catch (_) {
    return res.status(502).json({
      success: false,
      message: 'Unable to execute soft-delete cleanup.'
    });
  } finally {
    clearTimeout(timeoutId);
  }
};
