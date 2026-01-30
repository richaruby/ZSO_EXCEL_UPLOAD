CLASS lhc_ZI_SOINV_UPDT DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zi_soinv_updt RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zi_soinv_updt RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zi_soinv_updt RESULT result.

    METHODS CreateDelv FOR MODIFY
      IMPORTING keys FOR ACTION zi_soinv_updt~CreateDelv RESULT result.

    METHODS CreateInv FOR MODIFY
      IMPORTING keys FOR ACTION zi_soinv_updt~CreateInv RESULT result.

    METHODS CreateSO FOR MODIFY
      IMPORTING keys FOR ACTION zi_soinv_updt~CreateSO RESULT result.

ENDCLASS.

CLASS lhc_ZI_SOINV_UPDT IMPLEMENTATION.

  METHOD get_instance_features.

    " Read the active flag of the existing members
    READ ENTITIES OF zi_soinv_updt IN LOCAL MODE
        ENTITY zi_soinv_updt
          FIELDS ( So delv inv ) WITH CORRESPONDING #( keys )
        RESULT DATA(members)
        FAILED failed.

    result = VALUE #(
     FOR member IN members ( %key  = member-%key


      %features-%action-CreateSO  = COND #( WHEN member-So IS NOT INITIAL
                             THEN if_abap_behv=>fc-o-disabled
                             ELSE if_abap_behv=>fc-o-enabled )


      %features-%action-CreateDelv  = COND #( WHEN member-So IS INITIAL
                             THEN if_abap_behv=>fc-o-disabled
                             ELSE
                             COND #( WHEN member-Delv IS NOT INITIAL
                             THEN if_abap_behv=>fc-o-disabled
                             ELSE if_abap_behv=>fc-o-enabled ) )

      %features-%action-CreateInv  = COND #( WHEN member-So IS INITIAL
                                              OR member-Delv IS INITIAL
                             THEN if_abap_behv=>fc-o-disabled
                             ELSE
                             COND #( WHEN member-Inv IS NOT INITIAL
                             THEN if_abap_behv=>fc-o-disabled
                             ELSE if_abap_behv=>fc-o-enabled ) )

     ) ).

  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD CreateDelv.
    DATA : it_delv_hdr TYPE TABLE FOR ACTION IMPORT I_OutboundDeliveryTP~CreateDlvItemFromSalesDocument,
           wa_delv_hdr LIKE LINE OF it_delv_hdr,
           it_delv_itm TYPE TABLE FOR CREATE I_OutboundDeliveryTP\_Item,
           wa_delv_itm LIKE LINE OF it_delv_itm,
           lv_posnr    TYPE posnr,
           lv_result   TYPE string.

    DATA : update_lines TYPE TABLE FOR UPDATE zi_soinv_updt,
           update_line  TYPE STRUCTURE FOR UPDATE zi_soinv_updt.

    DATA(lv_date) = cl_abap_context_info=>get_system_date( ).

    READ ENTITIES OF zi_soinv_updt IN LOCAL MODE
     ENTITY zi_soinv_updt
     ALL FIELDS WITH CORRESPONDING #( keys )
*        FIELDS ( Plant  Matnr Quantity Batch Ebeln Mblnr Mjahr Currency ) WITH CORRESPONDING #( keys )
     RESULT DATA(members).

    SELECT * FROM zi_so_exldata
      FOR ALL ENTRIES IN @members
      WHERE FileId = @members-FileId
      INTO TABLE @DATA(it_sodata).


    DATA(n1) = 0.

    LOOP AT members ASSIGNING FIELD-SYMBOL(<fs_sohead>).

      IF <fs_sohead>-So IS NOT INITIAL.
        SELECT * FROM I_SalesOrderScheduleLineTP
        WHERE SalesOrder = @<fs_sohead>-So
        INTO TABLE @DATA(it_schedule).
        READ TABLE it_sodata INTO DATA(wa_xldata) WITH KEY FileId =  <fs_sohead>-FileId.
        READ TABLE it_schedule INTO DATA(wa_schedule) INDEX 1.
