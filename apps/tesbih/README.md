# Tesbih / Tasbih — Dijital tesbih ve zikirmatik

app_core üzerine kurulu portföy uygulaması. Genel bilgi için kök [README](../../README.md).

```bash
flutter run                                      # normal
flutter run --dart-define=DEMO_DATA=true         # örnek verilerle (ekran görüntüsü / demo)
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080   # yerel arka uç (Android emülatör)
flutter test
flutter build web --no-web-resources-cdn --dart-define=DEMO_DATA=true      # mağaza görselleri için web demosu
```

- Uygulamaya özel kod: `lib/` (`config.dart` = mağaza/reklam/satın alma ayarları)
- Yerel ayarlar: `factory.json` → `dart run tools/configure_app.dart apps/tesbih` (kökten)
- İkon/splash: `python3 ../../tools/generate_icons.py .` → `dart run flutter_launcher_icons` → `dart run flutter_native_splash:create` (glif: `beads`, imameli tesbih)
- Mağaza metinleri: `store/listing.md`
- **Sayaç (kalbi):** alt alanın tamamı tek dokunma hedefi (`CountPad`); sayım parmağın kalkmasını beklemeden **dokunma anında** (`Listener.onPointerDown`, her parmak ayrı) olur, böylece çok hızlı dokunuşta sayım kaçmaz. Her sayımda hafif titreşim, her tur sonunda güçlü, hedefe ulaşınca çift güçlü titreşim (`Haptics`, ayardaki kapatma anahtarına uyar); istenirse eklentisiz yumuşak tık sesi (`SystemSound.click`, Android'de sistemin dokunma sesleri açıksa duyulur). Geri al (−1), onaylı sıfırla, "2. tur", hedef 33/99/100/özel/∞ (∞'da 33'lük turlar). Klavye ya da Bluetooth sayfa çevirici de sayar (boşluk, Enter, ↓, →; geri silme = geri al). Animasyonu azalt ayarına uyar; tablette yatayda yan yana düzen.
- **Kalıcılık:** sayaç durumu KvStore'da (açılışta eşzamanlı okunur), gün toplamları belge deposunda. Dokunuş durumu anında değiştirir; `TallyWriter` yazmaları en geç 250 ms sonra tek seferde, uygulama arka plana geçerken (`inactive/hidden/paused/detached`) hemen yapar, önce sayaç sonra gün toplamları; uygulama arada öldürülse ekrandaki sayı kaybolmaz.
- Her zikir kendi sayısını korur (zikir değiştirince kaldığı yer saklanır). Sıfırlamak istatistiği silmez; geri al bugünden düşer, sıfırın altına inmez. Gece yarısını geçen tur iki güne bölünür.
- **Namaz sonrası tesbihat** (`/tesbihat`): 33 Sübhânallah → 33 Elhamdülillah → 33 Allâhu ekber, kendiliğinden ve yumuşak geçişle ilerler; sonunda yüze tamamlayan tehlil (Arapça + okunuş + anlam) yazı olarak gösterilir, sayılmaz. Geri al adımlar arasında da çalışır.
- **Zikirler:** 12 hazır zikir (`lib/data/dhikr.dart`; Arapça Tanzil "simple" yazımı, harekeli) — okunuş ve anlam her dilde ARB'de (tr "Sübhânallah", id "Subhanallah", en "SubhanAllah"…). Arapça metinler `test/dhikr_test.dart`'ta harf harf ikinci bir kopyayla ve hareke kurallarıyla denetlenir. Kendi zikrin: ad, isteğe bağlı Arapça, hedef; uzak ayar `tesbih.freeCustomDhikr` (3), fazlası → `/paywall?source=custom_dhikr`.
- **İstatistik:** bugün/günlük hedef halkası (varsayılan 100), seri ve en uzun seri (takvim günleriyle, yaz saati güvenli), toplam, 7/30 gün grafiği (hedef çizgili), zikre göre toplamlar, gün gün geçmiş. Ücretsiz son 7 gün (`tesbih.freeHistoryDays`); 30 gün ve eski günler premium.
- **Ramazan:** 1448 Ramazanı (8 Şubat – 8 Mart 2027) tek yerde, testli tabloda (`lib/data/ramadan.dart`); bu günlerde "Ramazan'ın N. günü" çipi ve Kadir Gecesi duası önerisi. 1449'u (≈ 28 Ocak 2028) başlamadan ekle.
- **Temalar:** açık/koyu telefona uyar; gül kurusu ücretsiz, zeytin ağacı, gece, gül ve zümrüt premium (yalnızca renk değişimi, `PaletteTheme` uygulamanın kendi ekranlarına uygular; paywall gibi çekirdek ekranlar marka renginde kalır).
- **Hatırlatıcı:** "Bugünkü zikrin seni bekliyor", varsayılan kapalı; onboarding sonunda bildirim izni verilirse ya da ayarlardan açılır. Çekirdeğin `scheduleDaily` bildirimiyle her gün seçilen saatte.
- **Reklam:** banner yalnızca zikir listesi ve istatistikte; sayaçta ve tesbihatta hiç yok, geçiş/açılış reklamı hiç yok (`ads.onAction` çağrılmaz, uzak ayar varsayılanı `ads.interstitial: false`, `ads.appOpen: false`). Premium'da hiçbiri yok.
- **Gizlilik:** gün toplamları, kendi zikirlerin ve ayarlar cihazda ve şifreli yedekte (`days`, `dhikr`, `profile`). Analitik yalnızca içeriksiz, toplu olaylar: `round_completed`/`target_reached {target, custom}`, `tesbihat_started/completed`, `goal_reached {goal}`, `custom_dhikr_created {has_arabic, target}`… Zikrin adı, metni ya da dokunuş başına sayım asla gönderilmez.
- Demo verisi `lib/demo.dart` içinde saf bir fonksiyondur (`buildDemo`): altı hafta (günde 2–4 tesbihat, cuma salavat, ara ara istiğfar ve kendi zikirlerin), 17 günlük seri, dile göre iki özel zikir (Yâ Latîf, Yâ Hayy yâ Kayyûm), sayaçta 21/33 Sübhânallah, tesbihat ikinci adımda. Tohum (`kDemoSeed`) `test/demo_test.dart` ile seçildi; yeni tohum: `DEMO_SEED_SEARCH=1 flutter test test/demo_test.dart`.
