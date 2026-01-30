@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View - Excel User'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: {
  serviceQuality: #X,
  sizeCategory: #S,
  dataClass: #MIXED
}
define root view entity ZI_SO_EXLUSER
  as select from zso_excel_user
  composition [0..*] of ZI_SO_EXLDATA as _XLData
{
  key end_user              as EndUser,
  key file_id               as FileId,

      file_status           as FileStatus,
      attachment            as Attachment,

      @Semantics.mimeType: true
      mimetype              as Mimetype,

      filename              as Filename,

      so                    as So,
      delv                  as Delv,
      inv_no                as Invoice,
      create_ondt           as createondt,
      @Semantics.user.createdBy: true
      local_created_by      as LocalCreatedBy,

      @Semantics.systemDateTime.createdAt: true
      local_created_at      as LocalCreatedAt,

      @Semantics.user.lastChangedBy: true
      local_last_changed_by as LocalLastChangedBy,

      // Local ETag field → OData ETag
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,

      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,

      _XLData
}
