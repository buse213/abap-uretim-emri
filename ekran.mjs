// ABAP class'larini tarayicidan kullanmak icin kucuk bir sunucu
import http from "node:http";
import { existsSync } from "node:fs";
import { readFile, writeFile } from "node:fs/promises";
import { initializeABAP } from "./output/init.mjs";

await initializeABAP();

// Veriler bu dosyada kalici olarak durur
const DOSYA = new URL("./veri.db", import.meta.url);
const db = abap.context.databaseConnections["DEFAULT"];
if (existsSync(DOSYA)) await db.connect(await readFile(DOSYA));

const metin = (d) => new abap.types.String().set(String(d ?? ""));
const sayi = (d) => new abap.types.Integer().set(Math.trunc(Number(d)) || 0);
const tarih = (d) => new abap.types.Date().set(String(d ?? "").replaceAll("-", ""));

function bugun() {
  const t = new Date();
  const iki = (n) => String(n).padStart(2, "0");
  return `${t.getFullYear()}${iki(t.getMonth() + 1)}${iki(t.getDate())}`;
}

// ABAP: CREATE OBJECT depo. takip = depo->yukle( ).
const depo = await new abap.Classes["ZCL_URETIM_DEPO"]().constructor_();
const takipRef = await depo.yukle();
const takip = takipRef.get();

async function kaydet() {
  await depo.kaydet({ io_takip: takipRef });
  await writeFile(DOSYA, db.export());
}

const emirAc = (v) => takip.emir_ac({
  iv_emir_no: metin(v.emirNo),
  iv_model: metin(v.model),
  iv_hedef_adet: sayi(v.hedef),
  iv_termin: tarih(v.termin),
});
const emirBul = async (no) => (await takip.emir_bul({ iv_emir_no: metin(no) })).get();

const islemler = {
  ac: emirAc,
  basla: async (v) => (await emirBul(v.emirNo)).basla(),
  uretim: async (v) => (await emirBul(v.emirNo)).uretim_ekle({
    iv_adet: sayi(v.adet),
    iv_tarih: tarih(bugun()),
  }),
  tamamla: async (v) => (await emirBul(v.emirNo)).tamamla(),
};

async function liste() {
  const sonuc = [];
  for (const satir of (await takip.tum_emirler()).array()) {
    const s = satir.get();
    const emir = s.emir.get();
    const kayitlar = (await emir.kayitlar()).array().map((k) => ({
      tarih: k.get().tarih.get(),
      adet: k.get().adet.get(),
    }));
    const durum = (await emir.durum()).get();
    const kalan = (await emir.kalan_adet()).get();
    const uretilen = kayitlar.reduce((toplam, k) => toplam + k.adet, 0);
    const hedef = kalan + uretilen;
    sonuc.push({
      emirNo: s.emir_no.get(),
      model: s.model.get(),
      termin: s.termin.get(),
      durum,
      hedef,
      uretilen,
      kalan,
      yuzde: Math.round((uretilen / hedef) * 100),
      gecikti: durum !== "T" && s.termin.get() < bugun(),
      kayitlar,
    });
  }
  return sonuc;
}

// Veritabani bossa ornek emirleri ekle
if ((await takip.tum_emirler()).array().length === 0) {
  await emirAc({ emirNo: "UE-0001", model: "Slim Fit Ceket", hedef: 200, termin: "2026-12-20" });
  await emirAc({ emirNo: "UE-0002", model: "Pamuk Gomlek", hedef: 500, termin: "2027-01-20" });
  await kaydet();
}

// Fiori ekraninin dosyalari
const WEBAPP = new URL("./webapp/", import.meta.url);
const TUR = {
  ".html": "text/html; charset=utf-8",
  ".js": "text/javascript; charset=utf-8",
  ".json": "application/json; charset=utf-8",
  ".xml": "application/xml; charset=utf-8",
};

const json = (res, kod, veri) => {
  res.writeHead(kod, { "Content-Type": "application/json; charset=utf-8" });
  res.end(JSON.stringify(veri));
};

http.createServer(async (req, res) => {
  try {
    const { pathname } = new URL(req.url, "http://localhost");
    if (req.method === "GET" && pathname === "/api/emirler") {
      return json(res, 200, await liste());
    }
    const ad = pathname.replace("/api/", "");
    if (req.method === "POST" && Object.hasOwn(islemler, ad)) {
      let govde = "";
      for await (const parca of req) govde += parca;
      await islemler[ad](JSON.parse(govde));
      await kaydet();
      return json(res, 200, await liste());
    }
    const dosya = new URL("." + (pathname === "/" ? "/index.html" : pathname), WEBAPP);
    const tur = TUR[dosya.pathname.slice(dosya.pathname.lastIndexOf("."))];
    if (req.method === "GET" && tur && dosya.href.startsWith(WEBAPP.href) && existsSync(dosya)) {
      res.writeHead(200, { "Content-Type": tur });
      return res.end(await readFile(dosya));
    }
    json(res, 404, { mesaj: "Bulunamadi" });
  } catch (hata) {
    // ABAP'ta firlattigimiz zcx_uretim_hata buraya duser
    json(res, 400, { mesaj: hata.mv_mesaj?.get() ?? String(hata.message ?? hata) });
  }
}).listen(3000, "127.0.0.1", () => {
  console.log("\nEkran hazir: http://localhost:3000\nKapatmak icin: Ctrl+C\n");
});
