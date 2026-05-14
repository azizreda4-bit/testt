/**
 * Returns Management System — Apps Script API Layer
 *
 * HOW IT WORKS:
 *   The Flutter app sends every request as HTTP GET with query parameters.
 *   Why GET-only? Apps Script redirects all requests to a subdomain, and
 *   HTTP spec allows redirects to silently drop POST bodies. Using GET +
 *   query params is the only reliable pattern for Apps Script web apps.
 *
 * DEPLOY INSTRUCTIONS:
 *   1. Paste this code into your Apps Script project (replace existing)
 *   2. Deploy → New deployment → Web app
 *      - Execute as: Me
 *      - Who has access: Anyone
 *   3. Copy the new /exec URL and update appsScriptBaseUrl in the Flutter app
 *
 * TEST IN BROWSER:
 *   https://script.google.com/macros/s/YOUR_ID/exec?action=getDashboard
 */

// ─── Entry Points ────────────────────────────────────────────────────────────

function doGet(e) {
  // All Flutter requests arrive here — both reads and writes.
  const params = e.parameter || {};
  return handleRequest(params);
}

function doPost(e) {
  // Kept for compatibility, but POST bodies may be dropped during redirect.
  // Try to read body; fall back to URL params.
  let params = e.parameter || {};
  try {
    const body = JSON.parse(e.postData.contents);
    params = Object.assign({}, params, body);
  } catch (_) {}
  return handleRequest(params);
}

function handleRequest(params) {
  const action = params.action;

  // CORS headers for browser testing
  const headers = {
    'Access-Control-Allow-Origin': '*',
    'Content-Type': 'application/json'
  };

  try {
    if (!action) {
      return jsonResponse({
        success: true,
        message: 'Returns Management API is running',
        availableActions: [
          'getDashboard', 'getParcels', 'getParcelById', 'searchParcel',
          'addParcel', 'updateParcel', 'deleteParcel',
          'getHistory', 'getStatistics', 'getBlacklist',
          'addBlacklist', 'removeBlacklist', 'syncData'
        ]
      });
    }

    let result;
    switch (action) {
      // ── Dashboard ──────────────────────────────────────────────────────────
      case 'getDashboard':
        result = getDashboard();
        break;

      // ── Parcels ────────────────────────────────────────────────────────────
      case 'getParcels':
        result = getParcels(params);
        break;
      case 'getParcelById':
        result = getParcelById(params.id);
        break;
      case 'searchParcel':
        result = searchParcel(params.query);
        break;
      case 'addParcel':
        result = addParcel(params);
        break;
      case 'updateParcel':
        result = updateParcel(params);
        break;
      case 'deleteParcel':
        result = deleteParcel(params.id);
        break;

      // ── History ────────────────────────────────────────────────────────────
      case 'getHistory':
        result = getHistory(params);
        break;

      // ── Statistics ─────────────────────────────────────────────────────────
      case 'getStatistics':
        result = getStatistics(params.period);
        break;

      // ── Blacklist ──────────────────────────────────────────────────────────
      case 'getBlacklist':
        result = getBlacklist();
        break;
      case 'addBlacklist':
        result = addToBlacklist(params);
        break;
      case 'removeBlacklist':
        result = removeFromBlacklist(params.id);
        break;

      // ── Sync ───────────────────────────────────────────────────────────────
      case 'syncData':
        result = { success: true, message: 'Data is live — no separate sync needed for Google Sheets' };
        break;

      default:
        result = { success: false, error: 'Unknown action: ' + action };
    }

    return jsonResponse({ success: true, data: result });
  } catch (err) {
    Logger.log('handleRequest error [' + action + ']: ' + err.message);
    return jsonResponse({ success: false, error: err.message, action: action });
  }
}

// ─── Response Helper ─────────────────────────────────────────────────────────

function jsonResponse(data) {
  return ContentService
    .createTextOutput(JSON.stringify(data))
    .setMimeType(ContentService.MimeType.JSON);
}

// ─── Spreadsheet Helpers ─────────────────────────────────────────────────────

