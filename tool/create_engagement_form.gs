function createEngagementForm() {
  const properties = PropertiesService.getScriptProperties();
  const title = 'Mohamed & Nada — Engagement RSVP';
  const existing = properties.getProperty('engagementFormId');
  const form = existing ? FormApp.openById(existing) : FormApp.create(title);
  properties.setProperty('engagementFormId', form.getId());
  form.setDescription('Friday, December 25, 2026. Please submit your attendance below.')
      .setPublishingSummary(false)
      .setConfirmationMessage('Thank you. Mohamed and Nada have received your response.');
  const name = form.getItems(FormApp.ItemType.TEXT)[0]?.asTextItem() || form.addTextItem();
  name.setTitle('Your name').setRequired(true);
  const answer = form.getItems(FormApp.ItemType.MULTIPLE_CHOICE)[0]?.asMultipleChoiceItem() || form.addMultipleChoiceItem();
  answer.setTitle('Will you attend?').setChoiceValues(['Yes', 'No']).setRequired(true);
  if (!properties.getProperty('engagementSheetId')) {
    const sheet = SpreadsheetApp.create(title + ' — Responses');
    form.setDestination(FormApp.DestinationType.SPREADSHEET, sheet.getId());
    properties.setProperty('engagementSheetId', sheet.getId());
  }
  if (form.supportsAdvancedResponderPermissions()) form.setPublished(true);
  form.setAcceptingResponses(true);
  const template = form.createResponse()
      .withItemResponse(name.createResponse('GUEST_NAME'))
      .withItemResponse(answer.createResponse('Yes')).toPrefilledUrl();
  console.log('Private response list: https://docs.google.com/spreadsheets/d/' + form.getDestinationId() + '/edit');
  console.log('Form editor: ' + form.getEditUrl());
  console.log("flutter run -d chrome '--dart-define=ENGAGEMENT_RSVP_TEMPLATE=" + template + "'");
}