***        it_delv_hdr = VALUE #( (    %pid  = 'H001'
***                                 %param = VALUE #( ShippingPoint         = wa_xldata-Plant
***                                                 DeliveryDate       = wa_schedule-DeliveryDate
***                                                 DeliveryDocumentType     = 'LF'
***
***                                                 )
***
***                                 %control = VALUE #(
***                                                 ShippingPoint          = if_abap_behv=>mk-on
***                                                 DeliveryDate           = if_abap_behv=>mk-on
***                                                 DeliveryDocumentType   = if_abap_behv=>mk-on
***
***                                                 ) ) ).

        LOOP AT it_sodata ASSIGNING FIELD-SYMBOL(<fs_xldata>) WHERE FileId =  <fs_sohead>-FileId .
          lv_posnr += 10 .
          APPEND VALUE #(         %cid                           = <fs_xldata>-LineNumber

                                  ReferenceSDDocument            = <fs_sohead>-So
                                  %control-referencesddocument               = if_abap_behv=>mk-on

                                  ReferenceSDDocumentItem              = lv_posnr
                                  %control-ReferenceSDDocumentItem     = if_abap_behv=>mk-on

                                  )  TO wa_delv_itm-%target.


          it_delv_itm =  VALUE #( ( %cid_ref = 'H001'
*                          salesorder = space
                       %target =  wa_delv_itm-%target
                        ) ).
        ENDLOOP.
      ENDIF.

      READ TABLE it_sodata INTO DATA(wa_so) WITH KEY FileId =  <fs_sohead>-FileId  .

      MODIFY ENTITIES OF I_OutboundDeliveryTP
       FORWARDING PRIVILEGED
       ENTITY OutboundDelivery
       EXECUTE CreateDlvFromSalesDocument
        FROM VALUE #(
        ( %cid = 'DLV001'
        %param = VALUE #(
        %control = VALUE #(
        ShippingPoint = if_abap_behv=>mk-on
        DeliverySelectionDate = if_abap_behv=>mk-on
        DeliveryDocumentType = if_abap_behv=>mk-on )
        ShippingPoint = wa_so-Plant
        DeliverySelectionDate = lv_date
        DeliveryDocumentType = 'LF'
        _ReferenceSDDocumentItem = VALUE #(
        FOR ls_item IN it_sodata
        ( %control = VALUE #(
        ReferenceSDDocument = if_abap_behv=>mk-on
        ReferenceSDDocumentItem = if_abap_behv=>mk-on )
        ReferenceSDDocument = <fs_sohead>-So
        ReferenceSDDocumentItem = ls_item-Posnr
         ) ) ) ) )
        MAPPED DATA(ls_mapped)
        REPORTED DATA(ls_reported_modify)
        FAILED DATA(ls_failed_modify)..

      IF ls_failed_modify IS NOT INITIAL.
*          IF ls_reported-salesorder IS INITIAL.
        LOOP AT ls_reported_modify-outbounddelivery ASSIGNING FIELD-SYMBOL(<ls_reported_deep>).
          lv_result = <ls_reported_deep>-%msg->if_message~get_text( ).
        ENDLOOP.

*          ENDIF.
      ELSE.

      ENDIF.

      zbp_i_soinv_updt=>mapped_delivery = ls_mapped.

      LOOP AT keys INTO DATA(key).
        IF line_exists( members[ FileId = key-FileId ] ).
          update_line-%tky                   = key-%tky.
          update_line-Delv                  = 'X'.
          APPEND update_line TO update_lines.
        ENDIF.
      ENDLOOP.

      MODIFY ENTITIES OF zi_soinv_updt IN LOCAL MODE
            ENTITY zi_soinv_updt
              UPDATE
                FIELDS ( Delv )
                WITH update_lines
                REPORTED reported
                FAILED failed
                MAPPED mapped.

      IF failed IS INITIAL.
        "Read the changed data for action result
        READ ENTITIES OF zi_soinv_updt IN LOCAL MODE
          ENTITY zi_soinv_updt
            ALL FIELDS WITH
            CORRESPONDING #( keys )
          RESULT DATA(result_read).
        "return result entities
        result = VALUE #( FOR result_order IN result_read ( %tky   = result_order-%tky
                                                            %param = result_order ) ).
      ENDIF.

    ENDLOOP.


  ENDMETHOD.

  METHOD CreateInv.
    DATA : it_soinv TYPE STANDARD TABLE OF zso_inv_db,
           wa_soinv LIKE LINE OF it_soinv.
    DATA(lo_proc) = NEW cl_abap_parallel( p_percentage = 30 )  .
    DATA: lt_soparallel TYPE cl_abap_parallel=>t_in_inst_tab .

    DATA : update_lines TYPE TABLE FOR UPDATE zi_soinv_updt,
           update_line  TYPE STRUCTURE FOR UPDATE zi_soinv_updt.

    READ ENTITIES OF zi_soinv_updt IN LOCAL MODE
      ENTITY zi_soinv_updt
      ALL FIELDS WITH CORRESPONDING #( keys )
