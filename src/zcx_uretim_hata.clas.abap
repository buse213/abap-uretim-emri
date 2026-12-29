CLASS zcx_uretim_hata DEFINITION PUBLIC
  INHERITING FROM cx_static_check FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    DATA mv_mesaj TYPE string READ-ONLY.
    METHODS constructor
      IMPORTING iv_mesaj TYPE string.
ENDCLASS.

CLASS zcx_uretim_hata IMPLEMENTATION.
  METHOD constructor.
    super->constructor( ).
    mv_mesaj = iv_mesaj.
  ENDMETHOD.
ENDCLASS.