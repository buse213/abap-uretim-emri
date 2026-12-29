CLASS ltcl_test DEFINITION FOR TESTING DURATION SHORT RISK LEVEL HARMLESS FINAL.
  PRIVATE SECTION.
    METHODS kalan_adet_dogru FOR TESTING.
ENDCLASS.

CLASS ltcl_test IMPLEMENTATION.
  METHOD kalan_adet_dogru.
    DATA lo_emir TYPE REF TO zcl_uretim_emri.
    CREATE OBJECT lo_emir EXPORTING iv_hedef_adet = 200.
    lo_emir->uretim_ekle( 50 ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_emir->kalan_adet( )
      exp = 150 ).
  ENDMETHOD.
ENDCLASS.