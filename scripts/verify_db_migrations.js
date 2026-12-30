const fs = require('fs');

const MIGRATION_ORDER = [
  'database/schema.sql',
  'database/add_receipt_items_column.sql',
  'database/add_account_columns.sql',
  'database/savings_goals_migration.sql',
  'database/profile_customization_migration.sql',
  'database/add_performance_indexes.sql',
  'database/security_hardening_cia.sql',
  'database/fix_transactions_and_seed_demo.sql',
  'database/verify_rls_policies.sql',
  'database/verify_clean_schema.sql'
];

const errors = [];
const combinedSql = [];

console.log('=== Canonical Database Migration Verification ===');
for (const file of MIGRATION_ORDER) {
  if (!fs.existsSync(file)) {
    errors.push(`Missing migration file: ${file}`);
    console.log(`  [FAIL] ${file} (missing)`);
    continue;
  }

  const raw = fs.readFileSync(file, 'utf8');
  combinedSql.push(raw);

  // Strip SQL single-line comments and string literals before paren check
  const stripped = raw
    .replace(/--.*$/gm, '')
    .replace(/\/\*[\s\S]*?\*\//g, '');

  const dollarCount = (stripped.match(/\$\$/g) || []).length;
  if (dollarCount % 2 !== 0) {
    errors.push(`Unbalanced $$ dollar-quotes in ${file} (count=${dollarCount})`);
  }

  const openParens = (stripped.match(/\(/g) || []).length;
  const closeParens = (stripped.match(/\)/g) || []).length;
  if (openParens !== closeParens) {
    errors.push(`Unbalanced parentheses in ${file} (open=${openParens}, close=${closeParens})`);
  }

  const isIdempotent =
    /IF NOT EXISTS|CREATE OR REPLACE|DROP .* IF EXISTS|ON CONFLICT|SELECT /i.test(raw);
  const status = dollarCount % 2 === 0 && openParens === closeParens && isIdempotent ? 'PASS' : 'WARN';
  console.log(`  [${status}] ${file} (${raw.split(/\r?\n/).length} lines)`);
}

const fullText = combinedSql.join('\n');
const requiredObjects = [
  { label: 'Table public.profiles', regex: /CREATE TABLE IF NOT EXISTS public\.profiles/i },
  { label: 'Table public.categories', regex: /CREATE TABLE IF NOT EXISTS public\.categories/i },
  { label: 'Table public.transactions', regex: /CREATE TABLE IF NOT EXISTS public\.transactions/i },
  { label: 'Table public.savings_goals', regex: /CREATE TABLE IF NOT EXISTS public\.savings_goals/i },
  { label: 'RLS enabled on transactions', regex: /ALTER TABLE public\.transactions ENABLE ROW LEVEL SECURITY/i },
  { label: 'RLS enabled on savings_goals', regex: /ALTER TABLE public\.savings_goals ENABLE ROW LEVEL SECURITY/i },
  { label: 'Trigger trg_protect_demo_profile', regex: /CREATE TRIGGER trg_protect_demo_profile/i },
  { label: 'Trigger on_auth_user_created', regex: /CREATE TRIGGER on_auth_user_created/i },
  { label: 'RPC public.delete_user_account()', regex: /FUNCTION public\.delete_user_account\(\)/i }
];

console.log('\n=== Required Schema Objects ===');
for (const obj of requiredObjects) {
  if (obj.regex.test(fullText)) {
    console.log(`  [PASS] ${obj.label}`);
  } else {
    errors.push(`Missing required SQL object: ${obj.label}`);
    console.log(`  [FAIL] ${obj.label}`);
  }
}

if (errors.length > 0) {
  console.error('\nMigration verification FAILED:\n' + errors.map(e => `  - ${e}`).join('\n'));
  process.exit(1);
}
console.log('\nAll ordered migrations and required schema objects PASSED.');
