const { enforceMethod } = require('./_validation');

const APP_RELEASE_INFO = {
  appVersion: 'Beta 1.0.2',
  buildNumber: 3,
  minSupportedVersion: 'Beta 1.0.2',
  minSupportedBuildNumber: 3,
  channel: 'beta',
  ipaDownloadPage:
    'https://github.com/SocketSync/AIO/actions/workflows/build-mobile-packages.yml',
  updates: [
    {
      id: 'release_beta_1_0_2',
      version: 'Beta 1.0.2',
      buildNumber: 3,
      date: '2026-12-31',
      title: 'FinWise Beta 1.0.2',
      summary:
        'Wallets & Assets breakdown, editable monthly budget, live AI assistant, and general security & stability improvements.',
      highlights: [
        'Interactive Wallets & Assets breakdown by bank/e-wallet with separate Investing balance',
        'Editable Monthly Budget synced across Budget, Profile, AI & Alerts',
        'Live camera receipt scanner & Ask FinWise AI assistant',
        'General security, session reliability, and performance improvements',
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
