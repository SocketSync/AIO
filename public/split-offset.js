/**
 * FinWise Split / Payback Offset & Built-in Formula Calculator
 * Additive, non-destructive helper module for Transactions:
 * - Safe recursive-descent math parser (no eval / no Function)
 * - Supports expressions like "8*1.16", "320/8", "(10+5)*1.06"
 * - Supports multi-entry payback input like "8+12+6" or "8*1.16+12"
 * - Tracks per-transaction received paybacks & optional equal-split headcount
 */
(function (root, factory) {
  const api = factory(root);
  if (typeof module !== 'undefined' && module.exports) {
    module.exports = api;
  }
  if (typeof root !== 'undefined') {
    root.FinWiseSplitOffset = api;
  }
})(typeof window !== 'undefined' ? window : globalThis, function (root) {
  'use strict';

  const STORAGE_PREFIX = 'finwise_split_offsets_v1_';
  const MAX_EXPR_LENGTH = 120;
  const UUID_REGEX = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

  let customStorage = null;
  let cloudClient = null;
  let cloudUserId = null;
  let cloudDisabled = false;

  function isValidUUID(id) {
    return typeof id === 'string' && UUID_REGEX.test(id);
  }

  function isMissingTableError(error) {
    if (!error) return false;
    const code = String(error.code || '');
    const msg = String(error.message || '').toLowerCase();
    return code === '42P01' || code === 'PGRST205' || msg.includes('does not exist') || msg.includes('could not find the table');
  }

  function configureCloud(client, userId) {
    if (cloudClient !== client || cloudUserId !== userId) {
      cloudDisabled = false;
    }
    cloudClient = client || null;
    cloudUserId = isValidUUID(userId) ? userId : null;
  }

  function canSyncCloud() {
    return Boolean(!cloudDisabled && cloudClient && isValidUUID(cloudUserId));
  }

  function safeCloudCall(promiseFn) {
    if (!canSyncCloud()) return;
    try {
      const p = promiseFn(cloudClient, cloudUserId);
      if (p && typeof p.then === 'function') {
        p.then(function (res) {
          if (res && res.error && isMissingTableError(res.error)) {
            cloudDisabled = true;
          }
        }).catch(function () { });
      }
    } catch (_) { }
  }

  function cloudUpsertOffset(txId, record) {
    if (!isValidUUID(txId) || !record) return;
    safeCloudCall(function (client, userId) {
      return client.from('transaction_split_offsets').upsert({
        transaction_id: String(txId),
        user_id: userId,
        mode: record.mode === 'equal' ? 'equal' : 'payback',
        people_count: record.mode === 'equal' ? Math.max(2, parseInt(record.peopleCount, 10) || 2) : 1,
        entries: Array.isArray(record.entries) ? record.entries : []
      });
    });
  }

  function cloudDeleteOffset(txId) {
    if (!isValidUUID(txId)) return;
    safeCloudCall(function (client, userId) {
      return client.from('transaction_split_offsets').delete().eq('transaction_id', String(txId)).eq('user_id', userId);
    });
  }

  async function syncFromSupabase(client, userId, userKey) {
    if (client || userId) {
      configureCloud(client, userId);
    }
    if (!canSyncCloud()) {
      return { synced: false, reason: 'unavailable' };
    }
    try {
      const res = await cloudClient
        .from('transaction_split_offsets')
        .select('transaction_id, mode, people_count, entries, updated_at')
        .eq('user_id', cloudUserId);
      if (isMissingTableError(res && res.error)) {
        cloudDisabled = true;
        return { synced: false, reason: 'table_missing' };
      }
      if (res && res.error) {
        return { synced: false, reason: 'error' };
      }

      const local = loadState(userKey);
      const cloudRows = Array.isArray(res.data) ? res.data : [];
      const mergedRecords = Object.assign({}, local.records);
      const cloudIdSet = new Set();

      cloudRows.forEach(function (row) {
        if (!row || !row.transaction_id) return;
        const normalized = normalizeRecord({
          mode: row.mode,
          peopleCount: row.people_count,
          entries: row.entries,
          updatedAt: row.updated_at
        });
        if (normalized) {
          const txId = String(row.transaction_id);
          mergedRecords[txId] = normalized;
          cloudIdSet.add(txId);
        }
      });

      const localToPush = [];
      Object.keys(local.records).forEach(function (txId) {
        if (!cloudIdSet.has(txId) && isValidUUID(txId)) {
          const rec = local.records[txId];
          localToPush.push({
            transaction_id: txId,
            user_id: cloudUserId,
            mode: rec.mode,
            people_count: rec.mode === 'equal' ? Math.max(2, parseInt(rec.peopleCount, 10) || 2) : 1,
            entries: Array.isArray(rec.entries) ? rec.entries : []
          });
        }
      });

      saveState({
        records: mergedRecords,
        sigRecords: local.sigRecords
      }, userKey);

      if (localToPush.length > 0) {
        await cloudClient.from('transaction_split_offsets').upsert(localToPush);
      }

      return {
        synced: true,
        recordsCount: Object.keys(mergedRecords).length,
        pushedRecords: localToPush.length
      };
    } catch (_) {
      return { synced: false, reason: 'network_error' };
    }
  }

  function setStorage(storage) {
    customStorage = storage || null;
  }

  function getStorage() {
    if (customStorage) return customStorage;
    try {
      if (root && root.localStorage) return root.localStorage;
      if (typeof localStorage !== 'undefined') return localStorage;
    } catch (_) { }
    return null;
  }

  function round2(value) {
    const num = Number(value);
    if (!Number.isFinite(num)) return 0;
    return Math.round(num * 100) / 100;
  }

  function escapeHtml(str) {
    return String(str == null ? '' : str).replace(/[&<>"']/g, function (m) {
      return {
        '&': '&amp;',
        '<': '&lt;',
        '>': '&gt;',
        '"': '&quot;',
        "'": '&#39;'
      }[m];
    });
  }

  function sanitizeUserKey(rawKey) {
    const storage = getStorage();
    let key = rawKey;
    if (!key && storage) {
      try {
        key = storage.getItem('finwise_user_email') || storage.getItem('finwise_user_id') || 'default_user';
      } catch (_) {
        key = 'default_user';
      }
    }
    const clean = String(key || 'default_user').toLowerCase().trim().replace(/[^a-z0-9]/g, '_');
    return clean || 'default_user';
  }

  function getStorageKey(userKey) {
    return STORAGE_PREFIX + sanitizeUserKey(userKey);
  }

  function normalizeMathText(raw) {
    return String(raw == null ? '' : raw)
      .replace(/[×xX]/g, '*')
      .replace(/÷/g, '/')
      .replace(/[−–—]/g, '-')
      .replace(/,/g, '')
      .replace(/\s+/g, '');
  }

  /**
   * Safe recursive-descent arithmetic parser.
   * Supports +, -, *, /, parentheses, decimals, and unary +/-.
   */
  function evaluateExpression(rawInput) {
    const raw = String(rawInput == null ? '' : rawInput).trim();
    if (!raw) {
      return { ok: false, error: 'Enter a number or formula.' };
    }
    if (raw.length > MAX_EXPR_LENGTH) {
      return { ok: false, error: 'Expression is too long.' };
    }

    const expr = normalizeMathText(raw);
    if (!expr) {
      return { ok: false, error: 'Enter a number or formula.' };
    }
    if (!/^[0-9+\-*/().]+$/.test(expr)) {
      return { ok: false, error: 'Only numbers and + - * / ( ) are allowed.' };
    }

    const hasOperator = /[+\-*/()]/.test(expr);
    let pos = 0;

    function peek() {
      return pos < expr.length ? expr[pos] : '';
    }

    function parseNumber() {
      const start = pos;
      let dotCount = 0;
      while (pos < expr.length && (/[0-9.]/.test(expr[pos]))) {
        if (expr[pos] === '.') {
          dotCount += 1;
          if (dotCount > 1) {
            throw new Error('Invalid number format.');
          }
        }
        pos += 1;
      }
      const token = expr.slice(start, pos);
      if (!token || token === '.') {
        throw new Error('Expected a number.');
      }
      const value = Number(token);
      if (!Number.isFinite(value)) {
        throw new Error('Number out of range.');
      }
      return value;
    }

    function parsePrimary() {
      const ch = peek();
      if (ch === '(') {
        pos += 1;
        const inner = parseExpr();
        if (peek() !== ')') {
          throw new Error('Missing closing parenthesis.');
        }
        pos += 1;
        return inner;
      }
      return parseNumber();
    }

    function parseFactor() {
      const ch = peek();
      if (ch === '+') {
        pos += 1;
        return parseFactor();
      }
      if (ch === '-') {
        pos += 1;
        return -parseFactor();
      }
      return parsePrimary();
    }

    function parseTerm() {
      let left = parseFactor();
      while (pos < expr.length) {
        const op = peek();
        if (op !== '*' && op !== '/') break;
        pos += 1;
        const right = parseFactor();
        if (op === '*') {
          left *= right;
        } else {
          if (Math.abs(right) < 1e-12) {
            throw new Error('Cannot divide by zero.');
          }
          left /= right;
        }
        if (!Number.isFinite(left)) {
          throw new Error('Result out of range.');
        }
      }
      return left;
    }

    function parseExpr() {
      let left = parseTerm();
      while (pos < expr.length) {
        const op = peek();
        if (op !== '+' && op !== '-') break;
        pos += 1;
        const right = parseTerm();
        left = op === '+' ? left + right : left - right;
        if (!Number.isFinite(left)) {
          throw new Error('Result out of range.');
        }
      }
      return left;
    }

    try {
      const value = parseExpr();
      if (pos !== expr.length) {
        return { ok: false, error: 'Invalid expression syntax.' };
      }
      if (!Number.isFinite(value)) {
        return { ok: false, error: 'Invalid numeric result.' };
      }
      return {
        ok: true,
        rawValue: value,
        value: round2(value),
        hasOperator: hasOperator
      };
    } catch (err) {
      return { ok: false, error: err && err.message ? err.message : 'Invalid expression.' };
    }
  }

  function generateEntryId() {
    if (root && root.crypto && typeof root.crypto.randomUUID === 'function') {
      return 'pb_' + root.crypto.randomUUID().slice(0, 8);
    }
    return 'pb_' + Date.now().toString(36) + '_' + Math.random().toString(36).slice(2, 6);
  }

  function splitTopLevelPlus(str) {
    const parts = [];
    let depth = 0;
    let current = '';
    for (let i = 0; i < str.length; i += 1) {
      const ch = str[i];
      if (ch === '(') depth += 1;
      else if (ch === ')' && depth > 0) depth -= 1;

      if (ch === '+' && depth === 0) {
        parts.push(current.trim());
        current = '';
      } else {
        current += ch;
      }
    }
    parts.push(current.trim());
    return parts.filter(function (p) { return p.length > 0; });
  }

  /**
   * Parses payback input into 1 or more positive entries.
   * Examples:
   * - "8+12+6" -> [8.00, 12.00, 6.00]
   * - "8*1.16+12" -> [9.28 (expr "8*1.16"), 12.00]
   * - "(8+12)*1.16" -> [23.20 (expr "(8+12)*1.16")]
   * - "40-11" -> [29.00 (expr "40-11")]
   */
  function parsePaybackEntries(rawInput, note) {
    const raw = String(rawInput == null ? '' : rawInput).trim();
    if (!raw) {
      return { ok: false, error: 'Enter a payback amount.', entries: [], total: 0 };
    }
    const cleanNote = String(note || '').trim().slice(0, 80);
    const nowIso = new Date().toISOString();

    const segments = splitTopLevelPlus(raw);
    if (segments.length >= 2) {
      const parsedEntries = [];
      let allPositiveOk = true;
      for (let i = 0; i < segments.length; i += 1) {
        const seg = segments[i];
        const res = evaluateExpression(seg);
        if (!res.ok || res.value <= 0) {
          allPositiveOk = false;
          break;
        }
        parsedEntries.push({
          id: generateEntryId(),
          amount: res.value,
          expr: res.hasOperator ? seg.replace(/\s+/g, '') : '',
          note: cleanNote,
          addedAt: nowIso
        });
      }
      if (allPositiveOk && parsedEntries.length >= 2) {
        const total = parsedEntries.reduce(function (s, e) { return round2(s + e.amount); }, 0);
        return { ok: true, entries: parsedEntries, total: total };
      }
    }

    const whole = evaluateExpression(raw);
    if (!whole.ok) {
      return { ok: false, error: whole.error, entries: [], total: 0 };
    }
    if (whole.value <= 0) {
      return { ok: false, error: 'Payback amount must be greater than 0.', entries: [], total: 0 };
    }
    return {
      ok: true,
      entries: [
        {
          id: generateEntryId(),
          amount: whole.value,
          expr: whole.hasOperator ? raw.replace(/\s+/g, '') : '',
          note: cleanNote,
          addedAt: nowIso
        }
      ],
      total: whole.value
    };
  }

  function buildTxSignature(tx) {
    if (!tx || typeof tx !== 'object') return '';
    const desc = String(tx.description || tx.title || '')
      .replace(/\n?\[\[fw_acc:.*?\]\]/g, '')
      .toLowerCase()
      .trim()
      .replace(/\s+/g, ' ');
    const amount = round2(tx.amount).toFixed(2);
    const date = String(tx.date || tx.transaction_date || '').slice(0, 10);
    if (!date) return '';
    return desc + '|' + amount + '|' + date;
  }

  function normalizeRecord(raw) {
    if (!raw || typeof raw !== 'object') return null;
    const mode = raw.mode === 'equal' ? 'equal' : 'payback';
    const rawPeople = parseInt(raw.peopleCount, 10);
    const peopleCount = Number.isFinite(rawPeople) && rawPeople >= 2 ? Math.min(rawPeople, 99) : (mode === 'equal' ? 2 : 1);
    const entries = Array.isArray(raw.entries)
      ? raw.entries
          .filter(function (e) { return e && typeof e === 'object' && Number(e.amount) > 0; })
          .map(function (e) {
            return {
              id: String(e.id || generateEntryId()),
              amount: round2(e.amount),
              expr: String(e.expr || '').trim().slice(0, 60),
              note: String(e.note || '').trim().slice(0, 80),
              addedAt: String(e.addedAt || new Date().toISOString())
            };
          })
      : [];

    if (mode !== 'equal' && entries.length === 0) {
      return null;
    }

    return {
      mode: mode,
      peopleCount: mode === 'equal' ? peopleCount : 1,
      entries: entries,
      updatedAt: String(raw.updatedAt || new Date().toISOString())
    };
  }

  function normalizeState(raw) {
    const base = raw && typeof raw === 'object' ? raw : {};
    const records = {};
    if (base.records && typeof base.records === 'object') {
      Object.keys(base.records).forEach(function (txId) {
        const rec = normalizeRecord(base.records[txId]);
        if (rec) records[String(txId)] = rec;
      });
    }
    const sigRecords = {};
    if (base.sigRecords && typeof base.sigRecords === 'object') {
      Object.keys(base.sigRecords).forEach(function (sig) {
        const rec = normalizeRecord(base.sigRecords[sig]);
        if (rec) sigRecords[String(sig)] = rec;
      });
    }
    return { records: records, sigRecords: sigRecords };
  }

  function loadState(userKey) {
    const storage = getStorage();
    if (!storage) return { records: {}, sigRecords: {} };
    try {
      const raw = storage.getItem(getStorageKey(userKey));
      if (!raw) return { records: {}, sigRecords: {} };
      return normalizeState(JSON.parse(raw));
    } catch (_) {
      return { records: {}, sigRecords: {} };
    }
  }

  function saveState(state, userKey) {
    const clean = normalizeState(state);
    const storage = getStorage();
    if (!storage) return clean;
    try {
      storage.setItem(getStorageKey(userKey), JSON.stringify(clean));
    } catch (_) { }
    return clean;
  }

  function getRecordForTx(tx, userKey) {
    if (!tx || typeof tx !== 'object') return null;
    const state = loadState(userKey);
    const idStr = tx.id != null ? String(tx.id) : '';
    if (idStr && state.records[idStr]) {
      return state.records[idStr];
    }
    const sig = buildTxSignature(tx);
    if (sig && state.sigRecords[sig]) {
      const matched = state.sigRecords[sig];
      if (idStr) {
        state.records[idStr] = matched;
        saveState(state, userKey);
        cloudUpsertOffset(idStr, matched);
      }
      return matched;
    }
    return null;
  }

  function saveRecordForTx(tx, rawRecord, userKey) {
    if (!tx || typeof tx !== 'object') return null;
    const clean = normalizeRecord(rawRecord);
    if (!clean) {
      removeRecordForTx(tx, userKey);
      return null;
    }
    clean.updatedAt = new Date().toISOString();
    const state = loadState(userKey);
    const idStr = tx.id != null ? String(tx.id) : '';
    if (idStr) state.records[idStr] = clean;
    const sig = buildTxSignature(tx);
    if (sig) state.sigRecords[sig] = clean;
    saveState(state, userKey);
    cloudUpsertOffset(idStr, clean);
    return clean;
  }

  function removeRecordForTx(txOrId, userKey) {
    const state = loadState(userKey);
    let changed = false;
    let removedTxId = '';
    if (txOrId && typeof txOrId === 'object') {
      const idStr = txOrId.id != null ? String(txOrId.id) : '';
      removedTxId = idStr;
      if (idStr && state.records[idStr]) {
        delete state.records[idStr];
        changed = true;
      }
      const sig = buildTxSignature(txOrId);
      if (sig && state.sigRecords[sig]) {
        delete state.sigRecords[sig];
        changed = true;
      }
    } else if (txOrId != null) {
      const idStr = String(txOrId);
      removedTxId = idStr;
      if (state.records[idStr]) {
        delete state.records[idStr];
        changed = true;
      }
    }
    if (changed) {
      saveState(state, userKey);
      cloudDeleteOffset(removedTxId);
    }
    return changed;
  }

  function appendPaybacksToTx(tx, rawInput, note, userKey) {
    const parsed = parsePaybackEntries(rawInput, note);
    if (!parsed.ok) return parsed;
    const existing = getRecordForTx(tx, userKey) || {
      mode: 'payback',
      peopleCount: 1,
      entries: []
    };
    const nextRecord = {
      mode: existing.mode,
      peopleCount: existing.peopleCount,
      entries: existing.entries.concat(parsed.entries),
      updatedAt: new Date().toISOString()
    };
    const saved = saveRecordForTx(tx, nextRecord, userKey);
    return { ok: true, entries: parsed.entries, addedTotal: parsed.total, record: saved };
  }

  function computeTxNetSummary(tx, userKey) {
    const paidAmount = round2(tx && tx.amount);
    if (!tx || tx.type !== 'expense') {
      return {
        paidAmount: paidAmount,
        receivedTotal: 0,
        netAmount: paidAmount,
        equalShare: paidAmount,
        expectedFromOthers: 0,
        pendingFromOthers: 0,
        hasOffset: false,
        record: null
      };
    }
    const record = getRecordForTx(tx, userKey);
    if (!record) {
      return {
        paidAmount: paidAmount,
        receivedTotal: 0,
        netAmount: paidAmount,
        equalShare: paidAmount,
        expectedFromOthers: 0,
        pendingFromOthers: 0,
        hasOffset: false,
        record: null
      };
    }
    const receivedTotal = record.entries.reduce(function (s, e) {
      return round2(s + round2(e.amount));
    }, 0);
    const netAmount = round2(Math.max(0, paidAmount - receivedTotal));
    const isEqual = record.mode === 'equal' && record.peopleCount >= 2;
    const equalShare = isEqual ? round2(paidAmount / record.peopleCount) : paidAmount;
    const expectedFromOthers = isEqual ? round2(Math.max(0, paidAmount - equalShare)) : 0;
    const pendingFromOthers = isEqual ? round2(Math.max(0, expectedFromOthers - receivedTotal)) : 0;

    return {
      paidAmount: paidAmount,
      receivedTotal: receivedTotal,
      netAmount: netAmount,
      equalShare: equalShare,
      expectedFromOthers: expectedFromOthers,
      pendingFromOthers: pendingFromOthers,
      hasOffset: receivedTotal > 0 || isEqual,
      record: record
    };
  }

  function getEffectiveExpenseAmount(tx, userKey) {
    if (!tx || tx.type !== 'expense') return round2(tx && tx.amount);
    return computeTxNetSummary(tx, userKey).netAmount;
  }

  function computeViewPaybackSummary(filteredTransactions, userKey) {
    const list = Array.isArray(filteredTransactions) ? filteredTransactions : [];
    let grossExpense = 0;
    let totalReceived = 0;
    let netExpense = 0;
    let offsetTxCount = 0;

    list.forEach(function (tx) {
      if (!tx || tx.type !== 'expense') return;
      const summary = computeTxNetSummary(tx, userKey);
      grossExpense = round2(grossExpense + summary.paidAmount);
      totalReceived = round2(totalReceived + summary.receivedTotal);
      netExpense = round2(netExpense + summary.netAmount);
      if (summary.receivedTotal > 0) {
        offsetTxCount += 1;
      }
    });

    return {
      grossExpense: grossExpense,
      totalReceived: totalReceived,
      netExpense: netExpense,
      offsetTxCount: offsetTxCount
    };
  }

  return {
    STORAGE_PREFIX: STORAGE_PREFIX,
    setStorage: setStorage,
    configureCloud: configureCloud,
    syncFromSupabase: syncFromSupabase,
    getStorageKey: getStorageKey,
    escapeHtml: escapeHtml,
    round2: round2,
    evaluateExpression: evaluateExpression,
    parsePaybackEntries: parsePaybackEntries,
    buildTxSignature: buildTxSignature,
    loadState: loadState,
    saveState: saveState,
    getRecordForTx: getRecordForTx,
    saveRecordForTx: saveRecordForTx,
    removeRecordForTx: removeRecordForTx,
    appendPaybacksToTx: appendPaybacksToTx,
    computeTxNetSummary: computeTxNetSummary,
    getEffectiveExpenseAmount: getEffectiveExpenseAmount,
    computeViewPaybackSummary: computeViewPaybackSummary
  };
});
