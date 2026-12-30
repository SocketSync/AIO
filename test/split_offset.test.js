const test = require('node:test');
const assert = require('node:assert/strict');
const SplitOffset = require('../split-offset.js');
const TripGroups = require('../trip-groups.js');

function createMemoryStorage(initial = {}) {
  const store = new Map(Object.entries(initial));
  return {
    getItem(k) {
      return store.has(k) ? store.get(k) : null;
    },
    setItem(k, v) {
      store.set(k, String(v));
    },
    removeItem(k) {
      store.delete(k);
    }
  };
}

test('evaluateExpression safely parses arithmetic formulas and rejects unsafe input', () => {
  assert.deepEqual(
    { ok: true, value: 9.28, hasOperator: true },
    (({ ok, value, hasOperator }) => ({ ok, value, hasOperator }))(SplitOffset.evaluateExpression('8*1.16'))
  );
  assert.equal(SplitOffset.evaluateExpression('320 / 8').value, 40);
  assert.equal(SplitOffset.evaluateExpression('(10 + 5) * 1.06').value, 15.9);
  assert.equal(SplitOffset.evaluateExpression('8 × 1.16 + 12').value, 21.28);
  assert.equal(SplitOffset.evaluateExpression('42.50').hasOperator, false);
  assert.equal(SplitOffset.evaluateExpression('10/0').ok, false);
  assert.equal(SplitOffset.evaluateExpression('alert(1)').ok, false);
  assert.equal(SplitOffset.evaluateExpression('process.exit()').ok, false);
  assert.equal(SplitOffset.evaluateExpression('').ok, false);
});

test('parsePaybackEntries splits 8+12+6 and 8*1.16+12 cleanly', () => {
  const p1 = SplitOffset.parsePaybackEntries('8+12+6');
  assert.equal(p1.ok, true);
  assert.equal(p1.total, 26);
  assert.deepEqual(
    p1.entries.map((e) => e.amount),
    [8, 12, 6]
  );

  const p2 = SplitOffset.parsePaybackEntries('8*1.16+12');
  assert.equal(p2.ok, true);
  assert.equal(p2.total, 21.28);
  assert.equal(p2.entries.length, 2);
  assert.equal(p2.entries[0].amount, 9.28);
  assert.equal(p2.entries[0].expr, '8*1.16');
  assert.equal(p2.entries[1].amount, 12);
  assert.equal(p2.entries[1].expr, '');

  const p3 = SplitOffset.parsePaybackEntries('40-11');
  assert.equal(p3.ok, true);
  assert.equal(p3.total, 29);
  assert.equal(p3.entries.length, 1);

  assert.equal(SplitOffset.parsePaybackEntries('0').ok, false);
});

test('40 paid minus 8+12+6 payback equals net 14, then +3 updates to 11', () => {
  const storage = createMemoryStorage({ finwise_user_email: 'kwei@finwise.app' });
  SplitOffset.setStorage(storage);

  const tx = { id: 'tx-sushi', type: 'expense', amount: 40, description: 'Sushi Mentai', date: '2026-12-30' };
  const added = SplitOffset.appendPaybacksToTx(tx, '8+12+6');
  assert.equal(added.ok, true);
  assert.equal(added.addedTotal, 26);

  const s1 = SplitOffset.computeTxNetSummary(tx);
  assert.equal(s1.paidAmount, 40);
  assert.equal(s1.receivedTotal, 26);
  assert.equal(s1.netAmount, 14);
  assert.equal(s1.hasOffset, true);

  SplitOffset.appendPaybacksToTx(tx, '3');
  const s2 = SplitOffset.computeTxNetSummary(tx);
  assert.equal(s2.receivedTotal, 29);
  assert.equal(s2.netAmount, 11);

  const view = SplitOffset.computeViewPaybackSummary([
    tx,
    { id: 'tx-coffee', type: 'expense', amount: 10, description: 'Coffee', date: '2026-12-30' },
    { id: 'tx-salary', type: 'income', amount: 3000, description: 'Salary', date: '2026-12-01' }
  ]);
  assert.deepEqual(view, {
    grossExpense: 50,
    totalReceived: 29,
    netExpense: 21,
    offsetTxCount: 1
  });
});

