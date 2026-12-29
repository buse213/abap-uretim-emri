CLASS zcl_uretim_emri DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES ty_durum TYPE c LENGTH 1.

    CONSTANTS:
      BEGIN OF gc_durum,
        yeni       TYPE ty_durum VALUE 'Y',
        basladi    TYPE ty_durum VALUE 'B',
        tamamlandi TYPE ty_durum VALUE 'T',
      END OF gc_durum.

    METHODS constructor
      IMPORTING iv_hedef_adet TYPE i
      RAISING   zcx_uretim_hata.
    METHODS basla
      RAISING zcx_uretim_hata.
    METHODS uretim_ekle
      IMPORTING iv_adet TYPE i
      RAISING   zcx_uretim_hata.
    METHODS tamamla
      RAISING zcx_uretim_hata.
    METHODS kalan_adet
      RETURNING VALUE(rv_kalan) TYPE i.
    METHODS durum
      RETURNING VALUE(rv_durum) TYPE ty_durum.
  PRIVATE SECTION.
    DATA mv_hedef    TYPE i.
    DATA mv_uretilen TYPE i.
    DATA mv_durum    TYPE ty_durum.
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
    IF mv_durum <> gc_durum-basladi.
      RAISE EXCEPTION TYPE zcx_uretim_hata
        EXPORTING iv_mesaj = `Once emri baslatin`.
    ENDIF.
    IF iv_adet <= 0 OR iv_adet > kalan_adet( ).
      RAISE EXCEPTION TYPE zcx_uretim_hata
        EXPORTING iv_mesaj = `Gecersiz adet`.
    ENDIF.
    mv_uretilen = mv_uretilen + iv_adet.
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
    rv_kalan = mv_hedef - mv_uretilen.
  ENDMETHOD.

  METHOD durum.
    rv_durum = mv_durum.
  ENDMETHOD.
ENDCLASS.