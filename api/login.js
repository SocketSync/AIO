const crypto = require('crypto');

module.exports = (req, res) => {
  res.setHeader('Content-Type', 'application/json');
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');
  res.setHeader('Cache-Control', 'no-store');
  if (req.method === 'OPTIONS') return res.status(200).end();

  if (req.method !== 'POST') {
    return res.status(405).json({
      success: false,
      message: 'Method not allowed'
    });
  }

  let body = req.body;
  if (typeof body === 'string') {
    try {
      body = JSON.parse(body);
    } catch (_) {
      return res.status(400).json({ success: false, message: 'Invalid JSON payload' });
    }
  }
  const { email, passwordHash } = (body && typeof body === 'object') ? body : {};
  const cleanEmail = (typeof email === 'string' ? email : '').toLowerCase().trim();
  const providedHash = typeof passwordHash === 'string' ? passwordHash.toLowerCase().trim() : '';
  const validHash = "989a2c9493e8051c86a809ae60c025b6fff7a79de475aa91ebac2e2b562fb322";

  const accounts = {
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
  };

  let hashMatches = false;
  if (providedHash.length === validHash.length) {
    hashMatches = crypto.timingSafeEqual(
      Buffer.from(providedHash, 'utf8'),
      Buffer.from(validHash, 'utf8')
    );
  }

  if (accounts[cleanEmail] && hashMatches) {
    return res.status(200).json({
      success: true,
      message: "Login successful",
      account: accounts[cleanEmail]
    });
  }

  return res.status(401).json({
    success: false,
    message: "Incorrect password or unregistered email"
  });
};
