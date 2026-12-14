// Paste into Extensions > Apps Script on the RSVP spreadsheet.
// Run setupWeddingRsvp once for edit alerts. Deploy a Web app that executes
// as you with access set to Anyone. Only the /exec URL belongs in Flutter.
const FEZOO_SHEET = '1psE_RihFEob7zuW8rvCm-um_UtnQ4jTZauPKiWK4zUo';
const ALERT_EMAIL = 'Mhafez293@gmail.com';

function setupWeddingRsvp() {
  const spreadsheet = SpreadsheetApp.openById(FEZOO_SHEET);
  const triggers = ScriptApp.getProjectTriggers();
  for (const [handler, method] of [
    ['reservationEdited', 'onEdit'],
    ['reservationChanged', 'onChange'],
  ]) {
    const installed = triggers.some(trigger =>
      trigger.getHandlerFunction() === handler &&
      trigger.getTriggerSourceId() === FEZOO_SHEET);
    if (!installed) ScriptApp.newTrigger(handler).forSpreadsheet(spreadsheet)[method]().create();
  }
}

function doPost(event) {
  const { name, answer, receipt } = event.parameter;
  const guest = (name || '').trim();
  if (!guest || guest.length > 80 || /[\x00-\x1f\x7f]/.test(guest) ||
      !['Yes', 'No'].includes(answer) || !/^[a-f0-9]{32}$/.test(receipt || '')) {
    return reply({ saved: false });
  }

  const lock = LockService.getScriptLock();
  if (!lock.tryLock(8000)) return reply({ saved: false });
  let changed = false;
  try {
    const book = SpreadsheetApp.openById(FEZOO_SHEET);
    const sheet = book.getSheetByName('Reservations');
    const last = sheet.getLastRow();
    // A retry after a lost response must not count as another guest.
    const match = last > 1 && sheet.getRange(2, 4, last - 1, 1)
        .createTextFinder(receipt).matchEntireCell(true).findNext();
    const row = match ? match.getRow() : last + 1;
    const values = sheet.getRange(row, 1, 1, 4);
    const previous = match ? values.getDisplayValues()[0] : [];
    if (previous[1] !== guest || previous[2] !== answer) {
      const literal = /^[=+@'-]/.test(guest) ? "'" + guest : guest;
      values.setValues([[new Date(), literal, answer, receipt]]);
      SpreadsheetApp.flush();
      changed = true;
    }
    if (last === 1) book.getSheetByName('Overview').getRange('B3').setValue('Connected');
  } finally {
    lock.releaseLock();
  }
  if (changed) {
    try {
      sendWeddingAlert('RSVP saved');
    } catch (error) {
      // An alert failure does not undo a completed reservation.
      console.error(error);
    }
  }
  return reply({ saved: true, receipt });
}

function reply(result) {
  return ContentService.createTextOutput(JSON.stringify(result))
      .setMimeType(ContentService.MimeType.JSON);
}

function reservationEdited() {
  sendWeddingAlert('Sheet edited');
}

function reservationChanged(event) {
  if (event.changeType !== 'EDIT') sendWeddingAlert('Sheet updated');
}

function sendWeddingAlert(subject) {
  MailApp.sendEmail(ALERT_EMAIL, 'Mohammed & Hagar — ' + subject,
      'View reservations in the private spreadsheet:\nhttps://docs.google.com/spreadsheets/d/' +
      FEZOO_SHEET + '/edit#gid=8861027');
}
