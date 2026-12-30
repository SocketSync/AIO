const test = require('node:test');
const assert = require('node:assert/strict');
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

test('create, rename, and delete Trip Groups without touching transactions', () => {
  const storage = createMemoryStorage({ finwise_user_email: 'kwei@finwise.app' });
  TripGroups.setStorage(storage);

  const trip = TripGroups.createTrip({ name: 'Japan27', budget: 5000, note: 'Winter trip' });
  assert.equal(trip.name, 'Japan27');
  assert.equal(trip.budget, 5000);
  assert.equal(TripGroups.getTrips().length, 1);

  const updated = TripGroups.updateTrip(trip.id, { name: 'Japan 2027', budget: 6500 });
  assert.equal(updated.name, 'Japan 2027');
  assert.equal(updated.budget, 6500);

  const tx = { id: 'tx-1', type: 'expense', amount: 1200, description: 'AirAsia Flight', date: '2026-12-20' };
  TripGroups.linkTransaction(tx, trip.id);
  assert.equal(TripGroups.resolveTripIdForTx(tx), trip.id);

  const deleted = TripGroups.deleteTrip(trip.id);
  assert.equal(deleted, true);
  assert.equal(TripGroups.getTrips().length, 0);
  assert.equal(TripGroups.resolveTripIdForTx(tx), null);
});

test('multi-month trip aggregation rolls up advance bookings and computes monthly breakdown', () => {
  const storage = createMemoryStorage({ finwise_user_email: 'kwei@finwise.app' });
  TripGroups.setStorage(storage);

  const japan = TripGroups.createTrip({ name: 'Japan27', budget: 4000 });
  const allTx = [
    { id: 't1', type: 'expense', amount: 1250.5, description: 'AirAsia Flight to Osaka', date: '2026-11-15' },
    { id: 't2', type: 'expense', amount: 800, description: 'Shinjuku Hotel Deposit', date: '2026-12-05' },
    { id: 't3', type: 'expense', amount: 45, description: 'Lunch at Mamak', date: '2026-12-10' },
    { id: 't4', type: 'expense', amount: 320.25, description: 'JR Pass', date: '2027-01-03' },
    { id: 't5', type: 'income', amount: 3000, description: 'Salary', date: '2026-12-01' }
  ];

  // Pull existing expenses into Japan27
  const res = TripGroups.setTripTransactions(japan.id, allTx, new Set(['t1', 't2', 't4']));
  assert.deepEqual(res, { added: 3, removed: 0 });

  const stats = TripGroups.computeTripStats(japan.id, allTx);
  assert.equal(stats.count, 3);
  assert.equal(stats.total, 2370.75);
  assert.equal(stats.dateSpan, 'Nov 2026 – Jan 2027');
  assert.deepEqual(stats.byMonth, [
    { month: '2026-11', label: 'Nov 2026', total: 1250.5, count: 1 },
    { month: '2026-12', label: 'Dec 2026', total: 800, count: 1 },
    { month: '2027-01', label: 'Jan 2027', total: 320.25, count: 1 }
  ]);

  // December monthly view should still include hotel deposit by default, while exposing breakdown
  const decView = allTx.filter((t) => t.date.startsWith('2026-12'));
  const breakdown = TripGroups.computeViewTripBreakdown(decView);
  assert.deepEqual(breakdown, {
    totalExpense: 845,
    tripExpense: 800,
    nonTripExpense: 45,
    tripTxCount: 1
  });

  // Remove t2 via setTripTransactions
  const res2 = TripGroups.setTripTransactions(japan.id, allTx, new Set(['t1', 't4']));
  assert.deepEqual(res2, { added: 0, removed: 1 });
  assert.equal(TripGroups.computeTripStats(japan.id, allTx).total, 1570.75);
});

test('signature fallback promotes local temp ID to confirmed Supabase UUID', () => {
  const storage = createMemoryStorage({ finwise_user_email: 'kwei@finwise.app' });
  TripGroups.setStorage(storage);

  const trip = TripGroups.createTrip({ name: 'Japan27' });
  const localTx = { id: 'local_1735000000', type: 'expense', amount: 480.9, description: 'Airport Express', date: '2027-01-12' };
  TripGroups.linkTransaction(localTx, trip.id);

  // Supabase returns confirmed UUID on reload
  const cloudTx = { id: '11111111-2222-4333-8444-555555555555', type: 'expense', amount: 480.9, description: 'Airport Express', date: '2027-01-12' };
  assert.equal(TripGroups.resolveTripIdForTx(cloudTx), trip.id);
  assert.equal(TripGroups.loadState().links[cloudTx.id], trip.id);
});

test('syncFromSupabase merges cloud rows, pushes local-only items, and falls back gracefully on missing tables', async () => {
  const storage = createMemoryStorage({ finwise_user_email: 'kwei@finwise.app' });
  TripGroups.setStorage(storage);

  const userId = '00000000-0000-4000-8000-000000000001';
  const localTrip = TripGroups.createTrip({ id: 'trip_local_1', name: 'Japan27', budget: 5000 });
  const localTxUuid = '22222222-3333-4444-8555-666666666666';
  TripGroups.linkTransaction({ id: localTxUuid, type: 'expense', amount: 500, description: 'Flight', date: '2026-12-30' }, localTrip.id);

  const pushed = { trip_groups: [], trip_group_transactions: [] };
  const fakeClient = {
    from(table) {
      return {
        select() {
          return {
            async eq() {
              if (table === 'trip_groups') {
                return { data: [{ id: 'trip_cloud_1', name: 'Bali27', budget: 2500, note: 'Beach' }], error: null };
              }
              return {
                data: [{ transaction_id: '33333333-4444-4555-8666-777777777777', trip_id: 'trip_cloud_1' }],
                error: null
              };
            }
          };
        },
        async upsert(rows) {
          pushed[table].push(...(Array.isArray(rows) ? rows : [rows]));
          return { error: null };
        },
        delete() {
          return { eq() { return { async eq() { return { error: null }; } }; } };
        }
      };
    }
  };

  const syncRes = await TripGroups.syncFromSupabase(fakeClient, userId);
  assert.equal(syncRes.synced, true);
  assert.equal(syncRes.tripsCount, 2);
  assert.equal(syncRes.pushedTrips, 1);
  assert.equal(syncRes.pushedLinks, 1);
  assert.equal(pushed.trip_groups[0].id, 'trip_local_1');
  assert.equal(pushed.trip_group_transactions[0].transaction_id, localTxUuid);
  assert.ok(TripGroups.getTripById('trip_cloud_1'));

  // Missing table (PGRST205) should fall back cleanly without throwing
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
  const fallbackRes = await TripGroups.syncFromSupabase(missingClient, userId);
  assert.deepEqual(fallbackRes, { synced: false, reason: 'table_missing' });
});
