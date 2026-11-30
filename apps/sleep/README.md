# Uyku / Drift — Manuel uyku takibi

app_core üzerine kurulu portföy uygulaması. Genel bilgi için kök [README](../../README.md).

```bash
flutter run                                      # normal
flutter run --dart-define=DEMO_DATA=true         # örnek verilerle (ekran görüntüsü / demo)
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080   # yerel arka uç (Android emülatör)
flutter test
TZ=Europe/Berlin flutter test test/models_test.dart     # yaz saati (DST) testleri gerçek sayılarla
TZ=America/New_York flutter test test/models_test.dart
```

- Uygulamaya özel kod: `lib/` (`config.dart` = mağaza/reklam/satın alma ayarları)
- Yerel ayarlar: `factory.json` → `dart run tools/configure_app.dart apps/sleep` (kökten)
- İkon/splash: `python3 ../../tools/generate_icons.py .` → `dart run flutter_launcher_icons` → `dart run flutter_native_splash:create`
- Mağaza metinleri: `store/listing.md`
- Bir gece, uyanılan güne aittir (gece yarısını geçse de); süre gerçek geçen zamandır (saat ileri/geri alındığında 7 / 9 saat).
- Uzak ayarlar: `sleep.freeHistoryDays` (ücretsiz analiz aralığı, gün; 7 = yalnızca hafta), `sleep.freeImpacts` ("uykunu ne etkiliyor" ücretsiz mi)
- Bildirimler: hedef yatış saatinden N dk önce yatma hatırlatıcısı (o gece "Yatıyorum"a basıldıysa atlanır) ve hedef kalkıştan 30 dk sonra sabah hatırlatması (dün gece kaydedildiyse atlanır); 7 gün ileriye tek seferlik bildirimler.
- Gizlilik: uyku günlüğü (saatler, kalite, etiketler, notlar) cihazda ve kullanıcının şifreli yedeğinde kalır; analitik olaylar yalnızca `has_note` / `tag_count` gibi içeriksiz alanlar taşır. Tıbbi bir cihaz değildir.
- Demo verisi `lib/demo.dart` içinde saf bir fonksiyondur; tohum (`kDemoSeed`) `test/demo_test.dart` ile seçildi: geç kafein / yatakta ekran / gürültü daha kötü, egzersiz daha iyi geceler, haftanın her gününde. Yeni tohum: `DEMO_SEED_SEARCH=1 flutter test test/demo_test.dart`.
