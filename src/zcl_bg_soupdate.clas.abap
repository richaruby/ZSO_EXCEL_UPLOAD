CLASS zcl_bg_soupdate DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES : if_oo_adt_classrun ,
      if_apj_dt_exec_object,
      if_apj_rt_exec_object.
  PROTECTED SECTION.
  PRIVATE SECTION.
    METHODS: update_SODB.
ENDCLASS.



CLASS ZCL_BG_SOUPDATE IMPLEMENTATION.


  METHOD if_apj_dt_exec_object~get_parameters.


  ENDMETHOD.


  METHOD if_apj_rt_exec_object~execute.
    DATA: application_log           TYPE REF TO if_bali_log,
          application_log_free_text TYPE REF TO if_bali_free_text_setter.
    TRY.
        update_SODB( ).
        application_log = cl_bali_log=>create_with_header(
                                       header = cl_bali_header_setter=>create( object = 'XYZ' " Use your custom log object/subobject
                                                                               subobject = 'INSERT' ) ).
        application_log_free_text = cl_bali_free_text_setter=>create(
                                        severity = if_bali_constants=>c_severity_information " Or c_severity_success
                                        text     = 'Sample data inserted successfully.' ).

        application_log->add_item( item = application_log_free_text ).
        cl_bali_log_db=>get_instance( )->save_log(
            log                        = application_log
            assign_to_current_appl_job = abap_true  ).

      CATCH cx_root INTO DATA(lx_error).

    ENDTRY.
  ENDMETHOD.


  METHOD update_SODB.
    DATA : it_so     TYPE TABLE OF zso_inv_db,
           wa_so     TYPE zso_inv_db,
           it_xldata TYPE TABLE OF  zso_excel_user,
           wa_xldata TYPE zso_excel_user.

    SELECT * FROM zso_excel_user
    INTO TABLE @it_xldata .

    SORT it_xldata  BY file_id .
    DELETE ADJACENT DUPLICATES FROM it_xldata COMPARING file_id .

    LOOP AT it_xldata ASSIGNING FIELD-SYMBOL(<fs_xldata>).
      SELECT COUNT(*) FROM zso_inv_db WHERE file_id = @<fs_xldata>-file_id.
      IF sy-subrc IS NOT INITIAL.
*        READ TABLE lt_excel INTO DATA(wa_excel2) INDEX 1.
        wa_so-file_id = <fs_xldata>-file_id.
        wa_so-so = <fs_xldata>-so.
        wa_so-delv = <fs_xldata>-delv.
        wa_so-inv = <fs_xldata>-inv_no.
        wa_so-created_by = cl_abap_context_info=>get_user_technical_name( ).
        wa_so-created_on = cl_abap_context_info=>get_system_date( ).

        MODIFY zso_inv_db FROM @wa_so .
        COMMIT WORK.
      ENDIF.

    ENDLOOP.
  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
    TRY.
        update_SODB( ).

      CATCH cx_root INTO DATA(lx_error).

    ENDTRY.
  ENDMETHOD.
ENDCLASS.
