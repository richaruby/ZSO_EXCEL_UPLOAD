CLASS zso_cl_bp_xl_user DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF zi_so_exluser.
  PUBLIC SECTION.
    TYPES: BEGIN OF gty_so_xl1,

             so_type       TYPE string,
             vkorg         TYPE string,
             vtweg         TYPE string,
             spart         TYPE string,
             kunnr         TYPE string,
             bstkd         TYPE string,
             bstdk         TYPE string,
             currency      TYPE string,
             req_delvdt    TYPE string,

             exch_rt       TYPE string,

             posnr         TYPE string,
             matnr         TYPE string,

             qty           TYPE string,
             unit          TYPE string,

             base_price    TYPE string,

             plant         TYPE string,
             sloc          TYPE string,

             delv_priority TYPE string,
             inco1         TYPE string,
             inco_tr_loc   TYPE string,
             inco_loc1     TYPE string,
             pymt_trm      TYPE string,
             ship_point    TYPE string,
             batch         TYPE string,

           END OF gty_so_xl1.


ENDCLASS.



CLASS ZSO_CL_BP_XL_USER IMPLEMENTATION.
ENDCLASS.