*        FIELDS ( Plant  Matnr Quantity Batch Ebeln Mblnr Mjahr Currency ) WITH CORRESPONDING #( keys )
      RESULT DATA(members).

    LOOP AT members ASSIGNING FIELD-SYMBOL(<fs_sodata>).
      wa_soinv-file_id = <fs_sodata>-FileId.
      wa_soinv-so = <fs_sodata>-So.
      wa_soinv-Delv = <fs_sodata>-Delv.
      APPEND  wa_soinv TO  it_soinv .
      CLEAR :   wa_soinv  .
    ENDLOOP.

    IF it_soinv IS NOT INITIAL .

      INSERT NEW zcl_inv_update(  lt_so_details = CORRESPONDING #( it_soinv )  )
      INTO TABLE lt_soparallel.

      IF lt_soparallel IS NOT INITIAL .

        lo_proc->run_inst(  EXPORTING p_in_tab = lt_soparallel
                                     p_debug = abap_false
                            IMPORTING p_out_tab = DATA(lt_finished)  ).
      ENDIF.

      LOOP AT keys INTO DATA(key).
        IF line_exists( members[ FileId = key-FileId ] ).
          update_line-%tky                   = key-%tky.
          update_line-Inv                  = 'X'.
          APPEND update_line TO update_lines.
        ENDIF.
      ENDLOOP.

      MODIFY ENTITIES OF zi_soinv_updt IN LOCAL MODE
            ENTITY zi_soinv_updt
              UPDATE
                FIELDS ( Inv )
                WITH update_lines
                REPORTED reported
                FAILED failed
                MAPPED mapped.

      IF failed IS INITIAL.
        "Read the changed data for action result
        READ ENTITIES OF zi_soinv_updt IN LOCAL MODE
          ENTITY zi_soinv_updt
            ALL FIELDS WITH
            CORRESPONDING #( keys )
          RESULT DATA(result_read).
        "return result entities
        result = VALUE #( FOR result_order IN result_read ( %tky   = result_order-%tky
                                                            %param = result_order ) ).
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD CreateSO.
    DATA lt_so_header TYPE TABLE FOR CREATE I_SalesOrderTP.
    DATA : lt_so_item TYPE TABLE FOR CREATE I_SalesOrderTP\_Item,
           wa_so_item LIKE LINE OF lt_so_item,
           lt_so_prcd TYPE TABLE FOR CREATE I_SalesOrderItemTP\_ItemPricingElement,
           wa_so_prcd LIKE LINE OF lt_so_prcd.

    DATA : lt_so_p TYPE TABLE FOR CREATE i_salesordertp\_partner,
           ls_so_p LIKE LINE OF lt_so_p.

    DATA : update_lines TYPE TABLE FOR UPDATE zi_soinv_updt,
           update_line  TYPE STRUCTURE FOR UPDATE zi_soinv_updt,
           lv_posnr     TYPE posnr,
           lv_result    TYPE string,
           lv_custdt    TYPE I_SalesOrderTP-CreationDate.

    DATA(lv_date) = cl_abap_context_info=>get_system_date( ).

    READ ENTITIES OF zi_soinv_updt IN LOCAL MODE
     ENTITY zi_soinv_updt
     ALL FIELDS WITH CORRESPONDING #( keys )
*        FIELDS ( Plant  Matnr Quantity Batch Ebeln Mblnr Mjahr Currency ) WITH CORRESPONDING #( keys )
     RESULT DATA(members).

    SELECT * FROM zi_so_exldata
      FOR ALL ENTRIES IN @members
      WHERE FileId = @members-FileId
      INTO TABLE @DATA(it_sodata).

    DATA(n1) = 0.

    LOOP AT members ASSIGNING FIELD-SYMBOL(<fs_sohead>).
      READ TABLE it_sodata INTO DATA(wa_xldata) WITH KEY FileId =  <fs_sohead>-FileId.

      IF <fs_sohead>-So IS INITIAL.