test('equal split (320 / 8) tracks expected and pending amounts accurately', () => {
  const storage = createMemoryStorage({ finwise_user_email: 'kwei@finwise.app' });
  SplitOffset.setStorage(storage);

  const tx = { id: 'tx-gathering', type: 'expense', amount: 320, description: 'Year-end Dinner', date: '2026-12-30' };
  SplitOffset.saveRecordForTx(tx, {
    mode: 'equal',
    peopleCount: 8,
    entries: []
  });

  const s1 = SplitOffset.computeTxNetSummary(tx);
  assert.equal(s1.equalShare, 40);
  assert.equal(s1.expectedFromOthers, 280);
  assert.equal(s1.pendingFromOthers, 280);
  assert.equal(s1.netAmount, 320);

  SplitOffset.appendPaybacksToTx(tx, '40+40+40');
  const s2 = SplitOffset.computeTxNetSummary(tx);
  assert.equal(s2.receivedTotal, 120);
  assert.equal(s2.pendingFromOthers, 160);
  assert.equal(s2.netAmount, 200);
});

test('signature fallback promotes local temp ID to Supabase UUID and integrates with Trip Groups', () => {
  const storage = createMemoryStorage({ finwise_user_email: 'kwei@finwise.app' });
  SplitOffset.setStorage(storage);
  TripGroups.setStorage(storage);

  const localTx = { id: 'local_999', type: 'expense', amount: 100, description: 'Group Rail Pass', date: '2027-01-05' };
  SplitOffset.appendPaybacksToTx(localTx, '50');
  const trip = TripGroups.createTrip({ name: 'Japan27' });
  TripGroups.linkTransaction(localTx, trip.id);

  const cloudTx = { id: 'aaaaaaaa-bbbb-4ccc-8ddd-eeeeeeeeeeee', type: 'expense', amount: 100, description: 'Group Rail Pass', date: '2027-01-05' };
  assert.equal(SplitOffset.getEffectiveExpenseAmount(cloudTx), 50);
  assert.equal(SplitOffset.loadState().records[cloudTx.id].entries[0].amount, 50);

  const stats = TripGroups.computeTripStats(trip.id, [cloudTx], undefined, (t) => SplitOffset.getEffectiveExpenseAmount(t));
  assert.equal(stats.total, 50);
});

test('syncFromSupabase merges cloud offsets, uploads local-only UUID offsets, and falls back on missing table', async () => {
  const storage = createMemoryStorage({ finwise_user_email: 'kwei@finwise.app' });
  SplitOffset.setStorage(storage);

  const userId = '00000000-0000-4000-8000-000000000001';
  const localUuid = '44444444-5555-4666-8777-888888888888';
  const cloudUuid = '55555555-6666-4777-8888-999999999999';
  SplitOffset.appendPaybacksToTx({ id: localUuid, type: 'expense', amount: 40, description: 'Dinner', date: '2026-12-30' }, '29');

  const upserted = [];
  const fakeClient = {
    from() {
      return {
        select() {
          return {
            async eq() {
              return {
                data: [
                  {
                    transaction_id: cloudUuid,
                    mode: 'equal',
                    people_count: 8,
                    entries: [{ id: 'pb_c1', amount: 40, expr: '', note: '', addedAt: '2026-12-30T00:00:00Z' }]
                  }
                ],
                error: null
              };
            }
          };
        },
        async upsert(rows) {
          upserted.push(...(Array.isArray(rows) ? rows : [rows]));
          return { error: null };
        },
        delete() {
          return { eq() { return { async eq() { return { error: null }; } }; } };
        }
      };
    }
  };

  const res = await SplitOffset.syncFromSupabase(fakeClient, userId);
  assert.equal(res.synced, true);
  assert.equal(res.recordsCount, 2);
  assert.equal(res.pushedRecords, 1);
  assert.equal(upserted[0].transaction_id, localUuid);
  assert.equal(SplitOffset.getEffectiveExpenseAmount({ id: cloudUuid, type: 'expense', amount: 320 }), 280);

  const missingClient = {
    from() {
      return {
        select() {
          return {
            async eq() {
              return { data: null, error: { code: 'PGRST205', message: 'Could not find the table' } };
            }
          };
        }
      };
    }
  };
  const fb = await SplitOffset.syncFromSupabase(missingClient, userId);
  assert.deepEqual(fb, { synced: false, reason: 'table_missing' });
});
