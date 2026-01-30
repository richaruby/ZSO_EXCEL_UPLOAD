CLASS lhc_XLHead DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR XLHead RESULT result.

    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE XLHead.

    METHODS uploadExcelData FOR MODIFY
      IMPORTING keys FOR ACTION XLHead~uploadExcelData RESULT result.

**    METHODS socreate FOR MODIFY
**      IMPORTING keys FOR ACTION XLHead~socreate RESULT result.


    METHODS FillFileStatus FOR DETERMINE ON MODIFY
      IMPORTING keys FOR XLHead~FillFileStatus.

    METHODS FillSelectedStatus FOR DETERMINE ON MODIFY
      IMPORTING keys FOR XLHead~FillSelectedStatus.

ENDCLASS.

CLASS lhc_XLHead IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

***  METHOD socreate .
***    DATA lt_so_header TYPE TABLE FOR CREATE I_SalesOrderTP.
***    DATA : lt_so_item TYPE TABLE FOR CREATE I_SalesOrderTP\_Item,
***           lt_so_prcd TYPE TABLE FOR CREATE I_SalesOrderTP\_PricingElement,
***           wa_so_prcd LIKE LINE OF lt_so_prcd.
***
***    DATA : lt_so_p TYPE TABLE FOR CREATE i_salesordertp\_partner,
***           ls_so_p LIKE LINE OF lt_so_p.
***
***    DATA : update_lines TYPE TABLE FOR UPDATE zi_so_exluser,
***           update_line  TYPE STRUCTURE FOR UPDATE zi_so_exluser,
***           lv_posnr     TYPE posnr,
***           lv_result    TYPE string.
***
***    DATA(n1) = 0.
***
***    READ ENTITIES OF zi_so_exluser IN LOCAL MODE
***    ENTITY XLHead
***    ALL FIELDS WITH CORRESPONDING #( keys )
***    RESULT DATA(lt_so_XLHead).
***
***    IF lt_so_XLHead IS NOT INITIAL.
***      READ ENTITIES OF zi_so_exluser IN LOCAL MODE
***       ENTITY XLHead BY \_XLData
***       ALL FIELDS WITH CORRESPONDING #( keys )
***       RESULT DATA(lt_existing_XLData).
***
***      LOOP AT lt_so_XLHead ASSIGNING FIELD-SYMBOL(<fs_sohead>).
***        READ TABLE lt_existing_XLData INTO DATA(wa_xldata) WITH KEY FileId =  <fs_sohead>-FileId.
***
***        IF <fs_sohead>-So IS INITIAL.
***          DATA(lv_cid_header) = |My%CID_{ n1 }|.
***
***          APPEND VALUE #(
***            %cid                    = lv_cid_header
***            SalesOrderType          = wa_xldata-SoType
***            SalesOrganization       = wa_xldata-Vkorg
***            DistributionChannel     = wa_xldata-Vtweg
***            SoldToParty             = wa_xldata-Kunnr
***            OrganizationDivision    = wa_xldata-Spart
***            PurchaseOrderByCustomer = wa_xldata-Bstkd
***            CustomerPurchaseOrderDate = wa_xldata-Bstdk
***            RequestedDeliveryDate   = wa_xldata-ReqDelvDt
***            IncotermsClassification = wa_xldata-Inco1
***            IncotermsLocation1 = wa_xldata-IncoLoc1
***
***            %control-SalesOrderType      = cl_abap_behv=>flag_changed
***            %control-SalesOrganization   = cl_abap_behv=>flag_changed
***            %control-DistributionChannel = cl_abap_behv=>flag_changed
***            %control-OrganizationDivision = cl_abap_behv=>flag_changed
***            %control-SoldToParty         = cl_abap_behv=>flag_changed
***            %control-PurchaseOrderByCustomer  = cl_abap_behv=>flag_changed
***            %control-CustomerPurchaseOrderDate  = cl_abap_behv=>flag_changed
***            %control-RequestedDeliveryDate  = cl_abap_behv=>flag_changed
***            %control-IncotermsClassification  = cl_abap_behv=>flag_changed
***            %control-IncotermsLocation1  = cl_abap_behv=>flag_changed
***          ) TO lt_so_header.
***
***
***          LOOP AT lt_existing_XLData ASSIGNING FIELD-SYMBOL(<fs_xldata>) WHERE FileId =  <fs_sohead>-FileId .
***            lv_posnr += 10 .
***            APPEND VALUE #(
***              %cid_ref = lv_cid_header
***              %target  = VALUE #(
***                (
***                  %cid                  = |My%CID_ITEM{ lv_posnr }|
***                  product               = <fs_xldata>-Matnr
***                  RequestedQuantity     = <fs_xldata>-Quantity
***                  RequestedQuantityUnit = <fs_xldata>-Unit
***                  Plant                 = <fs_xldata>-Plant
***                  storagelocation       = <fs_xldata>-Sloc
***                  NetAmount             = <fs_xldata>-BasePrice
***
***                  %control-product               = cl_abap_behv=>flag_changed
***                  %control-RequestedQuantity     = cl_abap_behv=>flag_changed
***                  %control-RequestedQuantityUnit = cl_abap_behv=>flag_changed
***                  %control-Plant                 = cl_abap_behv=>flag_changed
***                )
***              )
***            ) TO lt_so_item.
***
******            APPEND VALUE #(
******           %cid_ref = |My%CID_ITEM{ lv_posnr }|
******           %target  = VALUE #(
******             (
******               conditiontype          = 'ZESP'
******               ConditionRateAmount     = <fs_xldata>-BasePrice
******               conditioncurrency      = <fs_xldata>-Currency
*******              con      = abap_true
******               pricingprocedurestep   = '10'
******               pricingprocedurecounter = '01'
******
******                 %control-conditiontype           = cl_abap_behv=>flag_changed
******                  %control-ConditionRateAmount    = cl_abap_behv=>flag_changed
******                  %control-conditioncurrency      = cl_abap_behv=>flag_changed
******                  %control-pricingprocedurestep   = cl_abap_behv=>flag_changed
******                  %control-pricingprocedurecounter   = cl_abap_behv=>flag_changed
******             )
******           )
******         ) TO lt_so_prcd.
***
***
***
***
***          ENDLOOP.
***
***          MODIFY ENTITIES OF i_salesordertp
***            FORWARDING PRIVILEGED
***            ENTITY salesorder
***            CREATE
***            FROM lt_so_header
***            CREATE BY \_item FROM lt_so_item
****            CREATE BY \_PricingElement FROM lt_so_prcd
***            MAPPED DATA(ls_mapped)
***            FAILED DATA(ls_failed)
***            REPORTED DATA(ls_reported).
***
***          IF ls_failed IS NOT INITIAL.
***            IF ls_reported-salesorder IS INITIAL.
***              LOOP AT ls_reported-salesorder ASSIGNING FIELD-SYMBOL(<ls_reported_deep>).
***                lv_result = <ls_reported_deep>-%msg->if_message~get_text( ).
***              ENDLOOP.
***
***            ENDIF.
***
***          ELSE.
***            IF ls_mapped-salesorder IS NOT INITIAL.
***              LOOP AT lt_so_XLHead INTO DATA(ls_user).
***                LOOP AT ls_mapped-salesorder ASSIGNING FIELD-SYMBOL(<fs_pr_mapped>).
***                  CONVERT KEY OF i_salesordertp FROM <fs_pr_mapped>-%pid TO DATA(ls_pr_key).
***                  <fs_pr_mapped>-SalesOrder = ls_pr_key-SalesOrder.
***                ENDLOOP.
***
***                MODIFY ENTITIES OF zi_so_exluser IN LOCAL MODE
***                  ENTITY XLHead
***                  UPDATE FIELDS ( So )
***                  WITH VALUE #(
***                    (
***                      %tky                   = ls_user-%tky
***                      %data-So       = <fs_pr_mapped>-SalesOrder
***                      %control-So    = if_abap_behv=>mk-on
***                    )
***                  ).
***
***              ENDLOOP.
***            ENDIF.
***          ENDIF.
***
***        ENDIF.
***
***
***      ENDLOOP.
***    ENDIF.
***  ENDMETHOD.

  METHOD earlynumbering_create.

    DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).

