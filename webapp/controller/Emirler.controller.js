sap.ui.define([
  "sap/ui/core/mvc/Controller",
  "sap/ui/model/json/JSONModel",
  "sap/ui/model/Filter",
  "sap/m/MessageBox",
  "sap/m/MessageToast"
], function (Controller, JSONModel, Filter, MessageBox, MessageToast) {
  "use strict";

  const DURUM = {
    Y: { yazi: "Yeni", renk: "None" },
    B: { yazi: "Başladı", renk: "Information" },
    T: { yazi: "Tamamlandı", renk: "Success" }
  };

  const SEKME = {
    acik: [new Filter("durum", "NE", "T")],
    geciken: [new Filter("gecikti", "EQ", true)],
    biten: [new Filter("durum", "EQ", "T")]
  };

  return Controller.extend("buse.uretim.controller.Emirler", {
    onInit: function () {
      this.getView().setModel(new JSONModel({ emirler: [], sayi: {}, yeni: {}, uretimAdet: "" }));
      this._sekmeUygula("acik");
      this._istek("emirler");
    },

    // --- Görünüm ---
    durumYaz: (d) => DURUM[d]?.yazi ?? "",
    durumRengi: (d) => DURUM[d]?.renk ?? "None",
    tarihYaz: (t) => t ? `${t.slice(6)}.${t.slice(4, 6)}.${t.slice(0, 4)}` : "",

    onSekme: function (olay) {
      this._sekmeUygula(olay.getParameter("key"));
    },

    _sekmeUygula: function (ad) {
      this.byId("tablo").getBinding("items").filter(SEKME[ad]);
    },

    // --- Yeni emir ---
    onYeniAc: function () {
      this._model().setProperty("/yeni", { emirNo: "", model: "", hedef: "100", termin: "" });
      this.byId("yeniPencere").open();
    },

    onYeniKaydet: async function () {
      const yeni = this._model().getProperty("/yeni");
      if (await this._istek("ac", yeni, `${yeni.emirNo} açıldı`)) {
        this.byId("yeniPencere").close();
      }
    },

    // --- Emir işlemleri ---
    onBasla: function (olay) {
      const emirNo = this._emir(olay).emirNo;
      this._istek("basla", { emirNo }, `${emirNo} başladı`);
    },

    onTamamla: function (olay) {
      const emirNo = this._emir(olay).emirNo;
      this._istek("tamamla", { emirNo }, `${emirNo} tamamlandı`);
    },

    onUretimAc: function (olay) {
      this._model().setProperty("/uretimAdet", "");
      this._pencereAc("uretimPencere", olay);
    },

    onUretimKaydet: async function () {
      const pencere = this.byId("uretimPencere");
      const emirNo = pencere.getBindingContext().getProperty("emirNo");
      const adet = this._model().getProperty("/uretimAdet");
      if (await this._istek("uretim", { emirNo, adet }, `${adet} adet eklendi`)) {
        pencere.close();
      }
    },

    onKayitlarAc: function (olay) {
      this._pencereAc("kayitPencere", olay);
    },

    onKapat: function (olay) {
      olay.getSource().getParent().close();
    },

    // --- Yardımcılar ---
    _model: function () {
      return this.getView().getModel();
    },

    _emir: function (olay) {
      return olay.getSource().getBindingContext().getObject();
    },

    _pencereAc: function (id, olay) {
      const pencere = this.byId(id);
      pencere.setBindingContext(olay.getSource().getBindingContext());
      pencere.open();
    },

    // Sunucuya sorar, sunucu da ABAP class'larını çağırır
    _istek: async function (islem, veri, basari) {
      try {
        const cevap = await fetch(`/api/${islem}`, veri && {
          method: "POST",
          body: JSON.stringify(veri)
        });
        const sonuc = await cevap.json();
        if (!cevap.ok) {
          MessageBox.error(sonuc.mesaj);
          return false;
        }
        this._model().setProperty("/emirler", sonuc);
        this._model().setProperty("/sayi", {
          acik: sonuc.filter((e) => e.durum !== "T").length,
          geciken: sonuc.filter((e) => e.gecikti).length,
          biten: sonuc.filter((e) => e.durum === "T").length
        });
        if (basari) MessageToast.show(basari);
        return true;
      } catch (hata) {
        MessageBox.error("Sunucuya ulaşılamadı. Terminalde npm run ekran çalışıyor mu?");
        return false;
      }
    }
  });
});
