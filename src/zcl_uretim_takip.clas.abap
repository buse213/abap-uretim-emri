CLASS zcl_uretim_takip DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES:
      BEGIN OF ty_emir,
        emir_no TYPE string,
        model   TYPE string,
        termin  TYPE d,
        emir    TYPE REF TO zcl_uretim_emri,
      END OF ty_emir.
    TYPES tt_emir TYPE STANDARD TABLE OF ty_emir WITH DEFAULT KEY.

    METHODS emir_ac
      IMPORTING iv_emir_no    TYPE string
                iv_model      TYPE string
                iv_hedef_adet TYPE i
                iv_termin     TYPE d
      RAISING   zcx_uretim_hata.
    METHODS emir_bul
      IMPORTING iv_emir_no     TYPE string
      RETURNING VALUE(ro_emir) TYPE REF TO zcl_uretim_emri
      RAISING   zcx_uretim_hata.
    METHODS tum_emirler
      RETURNING VALUE(rt_emir) TYPE tt_emir.
    METHODS acik_emirler
      RETURNING VALUE(rt_emir) TYPE tt_emir.
    METHODS geciken_emirler
      IMPORTING iv_bugun       TYPE d
      RETURNING VALUE(rt_emir) TYPE tt_emir.
  PRIVATE SECTION.
    DATA mt_emir TYPE tt_emir.
ENDCLASS.

CLASS zcl_uretim_takip IMPLEMENTATION.
  METHOD emir_ac.
    DATA ls_emir TYPE ty_emir.

    READ TABLE mt_emir TRANSPORTING NO FIELDS
      WITH KEY emir_no = iv_emir_no.
    IF sy-subrc = 0.
      RAISE EXCEPTION TYPE zcx_uretim_hata
        EXPORTING iv_mesaj = `Bu emir numarasi zaten var`.
    ENDIF.

    ls_emir-emir_no = iv_emir_no.
    ls_emir-model   = iv_model.
    ls_emir-termin  = iv_termin.
    CREATE OBJECT ls_emir-emir EXPORTING iv_hedef_adet = iv_hedef_adet.
    APPEND ls_emir TO mt_emir.
  ENDMETHOD.

  METHOD emir_bul.
    DATA ls_emir TYPE ty_emir.

    READ TABLE mt_emir INTO ls_emir
      WITH KEY emir_no = iv_emir_no.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE zcx_uretim_hata
        EXPORTING iv_mesaj = `Emir bulunamadi`.
    ENDIF.
    ro_emir = ls_emir-emir.
  ENDMETHOD.

  METHOD tum_emirler.
    rt_emir = mt_emir.
  ENDMETHOD.

  METHOD acik_emirler.
    DATA ls_emir TYPE ty_emir.

    LOOP AT mt_emir INTO ls_emir.
      IF ls_emir-emir->durum( ) <> zcl_uretim_emri=>gc_durum-tamamlandi.
        APPEND ls_emir TO rt_emir.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD geciken_emirler.
    DATA lt_acik TYPE tt_emir.
    DATA ls_emir TYPE ty_emir.

    lt_acik = acik_emirler( ).
    LOOP AT lt_acik INTO ls_emir WHERE termin < iv_bugun.
      APPEND ls_emir TO rt_emir.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.