***    IF zmaks_cl_bp_xl_user=>mapped_purchase_order1-purchaseorder IS NOT INITIAL.
***      LOOP AT zmaks_cl_bp_xl_user=>mapped_purchase_order1-purchaseorder ASSIGNING FIELD-SYMBOL(<fs_pr_mapped>).
***        CONVERT KEY OF i_purchaseordertp_2 FROM <fs_pr_mapped>-%pid TO DATA(ls_pr_key).
***        <fs_pr_mapped>-PurchaseOrder = ls_pr_key-PurchaseOrder.
***      ENDLOOP.
****
****      LOOP AT update-zr_n4_api_cview INTO  DATA(ls_poadd). " WHERE %control-OverallStatus = if_abap_behv=>mk-on.
****        " Creates internal table with instance data
****        DATA(creation_date) = cl_abap_context_info=>get_system_date(  ).
****        UPDATE ztt_so_api_02 SET banfn = @ls_pr_key-purchaserequisition
****         WHERE salesorder = @ls_poadd-salesorder.
****
****        UPDATE ztt_api_master04  SET banfn = @ls_pr_key-purchaserequisition
****         WHERE salesorder = @ls_poadd-salesorder
****         AND   materialbycustomer = @ls_poadd-materialbycustomer
****         AND   kunnr = @ls_poadd-kunnr
****         AND   posnr = @ls_poadd-posnr.
****
****      ENDLOOP.
***
***    ENDIF.

    LOOP AT entities ASSIGNING FIELD-SYMBOL(<lfs_entities>).

      APPEND CORRESPONDING #( <lfs_entities> ) TO mapped-xlhead
        ASSIGNING FIELD-SYMBOL(<lfs_xlhead>).

      <lfs_xlhead>-EndUser = lv_user.

      IF <lfs_xlhead>-FileId IS INITIAL.
        TRY.
            <lfs_xlhead>-FileId = cl_system_uuid=>create_uuid_x16_static( ).
          CATCH cx_uuid_error.
            " Do nothing – proceed to next entry
        ENDTRY.
      ENDIF.

    ENDLOOP.


  ENDMETHOD.

  METHOD uploadExcelData.

    DATA:
      lt_rows         TYPE STANDARD TABLE OF string,
      lv_content      TYPE string,
      lo_table_descr  TYPE REF TO cl_abap_tabledescr,
      lo_struct_descr TYPE REF TO cl_abap_structdescr,
      lt_excel        TYPE STANDARD TABLE OF zso_excel_data, "zmaks_cl_bp_xl_user=>gty_gr_xl,
      wa_excel        TYPE zso_excel_data,
      lt_excel1       TYPE STANDARD TABLE OF zso_cl_bp_xl_user=>gty_so_xl1,
      lt_data         TYPE TABLE FOR CREATE zi_so_exluser\_XLData,
      lv_index        TYPE sy-index,
      lv_posnr        TYPE I_BillingDocumentItem-BillingDocumentItem.


