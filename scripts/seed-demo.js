#!/usr/bin/env node
/**
 * AIO-267: Deterministic Malaysian (MYR) Demo Dataset Validator & Optional Supabase Seeder
 * Usage:
 *   node scripts/seed-demo.js          # Dry-run: validates dataset & prints summary
 *   node scripts/seed-demo.js --apply  # Seeds Supabase strictly for DEMO_USER_ID
 */

const demo = require('../demo-dataset.js');

async function main() {
  const apply = process.argv.includes('--apply');
  const dataset = demo.buildDemoDataset(new Date());

  // Assert zero [[fw_acc:...]] metadata tags exist in the demo dataset
  const serialized = JSON.stringify(dataset);
  if (serialized.includes('[[fw_acc:')) {
    throw new Error('Sanitization check failed: raw [[fw_acc:...]] tag detected in demo dataset.');
  }

  console.log('FinWise MYR Demo Dataset Summary:');
  console.log(`- Demo User: ${dataset.user.email} (${dataset.user.id})`);
  console.log(`- Transactions: ${dataset.transactions.length} sanitized MYR records across 3 months`);
  console.log(`- Savings Goals: ${dataset.savingsGoals.map((g) => g.goal_name).join(', ')}`);
  console.log(`- Split Bills: ${dataset.splitBills.length} record(s) (${dataset.splitBills[0].merchant})`);

  if (!apply) {
    console.log('\nDry-run complete (zero leakage verified). Pass --apply with SUPABASE_URL & SUPABASE_SERVICE_ROLE_KEY to seed Supabase.');
    return;
  }

  const supabaseUrl = (process.env.SUPABASE_URL || '').replace(/\/+$/, '');
  const serviceKey = (process.env.SUPABASE_SERVICE_ROLE_KEY || '').trim();
  if (!supabaseUrl || !serviceKey) {
    throw new Error('Missing SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY for --apply mode.');
  }

  const headers = {
    apikey: serviceKey,
    Authorization: `Bearer ${serviceKey}`,
    'Content-Type': 'application/json',
    Prefer: 'return=minimal'
  };

  // Strictly scoped to DEMO_USER_ID — never touches real user rows
  await fetch(`${supabaseUrl}/rest/v1/transactions?user_id=eq.${demo.DEMO_USER_ID}`, {
    method: 'DELETE',
    headers
  });

  const txPayload = dataset.transactions.map((t) => ({
    user_id: demo.DEMO_USER_ID,
    title: t.description,
    amount: t.amount,
    type: t.type,
    category_id: t.category_id,
    account_name: t.account_name,
    account_type: t.account_type,
    transaction_date: `${t.date}T12:00:00Z`,
    notes: t.notes,
    receipt_items: t.receipt_items
  }));

  const insertTx = await fetch(`${supabaseUrl}/rest/v1/transactions`, {
    method: 'POST',
    headers,
    body: JSON.stringify(txPayload)
  });
  if (!insertTx.ok) {
    throw new Error(`Failed to seed demo transactions (HTTP ${insertTx.status})`);
  }

  await fetch(`${supabaseUrl}/rest/v1/savings_goals?user_id=eq.${demo.DEMO_USER_ID}`, {
    method: 'DELETE',
    headers
  });

  const goalPayload = dataset.savingsGoals.map((g) => ({
    user_id: demo.DEMO_USER_ID,
    goal_name: g.goal_name,
    target_amount: g.target_amount,
    current_saved_amount: g.current_saved_amount,
    target_date: g.target_date
  }));

  const insertGoals = await fetch(`${supabaseUrl}/rest/v1/savings_goals`, {
    method: 'POST',
    headers,
    body: JSON.stringify(goalPayload)
  });
  if (!insertGoals.ok) {
    throw new Error(`Failed to seed demo savings goals (HTTP ${insertGoals.status})`);
  }

  console.log('\nSeeded Supabase demo dataset cleanly for DEMO_USER_ID.');
}

main().catch((err) => {
  console.error('Demo seed error:', err.message || err);
  process.exit(1);
});
