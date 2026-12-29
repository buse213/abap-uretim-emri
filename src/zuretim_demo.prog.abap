REPORT zuretim_demo.

DATA go_takip   TYPE REF TO zcl_uretim_takip.
DATA go_emir    TYPE REF TO zcl_uretim_emri.
DATA gx_hata    TYPE REF TO zcx_uretim_hata.
DATA gt_acik    TYPE zcl_uretim_takip=>tt_emir.
DATA gs_emir    TYPE zcl_uretim_takip=>ty_emir.
DATA gt_kayit   TYPE zcl_uretim_emri=>tt_kayit.
DATA gs_kayit   TYPE zcl_uretim_emri=>ty_kayit.
DATA gv_bugun   TYPE d VALUE '20270115'.
DATA gv_kalan   TYPE i.
DATA gv_not     TYPE string.

START-OF-SELECTION.
  CREATE OBJECT go_takip.

  TRY.
      go_takip->emir_ac( iv_emir_no    = `UE-0001`
                         iv_model      = `Slim Fit Ceket`
                         iv_hedef_adet = 200
                         iv_termin     = '20270110' ).
      go_takip->emir_ac( iv_emir_no    = `UE-0002`
                         iv_model      = `Pamuk Gomlek`
                         iv_hedef_adet = 500
                         iv_termin     = '20270120' ).

      go_emir = go_takip->emir_bul( `UE-0001` ).
      go_emir->basla( ).
      go_emir->uretim_ekle( iv_adet = 150 iv_tarih = '20270108' ).
      go_emir->uretim_ekle( iv_adet = 30  iv_tarih = '20270109' ).
    CATCH zcx_uretim_hata INTO gx_hata.
      WRITE / gx_hata->mv_mesaj.
  ENDTRY.

  WRITE / '=== ACIK EMIRLER ==='.
  gt_acik = go_takip->acik_emirler( ).
  LOOP AT gt_acik INTO gs_emir.
    gv_kalan = gs_emir-emir->kalan_adet( ).
    IF gs_emir-termin < gv_bugun.
      gv_not = `GECIKTI`.
    ELSE.
      gv_not = `zamaninda`.
    ENDIF.
    WRITE / |{ gs_emir-emir_no } { gs_emir-model } kalan: { gv_kalan } { gv_not }|.

    gt_kayit = gs_emir-emir->kayitlar( ).
    LOOP AT gt_kayit INTO gs_kayit.
      WRITE / |  - { gs_kayit-tarih DATE = ISO }: { gs_kayit-adet } adet|.
    ENDLOOP.
  ENDLOOP.

  WRITE / '=== RAPOR SONU ==='.
  WRITE /.