***        DATA(lv_cid_header) = |My%CID_{ n1 }|.
***
***        APPEND VALUE #(
***          %cid                    = lv_cid_header
***          SalesOrderType          = 'TA'
***          SalesOrganization       = wa_xldata-Vkorg
***          DistributionChannel     = wa_xldata-Vtweg
***          SoldToParty             = wa_xldata-Kunnr
***          OrganizationDivision    = wa_xldata-Spart
***          PurchaseOrderByCustomer = wa_xldata-Bstkd
***          CustomerPurchaseOrderDate = wa_xldata-Bstdk
***          RequestedDeliveryDate   = wa_xldata-ReqDelvDt
***          IncotermsClassification = wa_xldata-Inco1
***          IncotermsLocation1 = wa_xldata-IncoLoc1
***
***          %control-SalesOrderType      = cl_abap_behv=>flag_changed
***          %control-SalesOrganization   = cl_abap_behv=>flag_changed
***          %control-DistributionChannel = cl_abap_behv=>flag_changed
***          %control-OrganizationDivision = cl_abap_behv=>flag_changed
***          %control-SoldToParty         = cl_abap_behv=>flag_changed
***          %control-PurchaseOrderByCustomer  = cl_abap_behv=>flag_changed
***          %control-CustomerPurchaseOrderDate  = cl_abap_behv=>flag_changed
***          %control-RequestedDeliveryDate  = cl_abap_behv=>flag_changed
***          %control-IncotermsClassification  = cl_abap_behv=>flag_changed
***          %control-IncotermsLocation1  = cl_abap_behv=>flag_changed
***        ) TO lt_so_header.

        lt_so_header = VALUE #( (    %cid  = 'H001'
                                   %data = VALUE #( salesordertype         = 'TA'
                                                   salesorganization       = wa_xldata-Vkorg
                                                   distributionchannel     = wa_xldata-Vtweg
                                                   organizationdivision    = wa_xldata-Spart
                                                   soldtoparty             = wa_xldata-Kunnr
                                                   purchaseorderbycustomer = wa_xldata-Bstkd
                                                   CustomerPaymentTerms    = '0001'
                                                   pricingdate             = lv_date
                                                   requesteddeliverydate   = lv_date
*                                                   shippingcondition       = <fs_header>-shipcondition
                                                   )

                                   %control = VALUE #(
                                                   salesordertype          = if_abap_behv=>mk-on
                                                   salesorganization       = if_abap_behv=>mk-on
                                                   distributionchannel     = if_abap_behv=>mk-on
                                                   organizationdivision    = if_abap_behv=>mk-on
                                                   soldtoparty             = if_abap_behv=>mk-on
                                                   purchaseorderbycustomer = if_abap_behv=>mk-on
                                                   pricingdate             = if_abap_behv=>mk-on
                                                   requesteddeliverydate   = if_abap_behv=>mk-on
                                                   CustomerPaymentTerms    = if_abap_behv=>mk-on
*                                                   shippingcondition       = if_abap_behv=>mk-on
                                                   ) ) ).

        sort it_sodata by FileId LineNumber .
        LOOP AT it_sodata ASSIGNING FIELD-SYMBOL(<fs_xldata>) WHERE FileId =  <fs_sohead>-FileId .

         append  VALUE #( %cid_ref = <fs_xldata>-LineNumber   "<<< must refer to ITEM %cid
           %target = VALUE #(
             ( %cid = |'P001_'{ <fs_xldata>-LineNumber }|
               conditiontype = 'ZESP'
               conditionrateamount = <fs_xldata>-BasePrice
               conditioncurrency   = <fs_xldata>-Currency
               conditionquantity   = '1'
               ConditionQuantityUnit = 'EA'
               %control-conditiontype = if_abap_behv=>mk-on
               %control-conditionrateamount = if_abap_behv=>mk-on
               %control-conditioncurrency = if_abap_behv=>mk-on
               %control-conditionquantity = if_abap_behv=>mk-on
               %control-ConditionQuantityUnit = if_abap_behv=>mk-on ) ) )  to lt_so_prcd .


