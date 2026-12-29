CLASS zcl_uretim_emri DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS constructor
      IMPORTING iv_hedef_adet TYPE i.
    METHODS uretim_ekle
      IMPORTING iv_adet TYPE i.
    METHODS kalan_adet
      RETURNING VALUE(rv_kalan) TYPE i.
  PRIVATE SECTION.
    DATA mv_hedef    TYPE i.
    DATA mv_uretilen TYPE i.
ENDCLASS.

CLASS zcl_uretim_emri IMPLEMENTATION.
  METHOD constructor.
    mv_hedef = iv_hedef_adet.
  ENDMETHOD.

  METHOD uretim_ekle.
    mv_uretilen = mv_uretilen + iv_adet.
  ENDMETHOD.

  METHOD kalan_adet.
    rv_kalan = mv_hedef - mv_uretilen.
  ENDMETHOD.
ENDCLASS.