function getSpreadsheet() {
  // First try script property (set by setupSheets()), then active spreadsheet
  const id = PropertiesService.getScriptProperties().getProperty('SPREADSHEET_ID');
  if (id) return SpreadsheetApp.openById(id);
  return SpreadsheetApp.getActiveSpreadsheet();
}

function getSheet(name) {
  return getSpreadsheet().getSheetByName(name);
}

function sheetToObjects(sheet) {
  if (!sheet) return [];
  const lastRow = sheet.getLastRow();
  const lastCol = sheet.getLastColumn();
  if (lastRow < 2 || lastCol < 1) return [];

  const data = sheet.getRange(1, 1, lastRow, lastCol).getValues();
  const headers = data[0];

  return data.slice(1).map(function(row, index) {
    const obj = { _row: index + 2 }; // 1-indexed, +1 for header row
    headers.forEach(function(header, i) {
      if (header) obj[String(header)] = row[i];
    });
    // Ensure every record has an id
    obj.id = String(obj.id || obj.Id || obj._row);
    return obj;
  });
}

// ─── Dashboard ───────────────────────────────────────────────────────────────

function getDashboard() {
  const parcels = sheetToObjects(getSheet('Parcels'));
  const blacklist = sheetToObjects(getSheet('Blacklist'));
  const now = new Date();
  const today = new Date(now.getFullYear(), now.getMonth(), now.getDate());
  const weekAgo = new Date(today.getTime() - 7 * 86400000);
  const monthStart = new Date(now.getFullYear(), now.getMonth(), 1);

  const counts = {
    total: parcels.length,
    pending: 0, processing: 0, delivered: 0,
    returned: 0, failed: 0, cancelled: 0,
    todayParcels: 0, thisWeek: 0, thisMonth: 0
  };

  parcels.forEach(function(p) {
    const status = String(p.status || p.Status || '').toLowerCase();
    if (status === 'pending')    counts.pending++;
    if (status === 'processing') counts.processing++;
    if (status === 'delivered')  counts.delivered++;
    if (status === 'returned')   counts.returned++;
    if (status === 'failed')     counts.failed++;
    if (status === 'cancelled')  counts.cancelled++;

    const rawDate = p.dateAdded || p.Date || p.date_added || p.Timestamp;
    const date = rawDate ? new Date(rawDate) : null;
    if (date && !isNaN(date.getTime())) {
      if (date >= today)      counts.todayParcels++;
      if (date >= weekAgo)    counts.thisWeek++;
      if (date >= monthStart) counts.thisMonth++;
    }
  });

  const successRate = counts.total > 0
    ? Math.round((counts.delivered / counts.total) * 1000) / 10
    : 0;

  // Last 7 days bar chart
  const weeklyData = [];
  for (let i = 6; i >= 0; i--) {
    const day = new Date(today.getTime() - i * 86400000);
    const label = day.toLocaleDateString('en', { weekday: 'short' });
    const count = parcels.filter(function(p) {
      const d = new Date(p.dateAdded || p.Date || 0);
      return d.toDateString() === day.toDateString();
    }).length;
    weeklyData.push({ label: label, value: count });
  }

  // Status distribution for pie chart
  const statusDistribution = [
    { label: 'Pending',    value: counts.pending },
    { label: 'Processing', value: counts.processing },
    { label: 'Delivered',  value: counts.delivered },
    { label: 'Returned',   value: counts.returned },
    { label: 'Failed',     value: counts.failed },
  ].filter(function(e) { return e.value > 0; });

  // 10 most recent parcels as activity feed
  const recentActivity = parcels
    .slice()
    .sort(function(a, b) {
      return new Date(b.dateAdded || b.Date || 0) - new Date(a.dateAdded || a.Date || 0);
    })
    .slice(0, 10)
    .map(function(p) {
      return {
        id: p.id,
        trackingNumber: p.trackingNumber || p['Tracking Number'] || p.barcode || '',
        action: 'Added',
        status: p.status || p.Status || '',
        timestamp: p.dateAdded || p.Date || ''
      };
    });

  return {
    totalParcels:      counts.total,
    pendingParcels:    counts.pending,
    processingParcels: counts.processing,
    deliveredParcels:  counts.delivered,
    returnedParcels:   counts.returned,
    failedParcels:     counts.failed,
    cancelledParcels:  counts.cancelled,
    todayParcels:      counts.todayParcels,
    thisWeekParcels:   counts.thisWeek,
    thisMonthParcels:  counts.thisMonth,
    blacklistedCount:  blacklist.filter(function(b) { return b.isActive !== false && b.isActive !== 'FALSE'; }).length,
    successRate:       successRate,
    weeklyData:        weeklyData,
    statusDistribution: statusDistribution,
    recentActivity:    recentActivity
  };
}

