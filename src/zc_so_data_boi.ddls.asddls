@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for SO Data BOI'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}

define root view entity ZC_SO_DATA_BOI
provider contract transactional_query
  as projection on ZI_SO_DATA_BOI
{

  /* ---------------- Keys ---------------- */

  @EndUserText.label: 'User'
  key EndUser,

  @EndUserText.label: 'File ID'
  key FileId,

  /* ---------------- File / Status ---------------- */

  @EndUserText.label: 'File Status'
  @Search.defaultSearchElement: true
  FileStatus,

  @EndUserText.label: 'File Name'
  @Search.defaultSearchElement: true
  FileName,

  @EndUserText.label: 'MIME Type'
  MimeType,

  @EndUserText.label: 'Attachment'
  Attachment,

  /* ---------------- Document Numbers ---------------- */

  @EndUserText.label: 'Sales Order'
  SalesOrder,

  @EndUserText.label: 'Delivery'
  Delivery,

  @EndUserText.label: 'Invoice'
  Invoice,

  /* ---------------- Dates ---------------- */

  @EndUserText.label: 'Created On'
  CreatedOn,

  /* ---------------- Audit Fields ---------------- */

  @EndUserText.label: 'Created By'
  LocalCreatedBy,

  @EndUserText.label: 'Created At'
  LocalCreatedAt,

  @EndUserText.label: 'Last Changed By'
  LocalLastChangedBy,

  @EndUserText.label: 'Last Changed At'
  LocalLastChangedAt,

  @EndUserText.label: 'System Last Change'
  LastChangedAt
}
