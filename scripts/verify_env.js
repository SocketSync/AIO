const fs = require('fs');
const path = require('path');

const REQUIRED_TEMPLATE_KEYS = [
  'APP_URL',
  'FINWISE_PUBLIC_URL',
  'SUPABASE_URL',
  'SUPABASE_ANON_KEY',
  'GEMINI_API_KEY',
  'OPENAI_API_KEY',
  'CRON_SECRET',
  'SUPABASE_SERVICE_ROLE_KEY'
];

const RUNTIME_REQUIRED_KEYS = [
  'APP_URL',
  'SUPABASE_URL',
  'SUPABASE_ANON_KEY',
  'GEMINI_API_KEY'
];

const errors = [];

// 1. Verify .env.example contains all required keys
if (!fs.existsSync('.env.example')) {
  errors.push('Missing .env.example file.');
} else {
  const envExample = fs.readFileSync('.env.example', 'utf8');
  for (const key of REQUIRED_TEMPLATE_KEYS) {
    if (!new RegExp(`^${key}=`, 'm').test(envExample)) {
      errors.push(`.env.example is missing key: ${key}`);
    }
  }
  console.log(`[env.example] verified ${REQUIRED_TEMPLATE_KEYS.length} required template keys`);
}

// 2. Verify .gitignore excludes .env files and accounts.json
const gitignore = fs.existsSync('.gitignore') ? fs.readFileSync('.gitignore', 'utf8') : '';
for (const pattern of ['.env', 'accounts.json']) {
  if (!gitignore.includes(pattern)) {
    errors.push(`.gitignore does not ignore ${pattern}`);
  }
}
console.log('[gitignore] verified .env and accounts.json exclusions');

// 3. Scan client source directories for accidental hardcoded private secrets
const secretPatterns = [
  { name: 'Google/Gemini API Key', regex: /AIza[0-9A-Za-z_-]{35}/ },
  { name: 'OpenAI API Key', regex: /sk-[0-9A-Za-z]{20,}/ },
  { name: 'Supabase service_role key', regex: /service_role["']?\s*[:=]\s*["']eyJ[0-9A-Za-z._-]+/i }
];

function walkFiles(dir) {
  if (!fs.existsSync(dir)) return [];
  const results = [];
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      results.push(...walkFiles(full));
    } else if (/\.(dart|html|js|css|json)$/i.test(entry.name)) {
      results.push(full);
    }
  }
  return results;
}

const filesToScan = [
  ...walkFiles('lib'),
  ...walkFiles('public'),
  ...fs.readdirSync('.').filter(f => /\.(html|js)$/i.test(f))
];

let leakCount = 0;
for (const file of filesToScan) {
  const content = fs.readFileSync(file, 'utf8');
  for (const pat of secretPatterns) {
    if (pat.regex.test(content)) {
      leakCount++;
      errors.push(`Potential hardcoded ${pat.name} detected in ${file}`);
    }
  }
}
console.log(`[secrets] scanned ${filesToScan.length} client files, leaks found: ${leakCount}`);

// 4. Optional runtime env presence check (prints SET/MISSING only — never secret values)
if (process.argv.includes('--check-runtime')) {
  console.log('[runtime] checking process.env presence (values redacted):');
  for (const key of RUNTIME_REQUIRED_KEYS) {
    const isSet = Boolean((process.env[key] || '').trim());
    console.log(`  ${key}: ${isSet ? 'SET' : 'MISSING'}`);
    if (!isSet) {
      errors.push(`Runtime env var not set: ${key}`);
    }
  }
}

if (errors.length > 0) {
  console.error('Environment verification FAILED:\n' + errors.map(e => `  - ${e}`).join('\n'));
  process.exit(1);
}
console.log('Environment variable verification PASSED.');
