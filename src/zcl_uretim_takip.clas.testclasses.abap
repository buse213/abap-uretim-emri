CLASS ltcl_takip DEFINITION FOR TESTING DURATION SHORT RISK LEVEL HARMLESS FINAL.
  PRIVATE SECTION.
    DATA mo_takip TYPE REF TO zcl_uretim_takip.
    METHODS setup RAISING zcx_uretim_hata.
    METHODS biten_emir_acik_degil FOR TESTING RAISING zcx_uretim_hata.
    METHODS geciken_bulunur FOR TESTING.
    METHODS ayni_numara_olmaz FOR TESTING.
ENDCLASS.

CLASS ltcl_takip IMPLEMENTATION.
  METHOD setup.
    CREATE OBJECT mo_takip.
    mo_takip->emir_ac( iv_emir_no    = `UE-0001`
                       iv_model      = `Slim Fit Ceket`
                       iv_hedef_adet = 200
                       iv_termin     = '20270110' ).
    mo_takip->emir_ac( iv_emir_no    = `UE-0002`
                       iv_model      = `Pamuk Gomlek`
                       iv_hedef_adet = 500
                       iv_termin     = '20270120' ).
  ENDMETHOD.

  METHOD biten_emir_acik_degil.
    DATA lo_emir TYPE REF TO zcl_uretim_emri.
    lo_emir = mo_takip->emir_bul( `UE-0001` ).
    lo_emir->basla( ).
    lo_emir->uretim_ekle( 200 ).
    lo_emir->tamamla( ).
    cl_abap_unit_assert=>assert_equals(
      act = lines( mo_takip->acik_emirler( ) )
      exp = 1 ).
  ENDMETHOD.

  METHOD geciken_bulunur.
    DATA lt_geciken TYPE zcl_uretim_takip=>tt_emir.
    DATA ls_emir TYPE zcl_uretim_takip=>ty_emir.
    lt_geciken = mo_takip->geciken_emirler( '20270115' ).
    cl_abap_unit_assert=>assert_equals(
      act = lines( lt_geciken )
      exp = 1 ).
    READ TABLE lt_geciken INTO ls_emir INDEX 1.
    cl_abap_unit_assert=>assert_equals(
      act = ls_emir-emir_no
      exp = `UE-0001` ).
  ENDMETHOD.

  METHOD ayni_numara_olmaz.
    DATA lx_hata TYPE REF TO zcx_uretim_hata.
    TRY.
        mo_takip->emir_ac( iv_emir_no    = `UE-0001`
                           iv_model      = `Pantolon`
                           iv_hedef_adet = 100
                           iv_termin     = '20270130' ).
        cl_abap_unit_assert=>fail( ).
      CATCH zcx_uretim_hata INTO lx_hata.
        cl_abap_unit_assert=>assert_equals(
          act = lx_hata->mv_mesaj
          exp = `Bu emir numarasi zaten var` ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.