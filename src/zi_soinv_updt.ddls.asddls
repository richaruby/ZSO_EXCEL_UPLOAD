@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface view for SO>Delv>Inv'
define root view entity ZI_SOINV_UPDT
  as select from zso_inv_db
{
  key file_id    as FileId,
      so         as So,
      delv       as Delv,
      inv        as Inv,
      created_by as CreatedBy,
      created_on as CreatedOn

}
