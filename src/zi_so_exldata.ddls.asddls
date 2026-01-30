@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View - Excel Data'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: {
  serviceQuality: #X,
  sizeCategory: #S,
  dataClass: #MIXED
}
define view entity ZI_SO_EXLDATA
  as select from zso_excel_data
  association to parent ZI_SO_EXLUSER as _XLUser
    on  $projection.EndUser = _XLUser.EndUser
    and $projection.FileId  = _XLUser.FileId
{
  /* Keys */
  key end_user      as EndUser,
  key file_id       as FileId,
  key line_id       as LineId,
  key line_no       as LineNumber,

  /* Sales Order Header Data */
      so_type        as SoType,
      vkorg          as Vkorg,
      vtweg          as Vtweg,
      spart          as Spart,
      kunnr          as Kunnr,
      bstkd          as Bstkd,
      bstdk          as Bstdk,
      currency       as Currency,
      req_delvdt     as ReqDelvDt,

  /* Exchange Rate */
      @Semantics.amount.currencyCode : 'Currency'
      exch_rt        as ExchRt,

  /* Item Data */
      posnr          as Posnr,
      matnr          as Matnr,

      @Semantics.quantity.unitOfMeasure : 'Unit'
      qty            as Quantity,

      unit           as Unit,

      @Semantics.amount.currencyCode : 'Currency'
      base_price     as BasePrice,

      plant          as Plant,
      sloc           as Sloc,

  /* Delivery & Logistics */
      delv_priority  as DelvPriority,
      inco1          as Inco1,
      inco_tr_loc    as IncoTrLoc,
      inco_loc1      as IncoLoc1,
      pymt_trm       as PymtTrm,
      ship_point     as ShipPoint,
      batch          as Batch,

  /* Audit */
      created_by     as CreatedBy,
      created_on     as CreatedOn,

  /* Parent association */
      _XLUser
}
