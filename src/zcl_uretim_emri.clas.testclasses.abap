CLASS ltcl_test DEFINITION FOR TESTING DURATION SHORT RISK LEVEL HARMLESS FINAL.
  PRIVATE SECTION.
    DATA mo_emir TYPE REF TO zcl_uretim_emri.
    METHODS setup RAISING zcx_uretim_hata.
    METHODS kalan_adet_dogru FOR TESTING RAISING zcx_uretim_hata.
    METHODS emir_tamamlanir FOR TESTING RAISING zcx_uretim_hata.
    METHODS baslamadan_uretilmez FOR TESTING.
    METHODS erken_tamamlanmaz FOR TESTING RAISING zcx_uretim_hata.
    METHODS gecersiz_adet FOR TESTING RAISING zcx_uretim_hata.
    METHODS hedef_sifir_olamaz FOR TESTING.
    METHODS baslamadan_tamamlanmaz FOR TESTING.
    METHODS kayitlar_tutulur FOR TESTING RAISING zcx_uretim_hata.
ENDCLASS.

CLASS ltcl_test IMPLEMENTATION.
  METHOD setup.
    CREATE OBJECT mo_emir EXPORTING iv_hedef_adet = 200.
  ENDMETHOD.

  METHOD kalan_adet_dogru.
    mo_emir->basla( ).
    mo_emir->uretim_ekle( 50 ).
    cl_abap_unit_assert=>assert_equals(
      act = mo_emir->kalan_adet( )
      exp = 150 ).
  ENDMETHOD.

  METHOD emir_tamamlanir.
    mo_emir->basla( ).
    mo_emir->uretim_ekle( 200 ).
    mo_emir->tamamla( ).
    cl_abap_unit_assert=>assert_equals(
      act = mo_emir->durum( )
      exp = zcl_uretim_emri=>gc_durum-tamamlandi ).
  ENDMETHOD.

  METHOD baslamadan_uretilmez.
    DATA lx_hata TYPE REF TO zcx_uretim_hata.
    TRY.
        mo_emir->uretim_ekle( 10 ).
        cl_abap_unit_assert=>fail( ).
      CATCH zcx_uretim_hata INTO lx_hata.
        cl_abap_unit_assert=>assert_equals(
          act = lx_hata->mv_mesaj
          exp = `Once emri baslatin` ).
    ENDTRY.
  ENDMETHOD.

  METHOD erken_tamamlanmaz.
    DATA lx_hata TYPE REF TO zcx_uretim_hata.
    mo_emir->basla( ).
    TRY.
        mo_emir->tamamla( ).
        cl_abap_unit_assert=>fail( ).
      CATCH zcx_uretim_hata INTO lx_hata.
        cl_abap_unit_assert=>assert_equals(
          act = lx_hata->mv_mesaj
          exp = `Uretim henuz bitmedi` ).
    ENDTRY.
  ENDMETHOD.

  METHOD gecersiz_adet.
    DATA lx_hata TYPE REF TO zcx_uretim_hata.
    mo_emir->basla( ).
    TRY.
        mo_emir->uretim_ekle( 400 ).
        cl_abap_unit_assert=>fail( ).
      CATCH zcx_uretim_hata INTO lx_hata.
        cl_abap_unit_assert=>assert_equals(
          act = lx_hata->mv_mesaj
          exp = `Gecersiz adet` ).
    ENDTRY.
  ENDMETHOD.

  METHOD hedef_sifir_olamaz.
    DATA lx_hata TYPE REF TO zcx_uretim_hata.
    TRY.
        CREATE OBJECT mo_emir EXPORTING iv_hedef_adet = 0.
        cl_abap_unit_assert=>fail( ).
      CATCH zcx_uretim_hata INTO lx_hata.
        cl_abap_unit_assert=>assert_equals(
          act = lx_hata->mv_mesaj
          exp = `Hedef adet sifirdan buyuk olmali` ).
    ENDTRY.
  ENDMETHOD.

  METHOD baslamadan_tamamlanmaz.
    DATA lx_hata TYPE REF TO zcx_uretim_hata.
    TRY.
        mo_emir->tamamla( ).
        cl_abap_unit_assert=>fail( ).
      CATCH zcx_uretim_hata INTO lx_hata.
        cl_abap_unit_assert=>assert_equals(
          act = lx_hata->mv_mesaj
          exp = `Once emri baslatin` ).
    ENDTRY.
  ENDMETHOD.

  METHOD kayitlar_tutulur.
    DATA lt_kayit TYPE zcl_uretim_emri=>tt_kayit.
    DATA ls_kayit TYPE zcl_uretim_emri=>ty_kayit.
    mo_emir->basla( ).
    mo_emir->uretim_ekle( iv_adet = 150 iv_tarih = '20270108' ).
    mo_emir->uretim_ekle( iv_adet = 30  iv_tarih = '20270109' ).

    lt_kayit = mo_emir->kayitlar( ).
    cl_abap_unit_assert=>assert_equals(
      act = lines( lt_kayit )
      exp = 2 ).
    READ TABLE lt_kayit INTO ls_kayit INDEX 2.
    cl_abap_unit_assert=>assert_equals(
      act = ls_kayit-tarih
      exp = '20270109' ).
    cl_abap_unit_assert=>assert_equals(
      act = mo_emir->kalan_adet( )
      exp = 20 ).
  ENDMETHOD.
ENDCLASS.