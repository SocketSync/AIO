const crypto = require('crypto');
const {
  EMAIL_REGEX,
  isPlainObject,
  enforceBodySize,
  enforceMethod,
  validateNonEmptyString
} = require('./_validation');

module.exports = (req, res) => {
  if (!enforceMethod(req, res, ['POST'])) return;

  if (!isPlainObject(req.body)) {
    return res.status(400).json({
      success: false,
      code: 'INVALID_BODY',
      message: 'Request body must be a JSON object.'
    });
  }

  const sizeCheck = enforceBodySize(req.body, 4 * 1024);
  if (!sizeCheck.ok) {
    return res.status(sizeCheck.status).json({
      success: false,
      code: sizeCheck.code,
      message: sizeCheck.message
    });
  }

  const emailCheck = validateNonEmptyString(req.body.email, 'email', {
    maxLen: 254,
    pattern: EMAIL_REGEX
  });
  if (!emailCheck.ok) {
    return res.status(400).json({
      success: false,
      code: 'INVALID_EMAIL',
      message: emailCheck.message
    });
  }

  const hashCheck = validateNonEmptyString(req.body.passwordHash, 'passwordHash', {
    maxLen: 128
  });
  if (!hashCheck.ok) {
    return res.status(400).json({
      success: false,
      code: 'INVALID_PASSWORD_HASH',
      message: hashCheck.message
    });
  }

  const cleanEmail = emailCheck.value.toLowerCase();
  const passwordHash = hashCheck.value;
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

  function constantTimeEquals(a, b) {
    const bufA = Buffer.from(String(a || ''), 'utf8');
    const bufB = Buffer.from(String(b || ''), 'utf8');
    if (bufA.length !== bufB.length) return false;
    return crypto.timingSafeEqual(bufA, bufB);
  }

  if (accounts[cleanEmail] && constantTimeEquals(passwordHash, validHash)) {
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
