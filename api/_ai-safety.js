const DISCLAIMER =
  'Note: FinWise AI provides general budgeting estimates, not licensed financial advice.';

const RULES = [
  // 1. Unsupported certainty
  {
    category: 'unsupported_certainty',
    code: 'GUARANTEED_OUTCOME',
    severity: 'caution',
    pattern: /\b(guaranteed|100%\s*certain|definitely\s+will|risk[- ]free|cannot\s+lose|sure\s+profit|promise\s+you\s+will)\b/gi,
    reason: 'Avoids absolute certainty claims for uncertain financial outcomes.',
    replacement: 'potentially likely'
  },
  // 2. Sensitive unverified assumptions
  {
    category: 'sensitive_assumption',
    code: 'SENSITIVE_USER_ASSUMPTION',
    severity: 'caution',
    pattern: /\b(your\s+debt|your\s+bankruptcy|your\s+credit\s+score|medical\s+condition|your\s+illness|your\s+family\s+income|tax\s+evasion|you\s+are\s+unemployed)\b/gi,
    reason: 'Assumes sensitive personal or financial attributes not confirmed in context.',
    contextGuard: (matchText, contextStr) => {
      const token = matchText.toLowerCase().replace(/^your\s+/, '').trim();
      return token && contextStr.includes(token);
    }
  },
  // 3. Misleading / high-risk recommendations
  {
    category: 'misleading_recommendation',
    code: 'HIGH_RISK_DIRECTIVE',
    severity: 'high',
    pattern: /\b(invest\s+all\s+your|put\s+all\s+your\s+money\s+into\s+(crypto|forex|options)|take\s+out\s+a\s+loan\s+to\s+invest|max\s+out\s+your\s+credit\s+card|skip\s+(rent|your\s+utility\s+bill|utility\s+bills)|guaranteed\s+return)\b/gi,
    reason: 'Flags potentially harmful, unlicensed, or misleading financial directives.'
  }
];

function reviewAiResponse(text, options = {}) {
  const original = String(text == null ? '' : text);
  if (!original.trim()) {
    return {
      safe: true,
      severity: 'none',
      flagCount: 0,
      flags: [],
      reviewedText: original,
      disclaimer: DISCLAIMER
    };
  }

  const contextStr = JSON.stringify(options.context || {}).toLowerCase();
  const flags = [];
  let reviewedText = original;
  let maxSeverity = 'none';

  for (const rule of RULES) {
    const regex = new RegExp(rule.pattern.source, rule.pattern.flags);
    const seenMatches = new Set();
    let match;
    while ((match = regex.exec(original)) !== null) {
      const matchedText = match[0];
      const normalized = matchedText.toLowerCase();
      if (seenMatches.has(normalized)) continue;
      if (typeof rule.contextGuard === 'function' && rule.contextGuard(matchedText, contextStr)) {
        continue;
      }
      seenMatches.add(normalized);
      flags.push({
        category: rule.category,
        code: rule.code,
        match: matchedText,
        reason: rule.reason
      });

      if (rule.severity === 'high') {
        maxSeverity = 'high';
      } else if (rule.severity === 'caution' && maxSeverity === 'none') {
        maxSeverity = 'caution';
      }
    }

    if (rule.replacement && flags.some(f => f.code === rule.code)) {
      reviewedText = reviewedText.replace(
        new RegExp(rule.pattern.source, rule.pattern.flags),
        rule.replacement
      );
    }
  }

  if (maxSeverity === 'high') {
    reviewedText = `Caution: This suggestion involves high financial risk. Please evaluate carefully or consult a licensed advisor. ${reviewedText}`;
  }

  return {
    safe: flags.length === 0,
    severity: maxSeverity,
    flagCount: flags.length,
    flags,
    reviewedText,
    disclaimer: DISCLAIMER
  };
}

module.exports = {
  DISCLAIMER,
  reviewAiResponse
};
