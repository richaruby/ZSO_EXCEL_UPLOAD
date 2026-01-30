@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection Entity - Excel User'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_SO_EXLUSER
  provider contract transactional_query
  as projection on ZI_SO_EXLUSER
{
  key EndUser,
  key FileId,

      FileStatus,

      @Semantics.largeObject: {
        mimeType: 'Mimetype',
        fileName: 'Filename',

        acceptableMimeTypes: [
          'application/vnd.ms-excel',
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
        ],
        contentDispositionPreference: #INLINE
      }
      Attachment,

      @Semantics.mimeType: true
      Mimetype,
      Filename,
      So,
      Delv,
      Invoice,
      LocalCreatedBy,
      LocalCreatedAt,
      LocalLastChangedBy,
      LocalLastChangedAt,
      LastChangedAt,

      /* Associations */
      _XLData : redirected to composition child ZC_SO_EXLDATA
}