*******************************************BOI DD ******************************************************
    DATA:
      lv_matnr(18) TYPE c,
      lv_kunnr(10) TYPE c,
      pymt_trm     TYPE i_purchaseordertp_2-PaymentTerms.

*******************************************BOI DD END******************************************************
    DATA(n2) = 0.

    FIELD-SYMBOLS:
      <lfs_col_header> TYPE string.

    DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).

    READ ENTITIES OF zi_so_exluser IN LOCAL MODE
      ENTITY XLHead
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_file_entity).

    DATA(lv_attachment) = lt_file_entity[ 1 ]-attachment.
    CHECK lv_attachment IS NOT INITIAL.

    " Move Excel Data to Internal Table
    DATA(lo_xlsx) = xco_cp_xlsx=>document->for_file_content(
                      iv_file_content = lv_attachment
                    )->read_access( ).

    DATA(lo_worksheet) = lo_xlsx->get_workbook( )->worksheet->at_position( 1 ).

    DATA(lo_selection_pattern) =
      xco_cp_xlsx_selection=>pattern_builder->simple_from_to( )->get_pattern( ).

    DATA(lo_execute) = lo_worksheet->select(
                         lo_selection_pattern
                       )->row_stream( )->operation->write_to(
*                         REF #( lt_excel )
                          REF #( lt_excel1 )
                       ).

    lo_execute->set_value_transformation(
      xco_cp_xlsx_read_access=>value_transformation->string_value
    )->if_xco_xlsx_ra_operation~execute( ).

    " Get number of columns in upload file for validation
    TRY.
        lo_table_descr ?= cl_abap_tabledescr=>describe_by_data(
*                            p_data = lt_excel
                             p_data = lt_excel1
                          ).

        lo_struct_descr ?= lo_table_descr->get_table_line_type( ).

        DATA(lv_no_of_cols) = lines( lo_struct_descr->components ).

      CATCH cx_sy_move_cast_error.
        " Implement error handling
    ENDTRY.


    DELETE lt_excel1 INDEX 1 .


