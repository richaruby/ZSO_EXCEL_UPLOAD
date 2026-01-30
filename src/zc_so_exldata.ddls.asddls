@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection Entity - Excel Data'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZC_SO_EXLDATA
  as projection on ZI_SO_EXLDATA
{
  key EndUser,
  key FileId,
  key LineId,
  key LineNumber,
      SoType,
      Vkorg,
      Vtweg,
      Spart,
      Kunnr,
      Bstkd,
      Bstdk,
      Currency,
      ReqDelvDt,

      /* Exchange Rate */
      @Semantics.amount.currencyCode : 'Currency'
      ExchRt,

      /* Item Data */
      Posnr,
      Matnr,

      @Semantics.quantity.unitOfMeasure : 'Unit'
      Quantity,

      Unit,

      @Semantics.amount.currencyCode : 'Currency'
      BasePrice,

      Plant as Plant,
      Sloc  as Sloc,

      /* Delivery & Logistics */
      DelvPriority,
      Inco1,
      IncoTrLoc,
      IncoLoc1,
      PymtTrm,
      ShipPoint,
      Batch,

      /* Audit */
      CreatedBy,
      CreatedOn,

      /* Associations */
      _XLUser : redirected to parent ZC_SO_EXLUSER
}
