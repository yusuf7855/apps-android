# Vakit / Salah — Namaz vakitleri, vakit bildirimi, günün ayeti, Ramazan

app_core üzerine kurulu portföy uygulaması. Genel bilgi için kök [README](../../README.md).
Mağaza adları: tr Vakit · en Salah · id Sholat · de Gebetszeit · fr Prière · es Oración · pt Oração.

```bash
flutter run                                      # normal
flutter run --dart-define=DEMO_DATA=true         # örnek verilerle (dile göre şehir, favoriler, kartlar kapalı)
flutter run --dart-define=DEMO_DATA=true --dart-define=DEMO_NOW=2027-02-20T16:40   # Ramazan günü, iftara 1 saat (şehrin yerel saati)
flutter run --dart-define=DEMO_DATA=true --dart-define=DEMO_PREMIUM=true
flutter build web --no-web-resources-cdn --dart-define=DEMO_DATA=true
flutter test
node ../../tools/store_shots/shoot.cjs prayer --locales tr,en,id   # kökten de çalışır
```

- Uygulamaya özel kod: `lib/` (`config.dart` = mağaza/reklam/satın alma ayarları)
- Yerel ayarlar: `factory.json` → `dart run tools/configure_app.dart apps/prayer` (kökten).
  `exactAlarms: true` → Android `SCHEDULE_EXACT_ALARM` (asla `USE_EXACT_ALARM`), `location` → konum izinleri ve iOS kullanım metni,
  `notificationSounds: ["chime"]` → `res/raw/chime` kaynak küçültmede korunur.
- İkon (`mosque` glifi)/splash: `python3 ../../tools/generate_icons.py .` → `dart run flutter_launcher_icons` → `dart run flutter_native_splash:create`
- Mağaza metinleri: `store/listing.md` · Kaynaklar ve lisanslar: [`ASSETS.md`](ASSETS.md)

## Hesaplama (`lib/data/calc/`)

