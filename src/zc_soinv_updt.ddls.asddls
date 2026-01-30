@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consuption view for SO>Delv>Inv'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZC_SOINV_UPDT
  provider contract transactional_query
  as projection on ZI_SOINV_UPDT
{

      @EndUserText.label: 'FileID'
  key FileId,


      @EndUserText.label: 'Sales order'
      So,

      @EndUserText.label: 'Delivery'
      Delv,

      @EndUserText.label: 'Invoice'
      Inv,

      @EndUserText.label: 'Created by'
      CreatedBy,

      @EndUserText.label: 'Created on'
      CreatedOn


}
