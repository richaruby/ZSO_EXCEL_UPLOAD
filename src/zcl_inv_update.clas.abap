CLASS zcl_inv_update DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_result,
             id(1)    TYPE c,
             mess(50) TYPE c,
             ins(10)  TYPE c,
             grn(10)  TYPE c,
             inv(10)  TYPE c,
           END OF ty_result.
    TYPES tt_result TYPE STANDARD TABLE OF zso_inv_db WITH EMPTY KEY.
    DATA: it_so_final TYPE  tt_result.
    INTERFACES if_serializable_object .
    INTERFACES if_abap_parallel .

    METHODS constructor
      IMPORTING
        lt_so_details TYPE tt_result .

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_inv_update IMPLEMENTATION.
  METHOD constructor.
    it_so_final = lt_so_details .
  ENDMETHOD.

  METHOD if_abap_parallel~do.

    DATA : lv_inv    TYPE vbeln,
           lv_result TYPE string.

    DATA:
      it_grn TYPE TABLE FOR CREATE i_materialdocumenttp\_MaterialDocumentItem,
      wa_grn LIKE LINE OF it_grn.

    READ TABLE it_so_final INTO DATA(wa_final) INDEX 1.
    IF wa_final-delv IS NOT INITIAL.
      SELECT * FROM I_DeliveryDocumentItem
      WITH PRIVILEGED ACCESS
      WHERE DeliveryDocument = @wa_final-delv
      INTO TABLE @DATA(it_lips).

      IF it_lips IS NOT INITIAL.
        LOOP AT it_lips ASSIGNING FIELD-SYMBOL(<fs_lips>).
          wa_grn = VALUE #(
            %cid_ref = 'CID_001'
            %target  = VALUE #(
              (
                %cid                     = |My%CID_GRN_ITEM{ <fs_lips>-DeliveryDocumentItem }|
                plant                    = <fs_lips>-plant
                material                 = <fs_lips>-Material
                GoodsMovementType        = '601'
                StorageLocation          = <fs_lips>-StorageLocation
                QuantityInEntryUnit      = <fs_lips>-ActualDeliveryQuantity
                EntryUnit                = <fs_lips>-ActualDeliveredQtyInBaseUnit
                GoodsMovementRefDocType  = 'B'
                Batch                    = <fs_lips>-batch
                DeliveryDocument            = <fs_lips>-DeliveryDocument
                DeliveryDocumentItem        = <fs_lips>-DeliveryDocumentItem

                %control = VALUE #(
                  plant                    = cl_abap_behv=>flag_changed
                  material                 = cl_abap_behv=>flag_changed
                  GoodsMovementType        = cl_abap_behv=>flag_changed
                  StorageLocation          = cl_abap_behv=>flag_changed
                  QuantityInEntryUnit      = cl_abap_behv=>flag_changed
                  EntryUnit                = cl_abap_behv=>flag_changed
                  Batch                    = cl_abap_behv=>flag_changed
                  DeliveryDocument         = cl_abap_behv=>flag_changed
                  DeliveryDocumentItem     = cl_abap_behv=>flag_changed
                )
              )
            )
          ).

          APPEND wa_grn TO it_grn.


        ENDLOOP.


**        MODIFY ENTITIES OF i_materialdocumenttp
**        ENTITY MaterialDocument
**        CREATE FROM VALUE #( ( %cid = 'CID_001'
**        goodsmovementcode          = '06'
**        postingdate                = cl_abap_context_info=>get_system_date( ) "creation_date
**        documentdate               = cl_abap_context_info=>get_system_date( )
**        %control-goodsmovementcode = cl_abap_behv=>flag_changed
**        %control-postingdate       = cl_abap_behv=>flag_changed
**        %control-documentdate      = cl_abap_behv=>flag_changed
**        ) )
**
**          ENTITY MaterialDocument
**          CREATE BY \_MaterialDocumentItem
**          FROM it_grn
**          MAPPED DATA(ls_create_mapped)
**          FAILED DATA(ls_create_failed)
**          REPORTED DATA(ls_create_reported).
**
**        IF ls_create_failed IS INITIAL.
**          COMMIT ENTITIES BEGIN
**            RESPONSE OF i_materialdocumenttp
**            FAILED DATA(commit_failed)
**            REPORTED DATA(commit_reported).
**
**          LOOP AT commit_reported-materialdocumentitem ASSIGNING FIELD-SYMBOL(<ls_reported_deep>).
**            DATA(lv_result1) = <ls_reported_deep>-%msg->if_message~get_text( ).
**            DATA(lv_result2) = <ls_reported_deep>-materialdocument.
***            DATA(lv_result3) = <ls_reported_deep>-materialdocumentitem.
**            DATA(lv_result4) = <ls_reported_deep>-materialdocumentyear.
**          ENDLOOP.
**          COMMIT ENTITIES END.
**        ENDIF.


