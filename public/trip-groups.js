/**
 * FinWise Trip Groups (Additive, Non-Destructive)
 * Lets users group existing and new expense transactions across multiple months
 * under a named trip (e.g. "Japan27") while keeping every expense visible inside
 * both the Transactions page (with monthly totals) and the Trip Group view.
 */
(function (root, factory) {
  const api = factory(root);
  if (typeof module !== 'undefined' && module.exports) {
    module.exports = api;
  }
  if (typeof root !== 'undefined') {
    root.FinWiseTripGroups = api;
  }
})(typeof window !== 'undefined' ? window : globalThis, function (root) {
  'use strict';

  const STORAGE_PREFIX = 'finwise_trip_groups_v1_';
  const MONTH_NAMES = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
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

  function cloudUpsertTrip(trip) {
    if (!trip || !trip.id) return;
    safeCloudCall(function (client, userId) {
      return client.from('trip_groups').upsert({
        id: String(trip.id),
        user_id: userId,
        name: String(trip.name).trim().slice(0, 60),
        budget: trip.budget != null && Number(trip.budget) > 0 ? round2(trip.budget) : null,
        note: String(trip.note || '').trim().slice(0, 200)
      });
    });
  }

  function cloudDeleteTrip(tripId) {
    if (!tripId) return;
    safeCloudCall(function (client, userId) {
      return client.from('trip_groups').delete().eq('id', String(tripId)).eq('user_id', userId);
    });
  }

  function cloudUpsertLink(txId, tripId) {
    if (!isValidUUID(txId) || !tripId) return;
    safeCloudCall(function (client, userId) {
      return client.from('trip_group_transactions').upsert({
        transaction_id: String(txId),
        trip_id: String(tripId),
        user_id: userId
      });
    });
  }

  function cloudDeleteLink(txId) {
    if (!isValidUUID(txId)) return;
    safeCloudCall(function (client, userId) {
      return client.from('trip_group_transactions').delete().eq('transaction_id', String(txId)).eq('user_id', userId);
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
      const [tripsRes, linksRes] = await Promise.all([
        cloudClient.from('trip_groups').select('id, name, budget, note, created_at').eq('user_id', cloudUserId),
        cloudClient.from('trip_group_transactions').select('transaction_id, trip_id').eq('user_id', cloudUserId)
      ]);
      if (isMissingTableError(tripsRes && tripsRes.error) || isMissingTableError(linksRes && linksRes.error)) {
        cloudDisabled = true;
        return { synced: false, reason: 'table_missing' };
      }
      if ((tripsRes && tripsRes.error) || (linksRes && linksRes.error)) {
        return { synced: false, reason: 'error' };
      }

      const local = loadState(userKey);
      const cloudTrips = Array.isArray(tripsRes.data) ? tripsRes.data : [];
      const cloudLinks = Array.isArray(linksRes.data) ? linksRes.data : [];

      const tripMap = new Map();
      cloudTrips.forEach(function (t) {
        if (!t || !t.id || !t.name) return;
        const budgetNum = Number(t.budget);
        tripMap.set(String(t.id), {
          id: String(t.id),
          name: String(t.name).trim().slice(0, 60),
          budget: Number.isFinite(budgetNum) && budgetNum > 0 ? round2(budgetNum) : null,
          note: String(t.note || '').trim().slice(0, 200),
          createdAt: String(t.created_at || new Date().toISOString())
        });
      });

      const localTripsToPush = [];
      local.trips.forEach(function (t) {
        if (!tripMap.has(t.id)) {
          tripMap.set(t.id, t);
          localTripsToPush.push({
            id: t.id,
            user_id: cloudUserId,
            name: t.name,
            budget: t.budget,
            note: t.note || ''
          });
        }
      });

      const mergedLinks = Object.assign({}, local.links);
      const cloudLinkSet = new Set();
      cloudLinks.forEach(function (row) {
        if (!row || !row.transaction_id || !row.trip_id) return;
        const txId = String(row.transaction_id);
        const tripId = String(row.trip_id);
        if (tripMap.has(tripId)) {
          mergedLinks[txId] = tripId;
          cloudLinkSet.add(txId);
        }
      });

      const localLinksToPush = [];
      Object.keys(local.links).forEach(function (txId) {
        const tripId = local.links[txId];
        if (!cloudLinkSet.has(txId) && isValidUUID(txId) && tripMap.has(tripId)) {
          localLinksToPush.push({
            transaction_id: txId,
            trip_id: tripId,
            user_id: cloudUserId
          });
        }
      });

      saveState({
        trips: Array.from(tripMap.values()),
        links: mergedLinks,
        sigLinks: local.sigLinks
      }, userKey);

      if (localTripsToPush.length > 0) {
        await cloudClient.from('trip_groups').upsert(localTripsToPush);
      }
      if (localLinksToPush.length > 0) {
        await cloudClient.from('trip_group_transactions').upsert(localLinksToPush);
      }

      return {
        synced: true,
        tripsCount: tripMap.size,
        linksCount: Object.keys(mergedLinks).length,
        pushedTrips: localTripsToPush.length,
        pushedLinks: localLinksToPush.length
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

  function normalizeState(raw) {
    const base = raw && typeof raw === 'object' ? raw : {};
    const trips = Array.isArray(base.trips)
      ? base.trips
          .filter(function (t) { return t && typeof t === 'object' && t.id && t.name; })
          .map(function (t) {
            const budgetNum = Number(t.budget);
            return {
              id: String(t.id),
              name: String(t.name).trim().slice(0, 60),
              budget: Number.isFinite(budgetNum) && budgetNum > 0 ? round2(budgetNum) : null,
              note: String(t.note || '').trim().slice(0, 200),
              createdAt: String(t.createdAt || new Date().toISOString())
            };
          })
      : [];
    const validTripIds = new Set(trips.map(function (t) { return t.id; }));
    const links = {};
    if (base.links && typeof base.links === 'object') {
      Object.keys(base.links).forEach(function (txId) {
        const tripId = String(base.links[txId] || '');
        if (validTripIds.has(tripId)) links[String(txId)] = tripId;
      });
    }
    const sigLinks = {};
    if (base.sigLinks && typeof base.sigLinks === 'object') {
      Object.keys(base.sigLinks).forEach(function (sig) {
        const tripId = String(base.sigLinks[sig] || '');
        if (validTripIds.has(tripId)) sigLinks[String(sig)] = tripId;
      });
    }
    return { trips: trips, links: links, sigLinks: sigLinks };
  }

  function loadState(userKey) {
    const storage = getStorage();
    if (!storage) return { trips: [], links: {}, sigLinks: {} };
    try {
      const raw = storage.getItem(getStorageKey(userKey));
      if (!raw) return { trips: [], links: {}, sigLinks: {} };
      return normalizeState(JSON.parse(raw));
    } catch (_) {
      return { trips: [], links: {}, sigLinks: {} };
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

  function generateTripId() {
    if (root && root.crypto && typeof root.crypto.randomUUID === 'function') {
      return 'trip_' + root.crypto.randomUUID().slice(0, 8);
    }
    return 'trip_' + Date.now().toString(36) + '_' + Math.random().toString(36).slice(2, 6);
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

  function getTrips(userKey) {
    return loadState(userKey).trips;
  }

  function getTripById(tripId, userKey) {
    if (!tripId) return null;
    const idStr = String(tripId);
    return loadState(userKey).trips.find(function (t) { return t.id === idStr; }) || null;
  }

  function createTrip(input, userKey) {
    const data = input && typeof input === 'object' ? input : {};
    const name = String(data.name || '').trim().slice(0, 60);
    if (!name) {
      throw new Error('Trip name is required.');
    }
    const budgetNum = Number(data.budget);
    const trip = {
      id: data.id ? String(data.id) : generateTripId(),
      name: name,
      budget: Number.isFinite(budgetNum) && budgetNum > 0 ? round2(budgetNum) : null,
      note: String(data.note || '').trim().slice(0, 200),
      createdAt: new Date().toISOString()
    };
    const state = loadState(userKey);
    state.trips.unshift(trip);
    saveState(state, userKey);
    cloudUpsertTrip(trip);
    return trip;
  }

  function updateTrip(tripId, input, userKey) {
    const state = loadState(userKey);
    const idStr = String(tripId || '');
    const idx = state.trips.findIndex(function (t) { return t.id === idStr; });
    if (idx === -1) return null;
    const data = input && typeof input === 'object' ? input : {};
    const name = data.name !== undefined ? String(data.name).trim().slice(0, 60) : state.trips[idx].name;
    if (!name) {
      throw new Error('Trip name is required.');
    }
    let budget = state.trips[idx].budget;
    if (data.budget !== undefined) {
      const budgetNum = Number(data.budget);
      budget = Number.isFinite(budgetNum) && budgetNum > 0 ? round2(budgetNum) : null;
    }
    const note = data.note !== undefined ? String(data.note).trim().slice(0, 200) : state.trips[idx].note;
    state.trips[idx] = {
      id: state.trips[idx].id,
      name: name,
      budget: budget,
      note: note,
      createdAt: state.trips[idx].createdAt
    };
    saveState(state, userKey);
    cloudUpsertTrip(state.trips[idx]);
    return state.trips[idx];
  }

  function deleteTrip(tripId, userKey) {
    const state = loadState(userKey);
    const idStr = String(tripId || '');
    const nextTrips = state.trips.filter(function (t) { return t.id !== idStr; });
    if (nextTrips.length === state.trips.length) return false;
    state.trips = nextTrips;
    Object.keys(state.links).forEach(function (txId) {
      if (state.links[txId] === idStr) delete state.links[txId];
    });
    Object.keys(state.sigLinks).forEach(function (sig) {
      if (state.sigLinks[sig] === idStr) delete state.sigLinks[sig];
    });
    saveState(state, userKey);
    cloudDeleteTrip(idStr);
    return true;
  }

  function resolveTripIdForTx(tx, userKey) {
    if (!tx || typeof tx !== 'object') return null;
    const state = loadState(userKey);
    const validTripIds = new Set(state.trips.map(function (t) { return t.id; }));
    const idStr = tx.id != null ? String(tx.id) : '';
    if (idStr && state.links[idStr] && validTripIds.has(state.links[idStr])) {
      return state.links[idStr];
    }
    const sig = buildTxSignature(tx);
    if (sig && state.sigLinks[sig] && validTripIds.has(state.sigLinks[sig])) {
      const matchedTripId = state.sigLinks[sig];
      if (idStr) {
        state.links[idStr] = matchedTripId;
        saveState(state, userKey);
        cloudUpsertLink(idStr, matchedTripId);
      }
      return matchedTripId;
    }
    return null;
  }

  function linkTransaction(tx, tripId, userKey) {
    if (!tx || typeof tx !== 'object') return null;
    if (!tripId) {
      unlinkTransaction(tx, userKey);
      return null;
    }
    const state = loadState(userKey);
    const idStr = String(tripId);
    const exists = state.trips.some(function (t) { return t.id === idStr; });
    if (!exists) return null;
    const txId = tx.id != null ? String(tx.id) : '';
    if (txId) state.links[txId] = idStr;
    const sig = buildTxSignature(tx);
    if (sig) state.sigLinks[sig] = idStr;
    saveState(state, userKey);
    cloudUpsertLink(txId, idStr);
    return idStr;
  }

  function unlinkTransaction(txOrId, userKey) {
    const state = loadState(userKey);
    let changed = false;
    let removedTxId = '';
    if (txOrId && typeof txOrId === 'object') {
      const txId = txOrId.id != null ? String(txOrId.id) : '';
      removedTxId = txId;
      const oldTripId = txId ? state.links[txId] : null;
      if (txId && state.links[txId]) {
        delete state.links[txId];
        changed = true;
      }
      const sig = buildTxSignature(txOrId);
      if (sig && state.sigLinks[sig] && (!oldTripId || state.sigLinks[sig] === oldTripId)) {
        delete state.sigLinks[sig];
        changed = true;
      }
    } else if (txOrId != null) {
      const txId = String(txOrId);
      removedTxId = txId;
      if (state.links[txId]) {
        delete state.links[txId];
        changed = true;
      }
    }
    if (changed) {
      saveState(state, userKey);
      cloudDeleteLink(removedTxId);
    }
    return changed;
  }

  function setTripTransactions(tripId, allTransactions, selectedIds, userKey) {
    const state = loadState(userKey);
    const idStr = String(tripId || '');
    if (!state.trips.some(function (t) { return t.id === idStr; })) {
      return { added: 0, removed: 0 };
    }
    const selectedSet = selectedIds instanceof Set
      ? new Set(Array.from(selectedIds, String))
      : new Set(Array.isArray(selectedIds) ? selectedIds.map(String) : []);
    const list = Array.isArray(allTransactions) ? allTransactions : [];
    let added = 0;
    let removed = 0;

    const toUpsert = [];
    const toDelete = [];

    list.forEach(function (tx) {
      if (!tx || tx.type !== 'expense' || tx.id == null) return;
      const txId = String(tx.id);
      const sig = buildTxSignature(tx);
      const currentTripId = state.links[txId] || (sig ? state.sigLinks[sig] : null);
      const shouldInclude = selectedSet.has(txId);

      if (shouldInclude) {
        if (currentTripId !== idStr) {
          added++;
          toUpsert.push(txId);
        }
        state.links[txId] = idStr;
        if (sig) state.sigLinks[sig] = idStr;
      } else if (currentTripId === idStr) {
        removed++;
        toDelete.push(txId);
        delete state.links[txId];
        if (sig && state.sigLinks[sig] === idStr) {
          delete state.sigLinks[sig];
        }
      }
    });

    saveState(state, userKey);
    toUpsert.forEach(function (txId) { cloudUpsertLink(txId, idStr); });
    toDelete.forEach(function (txId) { cloudDeleteLink(txId); });
    return { added: added, removed: removed };
  }

  function formatMonthLabel(ym) {
    const match = /^(\d{4})-(\d{2})$/.exec(String(ym || ''));
    if (!match) return String(ym || '');
    const year = match[1];
    const monthIdx = parseInt(match[2], 10) - 1;
    if (monthIdx < 0 || monthIdx > 11) return String(ym || '');
    return MONTH_NAMES[monthIdx] + ' ' + year;
  }

  function formatDateSpan(months) {
    if (!Array.isArray(months) || months.length === 0) return 'No expenses yet';
    const sorted = months.slice().sort();
    if (sorted.length === 1) return formatMonthLabel(sorted[0]);
    return formatMonthLabel(sorted[0]) + ' – ' + formatMonthLabel(sorted[sorted.length - 1]);
  }

  function computeTripStats(tripId, allTransactions, userKey, getAmountFn) {
    const idStr = String(tripId || '');
    const state = loadState(userKey);
    const list = Array.isArray(allTransactions) ? allTransactions : [];
    const amountOf = typeof getAmountFn === 'function' ? getAmountFn : function (tx) { return tx.amount; };
    const linked = [];

    list.forEach(function (tx) {
      if (!tx || tx.type !== 'expense') return;
      const txId = tx.id != null ? String(tx.id) : '';
      const sig = buildTxSignature(tx);
      const matched = (txId && state.links[txId]) || (sig && state.sigLinks[sig]) || null;
      if (matched === idStr) {
        linked.push(tx);
      }
    });

    linked.sort(function (a, b) {
      return String((b.date || '') + (b.id || '')).localeCompare(String((a.date || '') + (a.id || '')));
    });

    const monthMap = {};
    let total = 0;

    linked.forEach(function (tx) {
      const amt = round2(amountOf(tx));
      total = round2(total + amt);
      const ym = String(tx.date || tx.transaction_date || '').slice(0, 7);
      if (/^\d{4}-\d{2}$/.test(ym)) {
        if (!monthMap[ym]) monthMap[ym] = { month: ym, label: formatMonthLabel(ym), total: 0, count: 0 };
        monthMap[ym].total = round2(monthMap[ym].total + amt);
        monthMap[ym].count += 1;
      }
    });

    const byMonth = Object.keys(monthMap)
      .sort()
      .map(function (ym) { return monthMap[ym]; });

    return {
      total: total,
      count: linked.length,
      transactions: linked,
      byMonth: byMonth,
      dateSpan: formatDateSpan(byMonth.map(function (m) { return m.month; }))
    };
  }

  function computeViewTripBreakdown(filteredTransactions, userKey, getAmountFn) {
    const state = loadState(userKey);
    const validTripIds = new Set(state.trips.map(function (t) { return t.id; }));
    const list = Array.isArray(filteredTransactions) ? filteredTransactions : [];
    const amountOf = typeof getAmountFn === 'function' ? getAmountFn : function (tx) { return tx.amount; };
    let totalExpense = 0;
    let tripExpense = 0;
    let tripTxCount = 0;

    list.forEach(function (tx) {
      if (!tx || tx.type !== 'expense') return;
      const amt = round2(amountOf(tx));
      totalExpense = round2(totalExpense + amt);
      const txId = tx.id != null ? String(tx.id) : '';
      const sig = buildTxSignature(tx);
      const matched = (txId && state.links[txId]) || (sig && state.sigLinks[sig]) || null;
      if (matched && validTripIds.has(matched)) {
        tripExpense = round2(tripExpense + amt);
        tripTxCount += 1;
      }
    });

    return {
      totalExpense: totalExpense,
      tripExpense: tripExpense,
      nonTripExpense: round2(totalExpense - tripExpense),
      tripTxCount: tripTxCount
    };
  }

  return {
    STORAGE_PREFIX: STORAGE_PREFIX,
    setStorage: setStorage,
    configureCloud: configureCloud,
    syncFromSupabase: syncFromSupabase,
    getStorageKey: getStorageKey,
    escapeHtml: escapeHtml,
    loadState: loadState,
    saveState: saveState,
    buildTxSignature: buildTxSignature,
    getTrips: getTrips,
    getTripById: getTripById,
    createTrip: createTrip,
    updateTrip: updateTrip,
    deleteTrip: deleteTrip,
    resolveTripIdForTx: resolveTripIdForTx,
    linkTransaction: linkTransaction,
    unlinkTransaction: unlinkTransaction,
    setTripTransactions: setTripTransactions,
    formatMonthLabel: formatMonthLabel,
    formatDateSpan: formatDateSpan,
    computeTripStats: computeTripStats,
    computeViewTripBreakdown: computeViewTripBreakdown
  };
});