// ─── Parcels ─────────────────────────────────────────────────────────────────

function getParcels(params) {
  let parcels = sheetToObjects(getSheet('Parcels'));

  // Filter by status
  if (params.status) {
    const s = params.status.toLowerCase();
    parcels = parcels.filter(function(p) {
      return String(p.status || p.Status || '').toLowerCase() === s;
    });
  }

  // Search
  if (params.search) {
    const q = params.search.toLowerCase();
    parcels = parcels.filter(function(p) {
      return (
        String(p.trackingNumber || p['Tracking Number'] || '').toLowerCase().includes(q) ||
        String(p.recipientName || p.Name || '').toLowerCase().includes(q) ||
        String(p.barcode || p.Barcode || '').toLowerCase().includes(q)
      );
    });
  }

  // Sort newest first
  parcels.sort(function(a, b) {
    return new Date(b.dateAdded || b.Date || 0) - new Date(a.dateAdded || a.Date || 0);
  });

  // Pagination
  const page  = parseInt(params.page)  || 1;
  const limit = parseInt(params.limit) || 50;
  const start = (page - 1) * limit;

  return parcels.slice(start, start + limit);
}

function getParcelById(id) {
  if (!id) throw new Error('id is required');
  const parcels = sheetToObjects(getSheet('Parcels'));
  return parcels.find(function(p) {
    return String(p.id) === String(id) || String(p._row) === String(id);
  }) || null;
}

function searchParcel(query) {
  if (!query) return [];
  const q = query.toLowerCase().trim();
  const parcels = sheetToObjects(getSheet('Parcels'));
  return parcels.filter(function(p) {
    return (
      String(p.trackingNumber || p['Tracking Number'] || '').toLowerCase() === q ||
      String(p.barcode || p.Barcode || '').toLowerCase() === q ||
      String(p.trackingNumber || p['Tracking Number'] || '').toLowerCase().includes(q)
    );
  });
}

function addParcel(data) {
  const sheet = getSheet('Parcels');
  if (!sheet) throw new Error('Sheet "Parcels" not found. Run setupSheets() first.');

  const headers = sheet.getRange(1, 1, 1, sheet.getLastColumn()).getValues()[0];
  const now = new Date().toISOString();
  const newId = String(sheet.getLastRow()); // next row number as ID

  const row = headers.map(function(h) {
    const key = String(h);
    const lkey = key.charAt(0).toLowerCase() + key.slice(1);
    const value = data[key] || data[lkey] || '';
    return value;
  });

  // Always set id and dateAdded
  setByHeader(headers, row, 'id', newId);
  setByHeader(headers, row, 'Id', newId);
  if (!getByHeader(headers, row, 'dateAdded') && !getByHeader(headers, row, 'Date')) {
    setByHeader(headers, row, 'dateAdded', now);
    setByHeader(headers, row, 'Date', now);
  }
  if (!getByHeader(headers, row, 'status') && !getByHeader(headers, row, 'Status')) {
    setByHeader(headers, row, 'status', data.status || 'Pending');
    setByHeader(headers, row, 'Status', data.status || 'Pending');
  }

  sheet.appendRow(row);

  logHistory({
    parcelId: newId,
    trackingNumber: data.trackingNumber || data['Tracking Number'] || '',
    action: 'Added',
    newStatus: data.status || 'Pending',
    timestamp: now
  });

  return { success: true, id: newId };
}

