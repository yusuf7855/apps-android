# Vakit — varlıklar, kaynaklar ve lisanslar

Uygulamadaki her üçüncü taraf veri/yazı tipi/ses ve nereden geldiği. Uygulama
içinde aynı bilgiler **Ayarlar → Kaynaklar ve lisanslar** ekranında
(`lib/ui/sources_page.dart`) ve Flutter lisans sayfasında (Amiri OFL,
`lib/main.dart` içinde `LicenseRegistry`) görünür. Bir kaynağı değiştirirsen
bu dosyayı, kaynak ekranını ve `store/listing.md` notlarını birlikte güncelle.

| Varlık | Kaynak | Lisans | Üretim |
| --- | --- | --- | --- |
| `assets/data/verses.json` — Arapça metin | [Tanzil](https://tanzil.net) Quran Text, Uthmani | CC BY 3.0 — **olduğu gibi** (harf/hareke değiştirilmez), kaynak gösterilerek | `tool/build_verses.py` |
| `verses.json` — Türkçe meal | Elmalılı Hamdi Yazır (`tr.yazir`) | Yazar 1942'de vefat etti: kamu malı. Not: Tanzil'deki metin sadeleştirilmiş bir baskıya benziyor, aşağıya bak | 〃 |
| `verses.json` — İngilizce meal | M. M. Pickthall, 1930 (`en.pickthall`) | Kamu malı (yazar 1936'da vefat etti) | 〃 |
| `verses.json` — Endonezce meal | Kementerian Agama RI (`id.indonesian`) | Devlet tercümesi, Kemenag tarafından ücretsiz yayımlanıyor; aşağıya bak | 〃 |
| `assets/data/cities.tsv` | [GeoNames](https://www.geonames.org) `cities15000`, `TR` (ilçeler), `admin1CodesASCII`, `alternateNamesV2` | CC BY 4.0 | `tool/build_cities.py` |
| `assets/fonts/AmiriQuran-Regular.ttf` | [Amiri](https://github.com/aliftype/amiri) — The Amiri Project Authors | SIL OFL 1.1 (`assets/fonts/OFL.txt`, uygulamada lisans sayfasında) | değiştirilmedi |
| `assets/sounds/chime.caf`, `android/.../res/raw/chime.ogg` | Kendi sentezimiz (ffmpeg ile sinüs tonları) | Bizim | `tool/make_chime.sh` |
| `test/fixtures/adhan/*.json` | [adhan-js](https://github.com/batoulapps/adhan-js) `Shared/Times`, commit 2f526ab5 | MIT (`test/fixtures/adhan/LICENSE`) | yalnızca test, uygulamaya girmez |
| `test/fixtures/diyanet_2026.json` | Diyanet İşleri Başkanlığı, [namazvakitleri.diyanet.gov.tr](https://namazvakitleri.diyanet.gov.tr) yıllık cetvelleri (25 şehir) | Vakitler olgudur; yalnızca test, uygulamaya girmez | `tool/diyanet_fixture.py` |
| İftar duası (`kIftarDuaArabic`, `lib/ui/ramadan_cards.dart`) | Geleneksel dua; özü ("Allâhümme leke sumtü … ve alâ rızkıke eftartü") Ebû Dâvûd, Savm 22 (#2358), "ve bike âmentü ve aleyke tevekkeltü" yaygın ekleme | Kamu malı; okunuş ve anlamlar bizim (ARB) | elle |

Kur'an metni ve mealler [api.alquran.cloud](https://alquran.cloud) üzerinden
indirildi (`quran-uthmani`, `tr.yazir`, `en.pickthall`, `id.indonesian`
sürümleri; bunlar Tanzil'in dağıttığı metinlerdir). `tool/build_verses.py`
seçili ayet listesini (125 günlük + 30 Ramazan, temalarıyla) script içinde
tutar; aynı komut aynı `verses.json`'ı üretir. Arapça metin hiçbir şekilde
düzenlenmez; ayet sonu işaretlerini (۝ + Arapça rakam) uygulama çizerken ekler.

## Bilerek gönderilmeyenler

- **Ezan kaydı:** Wikimedia Commons ve benzeri kaynaklardaki kayıtlar
  incelendi; lisansı (ve okuyanın izni) net, ayrıca bildirim sesi olarak
  kısaltılabilecek kalitede bir kayıt bulunamadı. Bu yüzden ses seçenekleri:
  telefonun varsayılan sesi, yumuşak çan (kendi sentezimiz) ve sessiz.
  Kaynağı ve lisansı net bir kayıt bulunursa: Android'de `res/raw/<ad>.ogg`
  (≤ 30 sn), iOS'ta `assets/sounds/<ad>.caf` (≤ 30 sn), `factory.json`
  `notificationSounds` listesine ad, `PrayerSound`'a bir değer ve bu tabloya
  bir satır.
- **Telif hakkı süren mealler** (Diyanet meali, Muhammed Esed, Sahih
  International, Mustafa Khattab vb.) kullanılmadı.

## Doğrulanması gerekenler

- `tr.yazir`: Tanzil/alquran.cloud'daki metin 1935 orijinalinin dilinden çok
  daha sade; günümüz Türkçesine uyarlanmış bir baskıdan geliyor olabilir.
  Yayına çıkmadan önce kaynağı (ve uyarlamanın hak sahibini) doğrula; gerekirse
  orijinal metinden kendi sadeleştirmemizle değiştir.
- Tanzil çeviri sayfası mealler için "ticari olmayan kullanım" notu düşüyor;
  Pickthall ve Yazır kamu malı olsa da Kemenag tercümesi için Kemenag'ın
  izin/kullanım koşulları kontrol edilmeli.
