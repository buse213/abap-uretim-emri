CLASS zcl_uretim_emri DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES ty_durum TYPE c LENGTH 1.

    CONSTANTS:
      BEGIN OF gc_durum,
        yeni       TYPE ty_durum VALUE 'Y',
        basladi    TYPE ty_durum VALUE 'B',
        tamamlandi TYPE ty_durum VALUE 'T',
      END OF gc_durum.

    TYPES:
      BEGIN OF ty_kayit,
        tarih TYPE d,
        adet  TYPE i,
      END OF ty_kayit.
    TYPES tt_kayit TYPE STANDARD TABLE OF ty_kayit WITH DEFAULT KEY.

    METHODS constructor
      IMPORTING iv_hedef_adet TYPE i
      RAISING   zcx_uretim_hata.
    METHODS basla
      RAISING zcx_uretim_hata.
    METHODS uretim_ekle
      IMPORTING iv_adet  TYPE i
                iv_tarih TYPE d DEFAULT sy-datum
      RAISING   zcx_uretim_hata.
    METHODS tamamla
      RAISING zcx_uretim_hata.
    METHODS kalan_adet
      RETURNING VALUE(rv_kalan) TYPE i.
    METHODS durum
      RETURNING VALUE(rv_durum) TYPE ty_durum.
    METHODS kayitlar
      RETURNING VALUE(rt_kayit) TYPE tt_kayit.
  PRIVATE SECTION.
    DATA mv_hedef TYPE i.
    DATA mv_durum TYPE ty_durum.
    DATA mt_kayit TYPE tt_kayit.
ENDCLASS.

CLASS zcl_uretim_emri IMPLEMENTATION.
  METHOD constructor.
    IF iv_hedef_adet <= 0.
      RAISE EXCEPTION TYPE zcx_uretim_hata
        EXPORTING iv_mesaj = `Hedef adet sifirdan buyuk olmali`.
    ENDIF.
    mv_hedef = iv_hedef_adet.
    mv_durum = gc_durum-yeni.
  ENDMETHOD.

  METHOD basla.
    IF mv_durum <> gc_durum-yeni.
      RAISE EXCEPTION TYPE zcx_uretim_hata
        EXPORTING iv_mesaj = `Sadece yeni emir baslatilabilir`.
    ENDIF.
    mv_durum = gc_durum-basladi.
  ENDMETHOD.

  METHOD uretim_ekle.
    DATA ls_kayit TYPE ty_kayit.

    IF mv_durum <> gc_durum-basladi.
      RAISE EXCEPTION TYPE zcx_uretim_hata
        EXPORTING iv_mesaj = `Once emri baslatin`.
    ENDIF.
    IF iv_adet <= 0 OR iv_adet > kalan_adet( ).
      RAISE EXCEPTION TYPE zcx_uretim_hata
        EXPORTING iv_mesaj = `Gecersiz adet`.
    ENDIF.

    ls_kayit-tarih = iv_tarih.
    ls_kayit-adet  = iv_adet.
    APPEND ls_kayit TO mt_kayit.
  ENDMETHOD.

  METHOD tamamla.
    IF mv_durum <> gc_durum-basladi.
      RAISE EXCEPTION TYPE zcx_uretim_hata
        EXPORTING iv_mesaj = `Once emri baslatin`.
    ENDIF.
    IF kalan_adet( ) > 0.
      RAISE EXCEPTION TYPE zcx_uretim_hata
        EXPORTING iv_mesaj = `Uretim henuz bitmedi`.
    ENDIF.
    mv_durum = gc_durum-tamamlandi.
  ENDMETHOD.

  METHOD kalan_adet.
    DATA ls_kayit TYPE ty_kayit.

    rv_kalan = mv_hedef.
    LOOP AT mt_kayit INTO ls_kayit.
      rv_kalan = rv_kalan - ls_kayit-adet.
    ENDLOOP.
  ENDMETHOD.

  METHOD durum.
    rv_durum = mv_durum.
  ENDMETHOD.

  METHOD kayitlar.
    rt_kayit = mt_kayit.
  ENDMETHOD.
ENDCLASS.