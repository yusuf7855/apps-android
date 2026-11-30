# Odak / Tempo — Odak zamanlayıcı (Pomodoro)

app_core üzerine kurulu portföy uygulaması. Genel bilgi için kök [README](../../README.md).

```bash
flutter run                                      # normal
flutter run --dart-define=DEMO_DATA=true         # örnek verilerle (ekran görüntüsü / demo)
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080   # yerel arka uç (Android emülatör)
flutter test
TZ=Europe/Berlin flutter test test/timer_test.dart test/models_test.dart test/alerts_test.dart    # yaz saati (DST) testleri gerçek sayılarla
TZ=America/New_York flutter test test/timer_test.dart test/models_test.dart test/alerts_test.dart
```

- Uygulamaya özel kod: `lib/` (`config.dart` = mağaza/reklam/satın alma ayarları)
- Yerel ayarlar: `factory.json` → `dart run tools/configure_app.dart apps/focus` (kökten)
- İkon/splash: `python3 ../../tools/generate_icons.py .` → `dart run flutter_launcher_icons` → `dart run flutter_native_splash:create`
- Mağaza metinleri: `store/listing.md`
- Sayaç motoru (`lib/data/timer.dart`) saf fonksiyonlardır ve yalnızca mutlak zamanları saklar: başlangıç anı, planlanan süre, duraklatma anı ve önceki duraklatmaların toplamı (`bitiş = başlangıç + duraklatmalar + süre`). Saniye saymaz; uygulama arka planda kalsa, kapatılsa ya da telefon yeniden başlasa da kalan süre doğrudur. Sayaç durumu cihazda (KvStore) durur, yedeğe girmez.
- Uygulama kapalıyken biten aşamalar açılışta planlanan bitiş anında tamamlanır ve "Sen yokken" kartında gösterilir. Mola kendiliğinden başlar (ayar), yeni bir odak oturumu ise yalnızca uygulama açıkken kendiliğinden başlar: kimse yokken odak süresi birikmez.
- Ritim: 25 dk odak, 5 dk kısa mola, her 4 tamamlanan oturumdan sonra 15 dk uzun mola; yeni gün yeni set. "Atla" ve "Bitir" bir dakikayı geçen oturumu "erken bitti" olarak saklar (dakikalar sayılır, günlük hedefe ve sete sayılmaz).
- Bir oturum başladığı güne yazılır (gece yarısını geçse de); süreler gerçek geçen zamandır (yaz saati gecesi de 25 dk). "En verimli saatler" odak süresini saat dilimlerine böler.
- Bildirimler: çalışan odak oturumu için "oturum tamam" ve (mola kendiliğinden başlıyorsa) "mola bitti"; duraklat/atla/bitir hepsini iptal eder ya da yeniden planlar. Çekirdek `NotificationService` kullanılır; Android'de tam zamanlı alarm izni istenmediği için bildirim birkaç dakika gecikebilir, uygulama açıksa geçiş anında olur.
- Uzak ayarlar: `focus.freeCustomLabels` (ücretsiz özel etiket sayısı, 2), `focus.freeHistoryDays` (ücretsiz istatistik aralığı, gün; 7 = yalnızca hafta), `focus.freeBestHours` ("en verimli saatler" ücretsiz mi). Özel süreler (odak 5–90, mola 1–30 dk) premium; 25/5/15 ücretsiz.
- Reklam: banner çekirdekten; geçiş reklamı yalnızca `ads.onAction` ile, tam bir odak oturumundan sonra mola başlarken (`break_start`) ve istatistik açılırken (`stats_open`, odak oturumu sürüyorsa hiç). Premium'da hiçbiri yok.
- Gizlilik: oturumlar, etiketler ve ayarlar cihazda ve kullanıcının şifreli yedeğinde kalır; analitik yalnızca `focus_started {minutes}`, `focus_completed {minutes, has_label}`, `stats_open` gibi içeriksiz alanlar taşır (etiket adı asla).
- Demo verisi `lib/demo.dart` içinde saf bir fonksiyondur: 8 haftalık oturum (hafta içi sabah ve öğleden sonra blokları, daha hafif hafta sonları), cihaz dilinde iki özel etiket, bugün iki oturum ve şu an çalışan bir oturum (ekran görüntüsünde 14:32). Tohum (`kDemoSeed`) `test/demo_test.dart` ile seçildi: hedef çoğu gün tutuyor, açık ara en çok "Kod", en verimli saatler sabah, haftanın her gününde. Yeni tohum: `DEMO_SEED_SEARCH=1 flutter test test/demo_test.dart`.