***        MODIFY ENTITIES OF I_OutboundDeliveryTP
***        ENTITY OutboundDelivery
***        EXECUTE PostGoodsMovement
***        FROM VALUE #(
***        ( OutboundDelivery = '0080000001' ) )
***        MAPPED DATA(ls_mapped)
***        REPORTED DATA(ls_reported)
***        FAILED DATA(ls_failed).
***
***        COMMIT ENTITIES.
***
************************************************************by RC ++ 27/1/2026 Begin ************************************************

*************************************************** OD delivery PGI ************************************************************

***        TYPES ty_return TYPE STANDARD TABLE OF zscm_od_delv=>tys_picking_report.
***
***        DATA:
***          ls_parameter         TYPE zscm_od_delv=>tys_parameters_6,
***          la_business_data     TYPE ty_return,
***          lo_http_client       TYPE REF TO if_web_http_client,
***          lo_client_proxy      TYPE REF TO /iwbep/if_cp_client_proxy,
***          lo_function_request  TYPE REF TO /iwbep/if_cp_request_function,
***          lo_function          TYPE REF TO /iwbep/if_cp_resource_function,
***          lo_function_response TYPE REF TO /iwbep/if_cp_response_function.
***
***
***        TRY.
***            DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement(
***                                         comm_scenario  = 'ZCS_OD_DELV'
***                                         service_id     = 'ZCS_OD_DELV_REST' ).
***
***            lo_client_proxy = /iwbep/cl_cp_factory_remote=>create_v2_remote_proxy(
***              EXPORTING
***                 is_proxy_model_key       = VALUE #( repository_id       = 'DEFAULT'
***                                                     proxy_model_id      = 'ZSCM_OD_DELV'
***                                                     proxy_model_version = '0001' )
***                io_http_client             = lo_http_client
***                iv_relative_service_root   = '' ).
***
***            ASSERT lo_http_client IS BOUND.
***
***
**** Prepare parameter
***            ls_parameter = VALUE #(
***                      delivery_document  = wa_final-delv ).
***
***            " Navigate to the resource and create a request for the create operation
***            lo_function = lo_client_proxy->create_resource_for_function( 'POST_GOODS_ISSUE' ).
***            lo_function->set_parameter(  is_parameter = ls_parameter ).
***            lo_function_request = lo_function->create_request( ).
***
***            " Execute the request
***            lo_function_response = lo_function_request->execute( ).
***
***            " Get the after image
***            lo_function_response->get_business_data( IMPORTING ea_response_data = la_business_data ).
***
***          CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote).
***            " Handle remote Exception
***            " It contains details about the problems of your http(s) connection
***
***
***          CATCH /iwbep/cx_gateway INTO DATA(lx_gateway).
***            " Handle Exception
***
***          CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).
***            " Handle Exception
***            RAISE SHORTDUMP lx_web_http_client_error.
***
***        ENDTRY.
*************************************************** OD delivery PGI ************************************************************

************************************************************by RC ++ 27/1/2026 end ************************************************