*          append wa_so_prcd to lt_so_prcd  .

          APPEND VALUE #(         %cid                           = <fs_xldata>-LineNumber

                                product                        = <fs_xldata>-Matnr
                                %control-product               = if_abap_behv=>mk-on

                                materialbycustomer             = <fs_xldata>-Matnr
                                %control-materialbycustomer    = if_abap_behv=>mk-on

                                requestedquantity              = <fs_xldata>-Quantity
                                %control-requestedquantity     = if_abap_behv=>mk-on

                                requestedquantityunit          = <fs_xldata>-Unit
                                %control-requestedquantityunit = if_abap_behv=>mk-on

                                plant                          = <fs_xldata>-Plant
                                %control-plant                 = if_abap_behv=>mk-on

                                Batch                          = <fs_xldata>-Batch
                                %control-Batch                 = if_abap_behv=>mk-on

                                storagelocation                = <fs_xldata>-Sloc
                                %control-storagelocation       = if_abap_behv=>mk-on
*                                TransactionCurrency            = <fs_xldata>-Currency
*                                %control-TransactionCurrency   = if_abap_behv=>mk-on
*                                netamount                          = <fs_xldata>-BasePrice
*                                %control-netamount                 = if_abap_behv=>mk-on

                                )  TO wa_so_item-%target.



          lt_so_item =  VALUE #( ( %cid_ref = 'H001'
                          salesorder = space
                          %target =  wa_so_item-%target
                           ) ).
        ENDLOOP.

***        MODIFY ENTITIES OF i_salesordertp
***          FORWARDING PRIVILEGED
***          ENTITY salesorder
***          CREATE
***          FROM lt_so_header
***          CREATE BY \_item FROM lt_so_item
***          ENTITY SalesOrderItem
***          CREATE BY \_ItemPricingElement FROM lt_so_prcd
***          MAPPED DATA(ls_mapped)
***          FAILED DATA(ls_failed)
***          REPORTED DATA(ls_reported).

        MODIFY ENTITIES OF i_salesordertp
               FORWARDING PRIVILEGED
               ENTITY salesorder
               CREATE
               FROM lt_so_header
               CREATE BY \_item FROM lt_so_item
               ENTITY SalesOrderItem
               CREATE BY \_ItemPricingElement FROM lt_so_prcd
               MAPPED DATA(ls_mapped)
               FAILED DATA(ls_failed)
               REPORTED DATA(ls_reported).

        IF ls_failed IS NOT INITIAL.
*          IF ls_reported-salesorder IS INITIAL.
          LOOP AT ls_reported-salesorder ASSIGNING FIELD-SYMBOL(<ls_reported_deep>).
            lv_result = <ls_reported_deep>-%msg->if_message~get_text( ).
          ENDLOOP.

*          ENDIF.
        ELSE.

        ENDIF.

        zbp_i_soinv_updt=>mapped_sales_order = ls_mapped.

        LOOP AT keys INTO DATA(key).
          IF line_exists( members[ FileId = key-FileId ] ).
            update_line-%tky                   = key-%tky.
            update_line-So                  = 'X'.
            APPEND update_line TO update_lines.
          ENDIF.
        ENDLOOP.

        MODIFY ENTITIES OF zi_soinv_updt IN LOCAL MODE
              ENTITY zi_soinv_updt
                UPDATE
                  FIELDS ( So )
                  WITH update_lines
                  REPORTED reported
                  FAILED failed
                  MAPPED mapped.

        IF failed IS INITIAL.
          "Read the changed data for action result
          READ ENTITIES OF zi_soinv_updt IN LOCAL MODE
            ENTITY zi_soinv_updt
              ALL FIELDS WITH
              CORRESPONDING #( keys )
            RESULT DATA(result_read).
          "return result entities
          result = VALUE #( FOR result_order IN result_read ( %tky   = result_order-%tky
                                                              %param = result_order ) ).
        ENDIF.

      ENDIF.
      CLEAR : ls_failed , ls_mapped , ls_reported .
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.

CLASS lsc_ZI_SOINV_UPDT DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_ZI_SOINV_UPDT IMPLEMENTATION.

  METHOD save_modified.

    IF zbp_i_soinv_updt=>mapped_sales_order IS NOT INITIAL .
