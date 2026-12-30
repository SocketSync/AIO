const { enforceMethod } = require('./_validation');

module.exports = (req, res) => {
  if (!enforceMethod(req, res, ['GET'])) return;

  res.status(200).json({
    success: true,
    version: 1,
    lastUpdated: Date.now() / 1000,
    count: 7
  });
};

