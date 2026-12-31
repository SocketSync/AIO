const { enforceMethod } = require('./_validation');

const APP_RELEASE_INFO = {
  appVersion: 'Beta 1.0.2',
  buildNumber: 3,
  channel: 'beta',
  ipaDownloadPage:
    'https://github.com/SocketSync/AIO/actions/workflows/build-mobile-packages.yml',
  updates: [
    {
      id: 'release_beta_1_0_2',
      version: 'Beta 1.0.2',
      buildNumber: 3,
      date: '2026-12-31',
      title: 'FinWise Beta 1.0.2 Security Update',
      summary:
        'API rate limiting, authenticated AI requests, hardened cron & CORS/CSP security, and safer Android backup settings.',
      highlights: [
        'Added tiered server-side rate limiting across AI Chat, Receipt Scanner, Monthly Summary & Investing APIs',
        'Flutter App & Web now attach authenticated session headers when calling AI & Investing endpoints',
        'Hardened /api/scan-receipt (removed client API key override) and /api/investing-eod cron (fail-closed)',
        'Tightened CORS origin allowlist, added Content-Security-Policy (CSP), and disabled Android auto-backup',
      ],
    },
    {
      id: 'release_beta_1_0_1',
      version: 'Beta 1.0.1',
      buildNumber: 2,
      date: '2026-12-31',
      title: 'FinWise Beta 1.0.1 Update',
      summary:
        'Interactive Wallets & Assets breakdown by bank/e-wallet, per-wallet transaction recording, Wise & MY e-wallets, and separate Investing balance.',
      highlights: [
        'Tap Total Available Balance on Home to open Wallets & Assets breakdown',
        'Accurate per-bank & e-wallet balances (Maybank, RHB Bank, Wise, TnG, MAE, ShopeePay, GrabPay, BigPay & Cash)',
        'Tap any bank/wallet to view its transactions and record directly into that account (auto-synced with Home)',
        'Investing Balance displayed separately under Assets (excluded from Total Available Balance) with Combined Net Worth view',
      ],
    },
    {
      id: 'release_beta_1_0_0',
      version: 'Beta 1.0.0',
      buildNumber: 1,
      date: '2026-12-31',
      title: 'FinWise Beta 1.0.0 Update',
      summary:
        'Editable monthly budget, live iPhone camera receipt scanner, Ask FinWise AI Chat & realtime Web/App sync.',
      highlights: [
        'Editable Monthly Budget on Budget & Profile pages — synced across AI Chat, AI Summary & Alerts',
        'Real iPhone camera & gallery receipt scanner powered by Gemini Vision',
        'Live Ask FinWise AI Chat & AI Monthly Summary with optimized token usage',
        'Unified Web & Mobile features: Trip Groups, Split Bill & Investing 7PM EOD Tracker',
        'Real-time cloud sync between Web and Mobile apps',
      ],
    },
  ],
};

const handler = (req, res) => {
  if (!enforceMethod(req, res, ['GET'])) return;

  res.setHeader('Cache-Control', 'no-cache');
  res.status(200).json({
    success: true,
    version: 1,
    lastUpdated: Date.now() / 1000,
    count: 7,
    ...APP_RELEASE_INFO,
  });
};

handler.APP_RELEASE_INFO = APP_RELEASE_INFO;

module.exports = handler;