function updateParcel(data) {
  if (!data.id) throw new Error('id is required for updateParcel');
  const sheet = getSheet('Parcels');
  if (!sheet) throw new Error('Sheet "Parcels" not found');

  const allData = sheet.getDataRange().getValues();
  const headers = allData[0];
  const idCol = headers.indexOf('id');
  const idColAlt = headers.indexOf('Id');
  const effectiveIdCol = idCol >= 0 ? idCol : idColAlt;

  for (let i = 1; i < allData.length; i++) {
    const rowId = String(allData[i][effectiveIdCol >= 0 ? effectiveIdCol : 0]);
    if (rowId === String(data.id) || String(i + 1) === String(data.id)) {
      const oldStatus = allData[i][headers.indexOf('status')] ||
                        allData[i][headers.indexOf('Status')] || '';

      // Update only the fields provided
      headers.forEach(function(h, col) {
        const key = String(h);
        const lkey = key.charAt(0).toLowerCase() + key.slice(1);
        const val = data[key] !== undefined ? data[key] : data[lkey];
        if (val !== undefined && val !== null && val !== '' && key !== 'id' && key !== 'Id') {
          sheet.getRange(i + 1, col + 1).setValue(val);
        }
      });

      // Always update dateUpdated
      const updIdx = headers.indexOf('dateUpdated');
      if (updIdx >= 0) sheet.getRange(i + 1, updIdx + 1).setValue(new Date().toISOString());

      logHistory({
        parcelId: data.id,
        trackingNumber: data.trackingNumber || allData[i][headers.indexOf('trackingNumber')] || '',
        action: 'Updated',
        oldStatus: String(oldStatus),
        newStatus: data.status || '',
        timestamp: new Date().toISOString()
      });

      return { success: true };
    }
  }

  throw new Error('Parcel not found with id: ' + data.id);
}

function deleteParcel(id) {
  if (!id) throw new Error('id is required for deleteParcel');
  const sheet = getSheet('Parcels');
  if (!sheet) throw new Error('Sheet "Parcels" not found');

  const allData = sheet.getDataRange().getValues();
  const headers = allData[0];
  const idCol = Math.max(headers.indexOf('id'), headers.indexOf('Id'), 0);

  for (let i = 1; i < allData.length; i++) {
    if (String(allData[i][idCol]) === String(id) || String(i + 1) === String(id)) {
      const trackingNumber = allData[i][headers.indexOf('trackingNumber')] ||
                             allData[i][headers.indexOf('Tracking Number')] || '';
      sheet.deleteRow(i + 1);
      logHistory({
        parcelId: id,
        trackingNumber: String(trackingNumber),
        action: 'Deleted',
        timestamp: new Date().toISOString()
      });
      return { success: true };
    }
  }

  throw new Error('Parcel not found with id: ' + id);
}

// ─── History ─────────────────────────────────────────────────────────────────

function getHistory(params) {
  let history = sheetToObjects(getSheet('History'));

  if (params.parcelId) {
    history = history.filter(function(h) {
      return String(h.parcelId || h.parcel_id || '') === String(params.parcelId);
    });
  }

  history.sort(function(a, b) {
    return new Date(b.timestamp || b.Timestamp || 0) - new Date(a.timestamp || a.Timestamp || 0);
  });

  const page  = parseInt(params.page)  || 1;
  const limit = parseInt(params.limit) || 50;
  const start = (page - 1) * limit;
  return history.slice(start, start + limit);
}

function logHistory(entry) {
  try {
    const sheet = getSheet('History');
    if (!sheet) return;
    const nextId = String(sheet.getLastRow());
    sheet.appendRow([
      nextId,
      entry.parcelId || '',
      entry.trackingNumber || '',
      entry.action || '',
      entry.oldStatus || '',
      entry.newStatus || '',
      entry.performedBy || safeGetUserEmail(),
      entry.timestamp || new Date().toISOString(),
      entry.notes || ''
    ]);
  } catch (_) {
    // Non-fatal — don't let logging failure break the main operation
  }
}

function safeGetUserEmail() {
  try { return Session.getEffectiveUser().getEmail(); } catch (_) { return ''; }
}

// ─── Statistics ───────────────────────────────────────────────────────────────

