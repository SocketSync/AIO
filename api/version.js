const { enforceMethod } = require('./_validation');

const APP_RELEASE_INFO = {
  appVersion: 'Beta 1.0.3',
  buildNumber: 4,
  minSupportedVersion: 'Beta 1.0.3',
  minSupportedBuildNumber: 4,
  channel: 'beta',
  ipaDownloadPage:
    'https://github.com/SocketSync/AIO/actions/workflows/build-mobile-packages.yml',
  updates: [
    {
      id: 'release_beta_1_0_3',
      version: 'Beta 1.0.3',
      buildNumber: 4,
      date: '2026-12-31',
      title: 'FinWise Beta 1.0.3',
      summary:
        'Wallets & Assets breakdown, editable monthly budget, live AI assistant, and enhanced database & privacy protections.',
      highlights: [
        'Interactive Wallets & Assets breakdown by bank/e-wallet with separate Investing balance',
        'Editable Monthly Budget synced across Budget, Profile, AI & Alerts',
        'Improved real-time sync efficiency and local privacy cleanup on sign-out',
        'General database, session reliability, and security improvements',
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
