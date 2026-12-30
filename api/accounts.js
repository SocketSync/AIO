const { enforceMethod } = require('./_validation');

module.exports = (req, res) => {
  res.setHeader('Cache-Control', 'no-store');
  if (!enforceMethod(req, res, ['GET'])) return;

  // SECURITY (Confidentiality): Never expose passwordHash or sensitive tokens in API responses
  res.status(200).json({
    success: true,
    accounts: {
      "demo@finwise-app.xyz": {
        id: "00000000-0000-4000-8000-000000000001",
        name: "Demo Finwise",
        email: "demo@finwise-app.xyz",
        phone: "",
        occupation: "",
        currency: "RM",
        monthlyBudget: 2500,
        avatar: "D"
      }
    }
  });
};