function getStatistics(period) {
  const parcels = sheetToObjects(getSheet('Parcels'));
  const now = new Date();

  // Period filter
  let filtered = parcels;
  if (period === 'week') {
    const cutoff = new Date(now.getTime() - 7 * 86400000);
    filtered = parcels.filter(function(p) { return new Date(p.dateAdded || p.Date || 0) >= cutoff; });
  } else if (period === 'month') {
    const cutoff = new Date(now.getFullYear(), now.getMonth(), 1);
    filtered = parcels.filter(function(p) { return new Date(p.dateAdded || p.Date || 0) >= cutoff; });
  } else if (period === 'year') {
    const cutoff = new Date(now.getFullYear(), 0, 1);
    filtered = parcels.filter(function(p) { return new Date(p.dateAdded || p.Date || 0) >= cutoff; });
  }

  const total     = filtered.length;
  const delivered = filtered.filter(function(p) { return String(p.status || p.Status || '').toLowerCase() === 'delivered'; }).length;
  const returned  = filtered.filter(function(p) { return String(p.status || p.Status || '').toLowerCase() === 'returned'; }).length;
  const failed    = filtered.filter(function(p) { return String(p.status || p.Status || '').toLowerCase() === 'failed'; }).length;
  const successRate = total > 0 ? Math.round((delivered / total) * 1000) / 10 : 0;

  // Carrier breakdown
  const carriers = {};
  filtered.forEach(function(p) {
    const c = String(p.carrier || p.Carrier || 'Unknown');
    carriers[c] = (carriers[c] || 0) + 1;
  });

  // Category breakdown
  const categories = {};
  filtered.forEach(function(p) {
    const c = String(p.category || p.Category || 'Uncategorized');
    categories[c] = (categories[c] || 0) + 1;
  });

  // Last 12 months trend
  const monthlyData = [];
  for (let i = 11; i >= 0; i--) {
    const d = new Date(now.getFullYear(), now.getMonth() - i, 1);
    const label = d.toLocaleDateString('en', { month: 'short' });
    const count = parcels.filter(function(p) {
      const pd = new Date(p.dateAdded || p.Date || 0);
      return pd.getFullYear() === d.getFullYear() && pd.getMonth() === d.getMonth();
    }).length;
    monthlyData.push({ label: label, value: count });
  }

  return {
    total: total,
    delivered: delivered,
    returned: returned,
    failed: failed,
    successRate: successRate,
    carriers: carriers,
    categories: categories,
    monthlyData: monthlyData,
    avgProcessingDays: 2
  };
}

// ─── Blacklist ────────────────────────────────────────────────────────────────

function getBlacklist() {
  return sheetToObjects(getSheet('Blacklist'));
}

function addToBlacklist(data) {
  const sheet = getSheet('Blacklist');
  if (!sheet) throw new Error('Sheet "Blacklist" not found. Run setupSheets() first.');

  const now = new Date().toISOString();
  const newId = String(sheet.getLastRow());
  sheet.appendRow([
    newId,
    data.value || '',
    data.type || 'tracking_number',
    data.reason || '',
    now,
    safeGetUserEmail(),
    true
  ]);
  return { success: true, id: newId };
}

function removeFromBlacklist(id) {
  if (!id) throw new Error('id is required');
  const sheet = getSheet('Blacklist');
  if (!sheet) throw new Error('Sheet "Blacklist" not found');

  const allData = sheet.getDataRange().getValues();
  const headers = allData[0];
  const idCol = Math.max(headers.indexOf('id'), headers.indexOf('Id'), 0);

  for (let i = 1; i < allData.length; i++) {
    if (String(allData[i][idCol]) === String(id) || String(i + 1) === String(id)) {
      sheet.deleteRow(i + 1);
      return { success: true };
    }
  }
  throw new Error('Blacklist entry not found with id: ' + id);
}

// ─── Row Helpers ─────────────────────────────────────────────────────────────

function getByHeader(headers, row, key) {
  const i = headers.indexOf(key);
  return i >= 0 ? row[i] : undefined;
}

function setByHeader(headers, row, key, value) {
  const i = headers.indexOf(key);
  if (i >= 0) row[i] = value;
}
