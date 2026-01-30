@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface view for SO Excel User'
define root view entity ZI_SO_DATA_BOI
  as select from zso_excel_user
{
  key end_user          as EndUser,
  key file_id           as FileId,

      file_status       as FileStatus,
      attachment        as Attachment,
      mimetype          as MimeType,
      filename          as FileName,

      so                as SalesOrder,
      delv              as Delivery,
      inv_no            as Invoice,

      create_ondt       as CreatedOn,

      local_created_by      as LocalCreatedBy,
      local_created_at      as LocalCreatedAt,
      local_last_changed_by as LocalLastChangedBy,
      local_last_changed_at as LocalLastChangedAt,
      last_changed_at       as LastChangedAt
}