**************************************************** ++ 28/1/2026 Begin ********************************************************
**        DATA lv_job_text TYPE cl_apj_rt_api=>ty_job_text VALUE 'Delivery PGI'.
**
**        DATA lv_template_name TYPE cl_apj_rt_api=>ty_template_name.
**
**        DATA ls_start_info TYPE cl_apj_rt_api=>ty_start_info.
**        DATA ls_scheduling_info TYPE cl_apj_rt_api=>ty_scheduling_info.
**        DATA ls_end_info TYPE cl_apj_rt_api=>ty_end_info.
**
**        DATA lt_job_parameters TYPE cl_apj_rt_api=>tt_job_parameter_value.
**        DATA ls_job_parameters TYPE cl_apj_rt_api=>ty_job_parameter_value.
**        DATA ls_value TYPE cl_apj_rt_api=>ty_value_range.
**
**        DATA lv_jobname TYPE cl_apj_rt_api=>ty_jobname.
**        DATA lv_jobcount TYPE cl_apj_rt_api=>ty_jobcount.
**
**        DATA lv_status TYPE cl_apj_rt_api=>ty_job_status.
**        DATA lv_statustext TYPE cl_apj_rt_api=>ty_job_status_text.
**
**        DATA ls_ts1 TYPE timestampl.
**        DATA ls_ts2 TYPE timestampl.
**        DATA lv_txt TYPE string.
**        DATA ls_ret TYPE bapiret2.
**
**        " Choose the name of the existing job template.
**        lv_template_name = 'SAP_LE_WS_MONITOR_OUTB_DEL_TEM'.
**
**        GET TIME STAMP FIELD ls_ts1.
**        ls_ts2 = cl_abap_tstmp=>add( tstmp = ls_ts1
**                                     secs  = 3600 ).
**
**        ls_start_info-timestamp = ls_ts2.
**
**        ls_scheduling_info-periodic_granularity = 'D'.
**        ls_scheduling_info-periodic_value = 1.
**        ls_scheduling_info-test_mode = abap_false.
**        ls_scheduling_info-timezone = 'CET'.
**
**        ls_end_info-type = 'NUM'.
**        ls_end_info-max_iterations = 3.
**
**        ls_job_parameters-name = 'P_DELIVERY'.
**
**        ls_value-sign = 'I'.
**        ls_value-option = 'EQ'.
**        ls_value-low = wa_final-delv.
**        APPEND ls_value TO ls_job_parameters-t_value.
**
**        APPEND ls_job_parameters TO lt_job_parameters.
**        CLEAR ls_job_parameters.
**
**        TRY.
**            cl_apj_rt_api=>schedule_job(
**                EXPORTING
**                  iv_job_template_name   = lv_template_name
**                  iv_job_text            = lv_job_text
**                  is_start_info          = ls_start_info
**                  is_scheduling_info     = ls_scheduling_info
**                  is_end_info            = ls_end_info
**                  it_job_parameter_value = lt_job_parameters
**      " The following two parameters are optional. If you pass them, they must have been generated
**      " with the optional call generate_jobkey above.
**      "           iv_jobname             = lv_jobname
**      "           iv_jobcount            = lv_jobcount
**                IMPORTING
**                  ev_jobname             = lv_jobname
**                  ev_jobcount            = lv_jobcount
**              ).
**
**            cl_apj_rt_api=>get_job_status(
**          EXPORTING
**            iv_jobname         = lv_jobname
**            iv_jobcount        = lv_jobcount
**          IMPORTING
**            ev_job_status      = lv_status
**            ev_job_status_text = lv_statustext
**        ).
**
**            cl_apj_rt_api=>cancel_job(
**                EXPORTING
**                  iv_jobname  = lv_jobname
**                  iv_jobcount = lv_jobcount
**              ).
**
**          CATCH cx_apj_rt INTO DATA(exc).
**            lv_txt = exc->get_longtext( ).
**            ls_ret = exc->get_bapiret2( ).
**        ENDTRY.
**************************************************** ++ 28/1/2026 Begin ********************************************************



        MODIFY ENTITIES OF I_BillingDocumentTP
         ENTITY BillingDocument
         EXECUTE CreateFromSDDocument AUTO FILL CID
         WITH VALUE #(
         ( %param = VALUE #( _reference = VALUE #( (
         SDDocument = wa_final-delv
         %control = VALUE #( SDDocument = if_abap_behv=>mk-on ) ) )
         %control = VALUE #( _reference = if_abap_behv=>mk-on ) ) ) )

         RESULT DATA(lt_result_modify)
         FAILED DATA(ls_failed_modify)
         REPORTED DATA(ls_reported_modify).

        LOOP AT ls_reported_modify-billingdocument ASSIGNING FIELD-SYMBOL(<ls_reported_modify>).
          lv_result = <ls_reported_modify>-%msg->if_message~get_text( ).
        ENDLOOP.

        COMMIT ENTITIES BEGIN
         RESPONSE OF I_BillingDocumentTP
         FAILED DATA(ls_failed_commit)
         REPORTED DATA(ls_reported_commit).

        CONVERT KEY OF I_BillingDocumentTP FROM lt_result_modify[ 1 ]-%param-%pid TO DATA(ls_billingdocument).
        IF ls_billingdocument IS NOT INITIAL.

          wa_final-inv = ls_billingdocument-BillingDocument .
          IF ls_billingdocument-BillingDocument IS NOT INITIAL.
            UPDATE zso_excel_user SET inv_no = @ls_billingdocument-BillingDocument
            WHERE file_id =  @wa_final-file_id .
            COMMIT WORK.

            UPDATE zso_inv_db SET inv = @ls_billingdocument-BillingDocument
            WHERE file_id = @wa_final-file_id.
            COMMIT WORK.
          ENDIF.
        ENDIF.

        COMMIT ENTITIES END.
      ENDIF.
    ENDIF.

  ENDMETHOD.

ENDCLASS.
