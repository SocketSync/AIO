const test = require('node:test');
const assert = require('node:assert/strict');
const dateRange = require('../report-date-range');

test('AIO-237: resolves This Month, Last 30 Days, Quarter, and YTD presets accurately', () => {
  const ref = new Date(2026, 11, 15); // 2026-12-15

  const thisMonth = dateRange.resolvePresetRange('this_month', ref);
  assert.equal(thisMonth.startDate, '2026-12-01');
  assert.equal(thisMonth.endDate, '2026-12-31');

  const last30 = dateRange.resolvePresetRange('last_30_days', ref);
  assert.equal(last30.startDate, '2026-11-16');
  assert.equal(last30.endDate, '2026-12-15');

  const quarter = dateRange.resolvePresetRange('this_quarter', ref);
  assert.equal(quarter.startDate, '2026-10-01');
  assert.equal(quarter.endDate, '2026-12-31');

  const ytd = dateRange.resolvePresetRange('ytd', ref);
  assert.equal(ytd.startDate, '2026-01-01');
  assert.equal(ytd.endDate, '2026-12-15');
});

test('AIO-237: validates startDate <= endDate and rejects inverted or invalid dates', () => {
  assert.equal(dateRange.validateDateRange('2026-12-01', '2026-12-31').valid, true);
  assert.equal(dateRange.validateDateRange('2026-12-15', '2026-12-15').valid, true);

  const inverted = dateRange.validateDateRange('2026-12-20', '2026-12-10');
  assert.equal(inverted.valid, false);
  assert.equal(inverted.code, 'START_AFTER_END');

  const badCalendar = dateRange.validateDateRange('2026-02-30', '2026-03-01');
  assert.equal(badCalendar.valid, false);
  assert.equal(badCalendar.code, 'INVALID_START_DATE');
});

test('AIO-237: filters transactions inclusively by startDate and endDate', () => {
  const sample = [
    { id: '1', date: '2026-11-30', amount: 10 },
    { id: '2', date: '2026-12-01', amount: 20 },
    { id: '3', date: '2026-12-15', amount: 30 },
    { id: '4', date: '2026-12-31', amount: 40 },
    { id: '5', date: '2027-01-01', amount: 50 }
  ];

  const filtered = dateRange.filterTransactionsByRange(sample, {
    startDate: '2026-12-01',
    endDate: '2026-12-31'
  });

  assert.deepEqual(filtered.map((x) => x.id), ['2', '3', '4']);
  assert.deepEqual(
    dateRange.filterTransactionsByRange(sample, { startDate: '2026-12-31', endDate: '2026-12-01' }),
    []
  );
});
