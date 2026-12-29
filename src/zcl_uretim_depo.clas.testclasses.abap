CLASS ltcl_depo DEFINITION FOR TESTING DURATION SHORT RISK LEVEL DANGEROUS FINAL.
  PRIVATE SECTION.
    METHODS teardown.
    METHODS kaydet_ve_yukle FOR TESTING RAISING zcx_uretim_hata.
ENDCLASS.

CLASS ltcl_depo IMPLEMENTATION.
  METHOD teardown.
    ROLLBACK WORK.
  ENDMETHOD.

  METHOD kaydet_ve_yukle.
    DATA lo_depo TYPE REF TO zcl_uretim_depo.
    DATA lo_takip TYPE REF TO zcl_uretim_takip.
    DATA lo_emir TYPE REF TO zcl_uretim_emri.

    CREATE OBJECT lo_takip.
    lo_takip->emir_ac( iv_emir_no    = `TEST-01`
                       iv_model      = `Slim Fit Ceket`
                       iv_hedef_adet = 200
                       iv_termin     = '20270110' ).
    lo_emir = lo_takip->emir_bul( `TEST-01` ).
    lo_emir->basla( ).
    lo_emir->uretim_ekle( 100 ).
    lo_emir->uretim_ekle( 30 ).

    CREATE OBJECT lo_depo.
    lo_depo->kaydet( lo_takip ).

    CLEAR lo_takip.
    lo_takip = lo_depo->yukle( ).
    lo_emir = lo_takip->emir_bul( `TEST-01` ).

    cl_abap_unit_assert=>assert_equals(
      act = lo_emir->kalan_adet( )
      exp = 70 ).
    cl_abap_unit_assert=>assert_equals(
      act = lines( lo_emir->kayitlar( ) )
      exp = 2 ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_emir->durum( )
      exp = zcl_uretim_emri=>gc_durum-basladi ).
  ENDMETHOD.
ENDCLASS.