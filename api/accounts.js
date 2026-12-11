module.exports = (req, res) => {
  res.setHeader('Content-Type', 'application/json');
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');
  res.setHeader('Cache-Control', 'no-store');
  if (req.method === 'OPTIONS') return res.status(200).end();
  if (req.method && req.method !== 'GET') {
    return res.status(405).json({ success: false, message: 'Method not allowed' });
  }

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
