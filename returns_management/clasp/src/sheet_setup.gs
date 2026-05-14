/**
 * Run this function ONCE to set up your Google Sheet structure.
 * In Apps Script editor: Run → setupSheets()
 */
function setupSheets() {
  const ss = SpreadsheetApp.getActiveSpreadsheet();

  // ── Parcels sheet ──────────────────────────────────────────────────────────
  let parcels = ss.getSheetByName('Parcels');
  if (!parcels) {
    parcels = ss.insertSheet('Parcels');
  }
  if (parcels.getLastRow() === 0) {
    parcels.appendRow([
      'id', 'trackingNumber', 'barcode', 'recipientName', 'recipientPhone',
      'recipientAddress', 'status', 'carrier', 'notes', 'dateAdded',
      'dateUpdated', 'dateDelivered', 'isBlacklisted', 'weight', 'dimensions',
      'category', 'value', 'imageUrl', 'tags'
    ]);
    parcels.getRange(1, 1, 1, 19).setFontWeight('bold').setBackground('#1565C0').setFontColor('#ffffff');
    parcels.setFrozenRows(1);
  }

  // ── History sheet ──────────────────────────────────────────────────────────
  let history = ss.getSheetByName('History');
  if (!history) {
    history = ss.insertSheet('History');
  }
  if (history.getLastRow() === 0) {
    history.appendRow([
      'id', 'parcelId', 'trackingNumber', 'action', 'oldStatus', 'newStatus',
      'performedBy', 'timestamp', 'notes'
    ]);
    history.getRange(1, 1, 1, 9).setFontWeight('bold').setBackground('#1565C0').setFontColor('#ffffff');
    history.setFrozenRows(1);
  }

  // ── Blacklist sheet ────────────────────────────────────────────────────────
  let blacklist = ss.getSheetByName('Blacklist');
  if (!blacklist) {
    blacklist = ss.insertSheet('Blacklist');
  }
  if (blacklist.getLastRow() === 0) {
    blacklist.appendRow([
      'id', 'value', 'type', 'reason', 'dateAdded', 'addedBy', 'isActive'
    ]);
    blacklist.getRange(1, 1, 1, 7).setFontWeight('bold').setBackground('#E53935').setFontColor('#ffffff');
    blacklist.setFrozenRows(1);
  }

  // ── Store spreadsheet ID in script properties ──────────────────────────────
  PropertiesService.getScriptProperties().setProperty(
    'SPREADSHEET_ID',
    ss.getId()
  );

  Logger.log('✅ Setup complete. Spreadsheet ID: ' + ss.getId());
  SpreadsheetApp.getUi().alert('Setup complete! Sheets created: Parcels, History, Blacklist');
}

/**
 * Test the API locally from the Apps Script editor.
 */
function testApi() {
  const result = getDashboard();
  Logger.log(JSON.stringify(result, null, 2));
}
