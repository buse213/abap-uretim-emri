CLASS zcl_uretim_depo DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS kaydet
      IMPORTING io_takip TYPE REF TO zcl_uretim_takip.
    METHODS yukle
      RETURNING VALUE(ro_takip) TYPE REF TO zcl_uretim_takip
      RAISING   zcx_uretim_hata.
ENDCLASS.

CLASS zcl_uretim_depo IMPLEMENTATION.
  METHOD kaydet.
    DATA lt_emir TYPE zcl_uretim_takip=>tt_emir.
    DATA ls_emir TYPE zcl_uretim_takip=>ty_emir.
    DATA lt_kayit TYPE zcl_uretim_emri=>tt_kayit.
    DATA ls_kayit TYPE zcl_uretim_emri=>ty_kayit.
    DATA ls_db_emir TYPE zuretim_emri.
    DATA ls_db_kayit TYPE zuretim_kayit.

    lt_emir = io_takip->tum_emirler( ).
    LOOP AT lt_emir INTO ls_emir.
      CLEAR ls_db_emir.
      ls_db_emir-emir_no    = ls_emir-emir_no.
      ls_db_emir-model      = ls_emir-model.
      ls_db_emir-termin     = ls_emir-termin.
      ls_db_emir-durum      = ls_emir-emir->durum( ).
      ls_db_emir-hedef_adet = ls_emir-emir->kalan_adet( ).

      lt_kayit = ls_emir-emir->kayitlar( ).
      LOOP AT lt_kayit INTO ls_kayit.
        CLEAR ls_db_kayit.
        ls_db_kayit-emir_no = ls_emir-emir_no.
        ls_db_kayit-sira    = sy-tabix.
        ls_db_kayit-tarih   = ls_kayit-tarih.
        ls_db_kayit-adet    = ls_kayit-adet.
        MODIFY zuretim_kayit FROM @ls_db_kayit.

        " hedef = kalan + uretilenler
        ls_db_emir-hedef_adet = ls_db_emir-hedef_adet + ls_kayit-adet.
      ENDLOOP.

      MODIFY zuretim_emri FROM @ls_db_emir.
    ENDLOOP.
  ENDMETHOD.

  METHOD yukle.
    DATA lt_db_emir TYPE STANDARD TABLE OF zuretim_emri WITH DEFAULT KEY.
    DATA ls_db_emir TYPE zuretim_emri.
    DATA lt_db_kayit TYPE STANDARD TABLE OF zuretim_kayit WITH DEFAULT KEY.
    DATA ls_db_kayit TYPE zuretim_kayit.
    DATA lo_emir TYPE REF TO zcl_uretim_emri.
    DATA lv_emir_no TYPE string.
    DATA lv_model TYPE string.

    CREATE OBJECT ro_takip.

    SELECT * FROM zuretim_emri
      ORDER BY emir_no
      INTO TABLE @lt_db_emir.

    LOOP AT lt_db_emir INTO ls_db_emir.
      lv_emir_no = ls_db_emir-emir_no.
      lv_model   = ls_db_emir-model.
      ro_takip->emir_ac( iv_emir_no    = lv_emir_no
                         iv_model      = lv_model
                         iv_hedef_adet = ls_db_emir-hedef_adet
                         iv_termin     = ls_db_emir-termin ).

      IF ls_db_emir-durum = zcl_uretim_emri=>gc_durum-yeni.
        CONTINUE.
      ENDIF.

      lo_emir = ro_takip->emir_bul( lv_emir_no ).
      lo_emir->basla( ).

      SELECT * FROM zuretim_kayit
        WHERE emir_no = @ls_db_emir-emir_no
        ORDER BY sira
        INTO TABLE @lt_db_kayit.

      LOOP AT lt_db_kayit INTO ls_db_kayit.
        lo_emir->uretim_ekle( iv_adet  = ls_db_kayit-adet
                              iv_tarih = ls_db_kayit-tarih ).
      ENDLOOP.

      IF ls_db_emir-durum = zcl_uretim_emri=>gc_durum-tamamlandi.
        lo_emir->tamamla( ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.