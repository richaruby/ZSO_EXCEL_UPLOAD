CLASS lhc_ZI_SO_DATA_BOI DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zi_so_data_boi RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zi_so_data_boi RESULT result.

    METHODS CreateSo FOR MODIFY
      IMPORTING keys FOR ACTION zi_so_data_boi~CreateSo RESULT result.

    METHODS CreateDelv FOR MODIFY
      IMPORTING keys FOR ACTION zi_so_data_boi~CreateDelv RESULT result.

    METHODS CreateInv FOR MODIFY
      IMPORTING keys FOR ACTION zi_so_data_boi~CreateInv RESULT result.

ENDCLASS.

CLASS lhc_ZI_SO_DATA_BOI IMPLEMENTATION.

  METHOD get_instance_features.
  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD CreateSo.

    DATA lt_so_header TYPE TABLE FOR CREATE I_SalesOrderTP.
    DATA : lt_so_item TYPE TABLE FOR CREATE I_SalesOrderTP\_Item,
           lt_so_prcd TYPE TABLE FOR CREATE I_SalesOrderTP\_PricingElement,
           wa_so_prcd LIKE LINE OF lt_so_prcd.

    DATA : lt_so_p TYPE TABLE FOR CREATE i_salesordertp\_partner,
           ls_so_p LIKE LINE OF lt_so_p.

    DATA : update_lines TYPE TABLE FOR UPDATE zi_so_exluser,
           update_line  TYPE STRUCTURE FOR UPDATE zi_so_exluser,
           lv_posnr     TYPE posnr,
           lv_result    TYPE string.

    READ ENTITIES OF zi_so_data_boi IN LOCAL MODE
     ENTITY zi_so_data_boi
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

      IF <fs_sohead>-SalesOrder IS INITIAL.
        DATA(lv_cid_header) = |My%CID_{ n1 }|.

        APPEND VALUE #(
          %cid                    = lv_cid_header
          SalesOrderType          = wa_xldata-SoType
          SalesOrganization       = wa_xldata-Vkorg
          DistributionChannel     = wa_xldata-Vtweg
          SoldToParty             = wa_xldata-Kunnr
          OrganizationDivision    = wa_xldata-Spart
          PurchaseOrderByCustomer = wa_xldata-Bstkd
          CustomerPurchaseOrderDate = wa_xldata-Bstdk
          RequestedDeliveryDate   = wa_xldata-ReqDelvDt
          IncotermsClassification = wa_xldata-Inco1
          IncotermsLocation1 = wa_xldata-IncoLoc1

          %control-SalesOrderType      = cl_abap_behv=>flag_changed
          %control-SalesOrganization   = cl_abap_behv=>flag_changed
          %control-DistributionChannel = cl_abap_behv=>flag_changed
          %control-OrganizationDivision = cl_abap_behv=>flag_changed
          %control-SoldToParty         = cl_abap_behv=>flag_changed
          %control-PurchaseOrderByCustomer  = cl_abap_behv=>flag_changed
          %control-CustomerPurchaseOrderDate  = cl_abap_behv=>flag_changed
          %control-RequestedDeliveryDate  = cl_abap_behv=>flag_changed
          %control-IncotermsClassification  = cl_abap_behv=>flag_changed
          %control-IncotermsLocation1  = cl_abap_behv=>flag_changed
        ) TO lt_so_header.


        LOOP AT it_sodata ASSIGNING FIELD-SYMBOL(<fs_xldata>) WHERE FileId =  <fs_sohead>-FileId .
          lv_posnr += 10 .
          APPEND VALUE #(
            %cid_ref = lv_cid_header
            %target  = VALUE #(
              (
                %cid                  = |My%CID_ITEM{ lv_posnr }|
                product               = <fs_xldata>-Matnr
                RequestedQuantity     = <fs_xldata>-Quantity
                RequestedQuantityUnit = <fs_xldata>-Unit
                Plant                 = <fs_xldata>-Plant
                storagelocation       = <fs_xldata>-Sloc
                NetAmount             = <fs_xldata>-BasePrice

                %control-product               = cl_abap_behv=>flag_changed
                %control-RequestedQuantity     = cl_abap_behv=>flag_changed
                %control-RequestedQuantityUnit = cl_abap_behv=>flag_changed
                %control-Plant                 = cl_abap_behv=>flag_changed
              )
            )
          ) TO lt_so_item.


        ENDLOOP.

        MODIFY ENTITIES OF i_salesordertp
          FORWARDING PRIVILEGED
          ENTITY salesorder
          CREATE
          FROM lt_so_header
          CREATE BY \_item FROM lt_so_item
*            CREATE BY \_PricingElement FROM lt_so_prcd
          MAPPED DATA(ls_mapped)
          FAILED DATA(ls_failed)
          REPORTED DATA(ls_reported).

        IF ls_failed IS NOT INITIAL.
          IF ls_reported-salesorder IS INITIAL.
            LOOP AT ls_reported-salesorder ASSIGNING FIELD-SYMBOL(<ls_reported_deep>).
              lv_result = <ls_reported_deep>-%msg->if_message~get_text( ).
            ENDLOOP.
          ENDIF.
        ELSE.
          zbp_i_so_data_boi=>mapped_sales_order-salesorder = ls_mapped-salesorder.
        ENDIF.

      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD createdelv.
  ENDMETHOD.

  METHOD createinv.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_ZI_SO_DATA_BOI DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_ZI_SO_DATA_BOI IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