*    DELETE lt_excel INDEX 1.
*    DELETE lt_excel WHERE po_number IS INITIAL.

    LOOP AT lt_excel1 ASSIGNING FIELD-SYMBOL(<fs_excel_n1>).

      n2 += 1.
      lv_posnr += 10 .
*      wa_excel-po_item
      lv_kunnr = <fs_excel_n1>-kunnr .
      lv_kunnr = |{ lv_kunnr ALPHA = IN }|.
      lv_posnr = |{ lv_posnr ALPHA = IN }|.
      pymt_trm = <fs_excel_n1>-pymt_trm .
      pymt_trm = |{ pymt_trm ALPHA = IN }|.
      lv_matnr = <fs_excel_n1>-matnr .
      lv_matnr = |{ lv_matnr ALPHA = IN }|.
      wa_excel-so_type   = <fs_excel_n1>-so_type.
      wa_excel-vkorg     = <fs_excel_n1>-vkorg.
      wa_excel-vtweg     = <fs_excel_n1>-vtweg.
      wa_excel-spart     = <fs_excel_n1>-spart.
      wa_excel-pymt_trm  = <fs_excel_n1>-pymt_trm.
      wa_excel-plant     = <fs_excel_n1>-plant.
      wa_excel-kunnr     = lv_kunnr.
      wa_excel-matnr     = lv_matnr .
      wa_excel-posnr     = lv_posnr .
      wa_excel-qty       = <fs_excel_n1>-qty.
      wa_excel-base_price     = <fs_excel_n1>-base_price.
      wa_excel-bstdk     = <fs_excel_n1>-bstdk.
      wa_excel-bstkd     = <fs_excel_n1>-bstkd.
      wa_excel-sloc     = <fs_excel_n1>-sloc.
      wa_excel-batch     = |{ <fs_excel_n1>-batch ALPHA = IN }|.
      wa_excel-currency  = <fs_excel_n1>-currency.
      wa_excel-exch_rt  = <fs_excel_n1>-exch_rt.
      wa_excel-inco1      = <fs_excel_n1>-inco1.
      wa_excel-inco_loc1 = <fs_excel_n1>-inco_loc1.
      wa_excel-inco_tr_loc = <fs_excel_n1>-inco_tr_loc.
      wa_excel-delv_priority    = <fs_excel_n1>-delv_priority.

      APPEND wa_excel TO lt_excel.
      CLEAR : wa_excel, lv_kunnr , pymt_trm, lv_matnr .

    ENDLOOP.


    " Fill Line ID / Line Number
    TRY.
        DATA(lv_line_id) = cl_system_uuid=>create_uuid_x16_static( ).
      CATCH cx_uuid_error.
    ENDTRY.

    LOOP AT lt_excel ASSIGNING FIELD-SYMBOL(<lfs_excel>).

      <lfs_excel>-line_id     = lv_line_id.
      <lfs_excel>-line_no     = sy-tabix.

    ENDLOOP.

    " Prepare Data for Child Entity (XLData)
    lt_data = VALUE #(
      (
        %cid_ref  = keys[ 1 ]-%cid_ref
        %is_draft = keys[ 1 ]-%is_draft
        EndUser   = keys[ 1 ]-EndUser
        FileId    = keys[ 1 ]-FileId
        %target   = VALUE #(
          FOR lwa_excel IN lt_excel
          (
                "      %cid      = |{ lwa_excel-po_number }_{ lwa_excel-po_item }_{ lwa_excel-site_id }|
            %cid      = keys[ 1 ]-%cid_ref
            %is_draft = keys[ 1 ]-%is_draft
            %data     = VALUE #(
              EndUser        = keys[ 1 ]-EndUser
              FileId         = keys[ 1 ]-FileId
              LineId         = lwa_excel-line_id
              LineNumber     = lwa_excel-line_no
                SoType          = lwa_excel-so_type
                Vkorg         = lwa_excel-vkorg
                Vtweg          = lwa_excel-vtweg
                Spart          = lwa_excel-spart
                Kunnr          = lwa_excel-kunnr
                PymtTrm        = lwa_excel-pymt_trm

                Plant          = lwa_excel-plant
                sloc           = lwa_excel-sloc
                Matnr          = lwa_excel-matnr
                posnr          = lwa_excel-posnr

                Quantity        = lwa_excel-qty
                Unit            = lwa_excel-unit

                BasePrice       = lwa_excel-base_price
                Currency        = lwa_excel-currency

                batch           = lwa_excel-batch

                bstdk           = lwa_excel-bstdk
                bstkd           = lwa_excel-bstkd
                DelvPriority    = lwa_excel-delv_priority
                ExchRt          = lwa_excel-exch_rt
                Inco1           = lwa_excel-inco1
                IncoLoc1        = lwa_excel-inco_loc1
                IncoTrLoc       = lwa_excel-inco_tr_loc

            )
                     %control = VALUE #(
            EndUser        = if_abap_behv=>mk-on
            FileId         = if_abap_behv=>mk-on
            LineId         = if_abap_behv=>mk-on
            LineNumber     = if_abap_behv=>mk-on
            SoType        = if_abap_behv=>mk-on
            Vkorg         = if_abap_behv=>mk-on
            Vtweg         = if_abap_behv=>mk-on
            Spart         = if_abap_behv=>mk-on
            Kunnr         = if_abap_behv=>mk-on
            PymtTrm       = if_abap_behv=>mk-on
            Plant         = if_abap_behv=>mk-on
            Sloc          = if_abap_behv=>mk-on
            Matnr         = if_abap_behv=>mk-on
            posnr         = if_abap_behv=>mk-on
            Quantity      = if_abap_behv=>mk-on
            Unit          = if_abap_behv=>mk-on
            BasePrice     = if_abap_behv=>mk-on
            Currency      = if_abap_behv=>mk-on
            Batch         = if_abap_behv=>mk-on
            Bstdk         = if_abap_behv=>mk-on
            Bstkd         = if_abap_behv=>mk-on
            DelvPriority  = if_abap_behv=>mk-on
            ExchRt        = if_abap_behv=>mk-on
            Inco1         = if_abap_behv=>mk-on
            IncoLoc1      = if_abap_behv=>mk-on
            IncoTrLoc     = if_abap_behv=>mk-on


          )
        )
      )
    )
  ).

    " Delete Existing entry for user if any
    READ ENTITIES OF zi_so_exluser IN LOCAL MODE
      ENTITY XLHead BY \_XLData
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_existing_XLData).

    IF lt_existing_XLData IS NOT INITIAL.

      MODIFY ENTITIES OF zi_so_exluser IN LOCAL MODE
        ENTITY XLData
        DELETE FROM VALUE #(
          FOR lwa_data IN lt_existing_XLData
          (
            %key      = lwa_data-%key
            %is_draft = lwa_data-%is_draft
          )
        )
        MAPPED   DATA(lt_del_mapped)
        REPORTED DATA(lt_del_reported)
        FAILED   DATA(lt_del_failed).

    ENDIF.

    "Add New Entry for XLData (association)
    MODIFY ENTITIES OF zi_so_exluser IN LOCAL MODE
      ENTITY XLHead CREATE BY \_XLData
      AUTO FILL CID WITH lt_data.


    "Modify Status
    MODIFY ENTITIES OF zi_so_exluser IN LOCAL MODE
      ENTITY XLHead
      UPDATE FROM VALUE #(
        (
          %tky                 = lt_file_entity[ 1 ]-%tky  "keys[ 1 ]-%tky
          FileStatus           = 'File Uploaded'
          %control-FileStatus  = if_abap_behv=>mk-on
        )
      )
      MAPPED DATA(lt_upd_mapped)
      FAILED DATA(lt_upd_failed)
      REPORTED DATA(lt_upd_reported).

    "Read Updated Entry
    READ ENTITIES OF zi_so_exluser IN LOCAL MODE
      ENTITY XLHead
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_updated_XLHead).

    "Send Status back to front end
    result = VALUE #(
      FOR lwa_upd_head IN lt_updated_XLHead
      (
        %tky      = lwa_upd_head-%tky
        %is_draft = lwa_upd_head-%is_draft
        %param    = lwa_upd_head
      )
    ).


  ENDMETHOD.

  METHOD FillFileStatus.

    " Read the data to be modified
    READ ENTITIES OF zi_so_exluser IN LOCAL MODE
      ENTITY XLHead
      FIELDS ( EndUser FileStatus )
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_user).

    " Update File Status
    LOOP AT lt_user INTO DATA(ls_user).

      MODIFY ENTITIES OF zi_so_exluser IN LOCAL MODE
        ENTITY XLHead
        UPDATE FIELDS ( FileStatus )
        WITH VALUE #(
          (
            %tky                   = ls_user-%tky
            %data-FileStatus       = 'File Not Selected'
            %control-FileStatus    = if_abap_behv=>mk-on
          )
        ).

    ENDLOOP.

  ENDMETHOD.

  METHOD FillSelectedStatus.
    " Delete existing XLData (if any)
    READ ENTITIES OF zi_so_exluser IN LOCAL MODE
      ENTITY XLHead BY \_XLData
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_existing_xldata).

    IF lt_existing_xldata IS NOT INITIAL.

      MODIFY ENTITIES OF zi_so_exluser IN LOCAL MODE
        ENTITY XLData
        DELETE FROM VALUE #(
          FOR lwa_data IN lt_existing_xldata
          (
            %key        = lwa_data-%key
            %is_draft   = lwa_data-%is_draft
          )
        ).

    ENDIF.

    " Read XLHead entities and change file status
    READ ENTITIES OF zi_so_exluser IN LOCAL MODE
      ENTITY XLHead
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_xlhead).

    " Update File Status
    LOOP AT lt_xlhead INTO DATA(ls_xlhead).

      MODIFY ENTITIES OF zi_so_exluser IN LOCAL MODE
        ENTITY XLHead
        UPDATE FIELDS ( FileStatus )
        WITH VALUE #(
          (
            %tky = ls_xlhead-%tky
            %data-FileStatus = COND #(
              WHEN ls_xlhead-Attachment IS INITIAL
                THEN 'File Not Selected'
              ELSE
                'File Selected'
            )
            %control-FileStatus = if_abap_behv=>mk-on
          )
        ).

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
