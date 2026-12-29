# Tekstil Üretim Emri Takibi (ABAP + UI5)

Tekstil fabrikası için küçük bir üretim emri takip uygulaması. SAP'deki üretim emri (PP) mantığının sadeleştirilmiş bir örneği. İş kuralları ABAP class'larında, ekran OpenUI5 ile Fiori görünümünde.

*A small production order tracker for a garment factory. Business rules are written in ABAP, the UI is built with OpenUI5.*

![Üretim emirleri ekranı](docs/ekran.png)

## Neler yapıyor?

- Üretim emri açar: emir no, model, hedef adet, termin
- Emri Yeni → Başladı → Tamamlandı akışında ilerletir
- Günlük üretimi tarih ve adetle kaydeder, kalan adedi hesaplar
- Termini geçmiş, bitmemiş emirleri ayrı sekmede gösterir
- Verileri veritabanı tablolarında saklar

## İş kuralları

- Hedef adet sıfırdan büyük olmalı
- Aynı numarayla ikinci emir açılamaz
- Başlamamış emre üretim girilemez
- Girilen adet, kalan adedi aşamaz
- Hedefe ulaşmayan emir tamamlanamaz

Kurallar ABAP Unit testleriyle kontrol ediliyor.

## Yapı

| Dosya | Görevi |
|---|---|
| `zcl_uretim_emri` | Tek bir emir ve kuralları |
| `zcl_uretim_takip` | Emir listesi, açık ve geciken emirler |
| `zcl_uretim_depo` | Veritabanına kaydetme ve okuma |
| `zcx_uretim_hata` | Hata sınıfı |
| `zuretim_emri`, `zuretim_kayit` | Veritabanı tabloları |
| `zuretim_demo` | Klasik ABAP raporu |
| `webapp/` | OpenUI5 ekranı |

```
UI5 ekranı  →  ekran.mjs (Node.js)  →  ABAP class'ları  →  SQLite
```

## Çalıştırma

Node.js ve Git gerekir.

```
npm install
npm test         # ABAP Unit testleri
npm run ekran    # http://localhost:3000
npm run demo     # terminalde rapor
```

## SAP sistemi olmadan nasıl çalışıyor?

ABAP kodu, açık kaynaklı [abaplint transpiler](https://github.com/abaplint/transpiler) ile JavaScript'e çevrilip Node.js üzerinde çalışıyor. Dosyalar abapGit formatında. Proje henüz gerçek bir SAP sisteminde denenmedi.

## Sıradaki adımlar

- [ ] SAP BTP ABAP Environment'a taşımak
- [ ] CDS view'lar ve RAP ile servis
- [ ] Fiori elements ekranı