- **Diyanet** yöntemi kendi motorumuz (`diyanet.dart`): günde bir kez 0h UT'de güneş sapması ve zaman denklemi, temkinler
  (imsak 0, güneş −7, öğle +5, ikindi +4, akşam +7, yatsı 0 dk), imsak 18°, yatsı 17° (Avrupa gibi ±45°'nin ötesinde
  karası olan ülkelerde 16°), en yakın dakikaya yuvarlama. `test/fixtures/diyanet_2026.json` (25 şehir × 365 gün,
  namazvakitleri.diyanet.gov.tr) ile karşılaştırıldı: Türkiye'de ve 45°'nin altındaki her şehirde tüm vakitler **±1 dk**.
  45°'nin üstünde, gecenin tam kararmadığı yaz günlerinde imsak/yatsı Diyanet'in tablosuna yakın bir kuralla **tahmin**
  edilir (Berlin ±4, Londra ±4, Paris ±9, Oslo ±10, Zürih ±12 dk'ya kadar) ve uygulama bunu "tahmini" diye işaretler.
  Ölçülen sapmalar `diyanet.dart` başındaki yorumda.
- Diğer 20 yöntem [adhan_dart](https://pub.dev/packages/adhan_dart) 2.0.1 ile (sürüm sabit); ikindi adhan-js'teki gibi
  öğle sapmasıyla ve düzeltilmiş saat açısıyla hesaplanır, böylece adhan-js'in kendi test tabloları
  (`test/fixtures/adhan/`, MIT) birebir geçer. Kutup gün/gecesinde vakitler sırasını kaybederse en yakın geçerli günün
  vakitleri kullanılır.
- Varsayılan yöntem ilk şehir seçilince dile göre: tr/de → Diyanet, id → Kemenag, fr → UOIF, diğerleri → MWL. Kullanıcı
  yöntemi, ikindi mezhebini (Hanefî/standart), yüksek enlem kuralını ve her vakti ±10 dk değiştirebilir.
- Vakitler şehrin saat diliminde gösterilir (`timezone`, IANA), telefonun saat diliminden bağımsız: yurt dışındayken bile
  seçili şehrin saati. Günler `Dates` yardımcılarıyla ilerler.
- Hicri tarih `hijri` 3.0.1 (Ümmü'l-Kurâ) + kullanıcı ayarı −2…+2. Ramazan başlangıçları açık bir tabloda
  (`lib/data/hijri.dart`, `kRamadans`): 1448 (8 Şubat – 8 Mart 2027, bayram 9 Mart Salı, Kadir Gecesi 5 Mart akşamı)
  Diyanet takvimiyle doğrulandı; 1449/1450 Ümmü'l-Kurâ'dan, "yaklaşık" işaretli — ilan edilince güncelle.
- Kıble: büyük daire açısı ve Kâbe'ye mesafe; canlı pusula yok (statik pusula çizimi, kuzeye göre açı).

## Veri

- Şehirler: `assets/data/cities.tsv` (GeoNames `cities15000` + Türkiye ilçeleri, ~34 800 yer, 7 dilde adlar), çevrimdışı,
  aksan/büyük-küçük harf duyarsız arama (`fold.dart`: "kadikoy" → Kadıköy, "munchen" → München). Yeniden üretmek:
  `python3 -I tool/build_cities.py <indirme klasörü>`.
- "Konumumu kullan" `geolocator` ile bir kez, yaklaşık (coarse) konum alır, 0,01°'ye yuvarlar ve en yakın büyük şehri
  seçer; konum saklanmaz. Web'de ve testlerde `LocationService` Noop/Fake (koşullu import).
- Ayetler: `assets/data/verses.json` — 125 günlük + 30 Ramazan ayeti (her güne bir), temalarıyla; Arapça Tanzil (Osmanî,
  olduğu gibi), mealler Elmalılı (tr), Pickthall (en), Kemenag (id). Meal dili ayarlardan seçilir (varsayılan: uygulama
  dili, yoksa İngilizce). Yeniden üretmek: `python3 -I tool/build_verses.py`. Yazı tipi Amiri Quran (OFL).
- Günün ayeti herkes için aynı (`VerseBook.forDay`, 2026-01-01'den gün sayısı); premium günde 3 ayet görür.
- Saklananlar (sembast, yedeğe girer): `prayer_profile` (şehir, hesaplama, bildirim tercihleri, meal dili),
  `favorites`, `recent_places`. Bildirim planının parmak izi ve kartların kapatılması KvStore'da (yedeğe girmez).

## Bildirimler (`lib/data/scheduler.dart`, `lib/services/notification_sync.dart`)

- Planlayıcı saf bir fonksiyon (saat, profil, premium, metinler → bildirim listesi) ve ayrıntılı test edildi. Kimlikler
  `7000000 + gün×100 + yuva` (gün: 2026-01-01'den); yuvalar vakit 0–5, ön hatırlatma 10–15, sahur 20, iftar 21, ayet
  30–32, bayram 40, "uygulamayı aç" 90.
- Ufuk 14 gün. iOS en fazla 64 bekleyen bildirim tutar: bütçe 59 + yenileme hatırlatması (son bildirimden 20 saat önce
  "bildirimlerin devam etmesi için uygulamayı açın"). Önce vakitler (Ramazan'da sahur/iftar) gün gün dolar; ön
  hatırlatmalar ve günün ayeti yalnızca ilk 3 günde (Android'de 7). Android bütçesi 200.
- Ramazan'da akşam bildirimi iftar bildirimi olur; sahur alarmı imsaktan 15–90 dk önce. Bayram sabahı tebrik.
- Eşitleme profil/premium/dil/yedekten dönüş/gün değişimi/uygulamaya dönüşte çalışır ve yalnızca değişen bildirimleri
  iptal eder/planlar (parmak izi farkı).
- Çekirdekteki `NotificationService` genişletildi: kanal (ses, sessiz), büyük metin, alt başlık, payload, dokunma akışı,
  tam zamanlı alarm durumu/isteği. Android'de izin yoksa bildirimler yine planlanır (birkaç dakika gecikebilir) ve ana
  ekranda bir kez izin kartı çıkar. Kanallar: `prayer_time` (telefon sesi), `prayer_time_chime`, `prayer_time_silent`,
  `prayer_reminder`, `ramadan`, `daily_verse`.
- Ezan kaydı yok (bkz. `ASSETS.md`): telefonun sesi, yumuşak çan (`tool/make_chime.sh`, kendi sentezimiz) ya da sessiz.
  iOS'ta çan, açılışta `Library/Sounds`'a kopyalanır.

## Para kazanma

- Namaz vakitleri, bildirimler, imsakiye ve Ramazan özellikleri her zaman ücretsiz.
- Premium: sınırsız favori ayet (ücretsiz `prayer.freeFavorites`, 10 → dolunca `/paywall?source=favorites`), günde 3 ayet,
  reklamsız.
- Reklam: yalnızca ikincil sayfaların altında banner (`verses`, `verse`, `times`/`imsakiye`, `notifications`,
  `adjustments`, `qibla`, `sources`); ana ekranda reklam yok. Geçiş ve açılış reklamı yok (`ads.interstitial: false`,
  `ads.appOpen: false`), açılış paywall'ı yok (`paywall.launchEveryNSessions: 0`, karşılama sonrası paywall kapalı).
- Analitik yalnızca içeriksiz olaylar: `method_changed {method}`, `meal_language {meal}`, `notification_toggled {prayer, on}`,
  `notification_open {kind}`, `verse_copied`, `verse_shared`, `verse_favorited {favorite}`, `favorites_limit`.
  Şehir, koordinat ya da ayet içeriği asla gönderilmez.

## Demo ve ekran görüntüleri

- `lib/demo.dart`: cihaz diline göre şehir (tr İstanbul, en Londra, de Berlin, fr Paris, es Madrid, pt Lizbon, id Cakarta),
  birkaç favori ayet, kartlar kapalı, karşılama geçilmiş. Saat `DEMO_NOW` ile (şehrin yerel saati, ISO) ya da bugünün
  ikindisinden 1:12:30 önce sabitlenir.
- `tools/store_shots/shots.json` → `prayer`: 6 kare (ana ekran, Ramazan'da iftar geri sayımı, imsakiye, ayet, bildirim
  ayarları, kıble). `shoot.cjs` her `defines` grubu için ayrı bir web derlemesi yapar.
