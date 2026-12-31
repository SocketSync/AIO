const { enforceMethod } = require('./_validation');

const APP_RELEASE_INFO = {
  appVersion: 'Beta 1.0.0',
  buildNumber: 1,
  channel: 'beta',
  ipaDownloadPage:
    'https://github.com/SocketSync/AIO/actions/workflows/build-mobile-packages.yml',
  updates: [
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