*       AND update IS NOT INITIAL.
      LOOP AT zbp_i_soinv_updt=>mapped_sales_order-salesorder ASSIGNING FIELD-SYMBOL(<fs_pr_mapped>).
        CONVERT KEY OF I_SalesOrderTP FROM <fs_pr_mapped>-%pid TO DATA(ls_pr_key).
        <fs_pr_mapped>-SalesOrder = ls_pr_key-SalesOrder.
      ENDLOOP.
      IF ls_pr_key-SalesOrder IS NOT INITIAL.

        LOOP AT update-zi_soinv_updt INTO  DATA(ls_so). " WHERE %control-OverallStatus = if_abap_behv=>mk-on.
*      DATA(creation_date) = cl_abap_context_info=>get_system_date(  ).
          UPDATE zso_inv_db SET so = @ls_pr_key-SalesOrder
           WHERE file_id = @ls_so-FileId.

          UPDATE zso_excel_user SET so = @ls_pr_key-SalesOrder
          WHERE file_id =  @ls_so-FileId .
          .
        ENDLOOP.
      ENDIF.
    ENDIF.

    IF zbp_i_soinv_updt=>mapped_delivery IS NOT INITIAL .
*       AND update IS NOT INITIAL.
      LOOP AT zbp_i_soinv_updt=>mapped_delivery-outbounddelivery ASSIGNING FIELD-SYMBOL(<fs_pr_mapped_delv>).
        CONVERT KEY OF I_OutboundDeliveryTP FROM <fs_pr_mapped_delv>-%pid TO DATA(ls_pr_key1).
        <fs_pr_mapped_delv>-OutboundDelivery = ls_pr_key1-OutboundDelivery.
      ENDLOOP.
      IF ls_pr_key1-OutboundDelivery IS NOT INITIAL.

        LOOP AT update-zi_soinv_updt INTO  DATA(ls_so2). " WHERE %control-OverallStatus = if_abap_behv=>mk-on.
*      DATA(creation_date) = cl_abap_context_info=>get_system_date(  ).
          UPDATE zso_inv_db SET delv = @ls_pr_key1-OutboundDelivery
           WHERE file_id = @ls_so2-FileId.

          UPDATE zso_excel_user SET delv = @ls_pr_key1-OutboundDelivery
          WHERE file_id =  @ls_so2-FileId .

        ENDLOOP.
      ENDIF.
    ENDIF.


    LOOP AT update-zi_soinv_updt INTO  DATA(ls_inv). " WHERE %control-OverallStatus = if_abap_behv=>mk-on.
*      DATA(creation_date) = cl_abap_context_info=>get_system_date(  ).
      SELECT SINGLE * FROM zso_excel_user WHERE file_id = @ls_inv-FileId
        INTO @DATA(wa_inv).

      UPDATE zso_inv_db SET inv = @wa_inv-inv_no
       WHERE file_id = @ls_so-FileId.

      CLEAR : wa_inv.
    ENDLOOP.
***    IF zbp_i_pogrnmiro=>mapped_material_document IS NOT INITIAL
***        AND update IS NOT INITIAL.
***      LOOP AT zbp_i_pogrnmiro=>mapped_material_document-materialdocument ASSIGNING FIELD-SYMBOL(<fs_md_mapped>).
***        CONVERT KEY OF i_materialdocumenttp FROM <fs_md_mapped>-%pid TO DATA(ls_md_key).
***        <fs_md_mapped>-MaterialDocument = ls_md_key-MaterialDocument.
***        <fs_md_mapped>-MaterialDocumentYear = ls_md_key-MaterialDocumentYear.
***      ENDLOOP.
***      LOOP AT update-zi_pogrnmiro INTO  ls_pogrnmiro. " WHERE %control-OverallStatus = if_abap_behv=>mk-on.
***        " Creates internal table with instance data
****      DATA(creation_date) = cl_abap_context_info=>get_system_date(  ).
***        UPDATE zmm_pogrnmiro SET mblnr = @ls_md_key-MaterialDocument,
***                                 mjahr = @ls_md_key-MaterialDocumentYear
***         WHERE id = @ls_pogrnmiro-id.
***      ENDLOOP.
***
***    ENDIF.

  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
