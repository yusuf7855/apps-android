# Pencere / Window — Aralıklı oruç zamanlayıcı

app_core üzerine kurulu portföy uygulaması. Genel bilgi için kök [README](../../README.md).

```bash
flutter run                                      # normal
flutter run --dart-define=DEMO_DATA=true         # örnek verilerle (ekran görüntüsü / demo)
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080   # yerel arka uç (Android emülatör)
flutter test
```

- Uygulamaya özel kod: `lib/` (`config.dart` = mağaza/reklam/satın alma ayarları)
- Yerel ayarlar: `factory.json` → `dart run tools/configure_app.dart apps/fasting` (kökten)
- İkon/splash: `python3 ../../tools/generate_icons.py .` → `dart run flutter_launcher_icons` → `dart run flutter_native_splash:create`
- Mağaza metinleri: `store/listing.md`
