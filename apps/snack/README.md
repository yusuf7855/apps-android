# Hapır Hupur / Yum Drop — 4–8 yaş için fizik bulmacası

Atıştırmalığı aç arkadaşa ulaştır: sarmaşıkları kaydırarak kes, balonlara ve
köpüklere dokunup patlat, tahtaları kaldır, bulutları üflet. Fizik gerisini
yapar. app_core üzerinde **çocuk modunda** (`kidsMode: true`): reklam SDK'sı
yok, analitik yok, değerlendirme isteği yok; satın alma, ayarlar ve dış
bağlantılar ebeveyn kapısı arkasında. Genel bilgi: kök [README](../../README.md).

```bash
flutter run                                       # normal
flutter run --dart-define=DEMO_DATA=true          # yarı ilerlemiş harita (ekran görüntüsü / demo)
flutter test                                      # fizik, 36 seviyenin çözümü, akışlar
flutter build web --no-web-resources-cdn --dart-define=DEMO_DATA=true   # mağaza görselleri için web demosu
# Demo derlemesinde /#/play/2-5?demo=1 seviyenin kendi çözümünü oynatır.
```

- **Fizik** (`lib/physics/`): saf Dart, eklentisiz (forge2d yerel kod getirir,
  web derlemesini bozar). Konum tabanlı dinamik, sabit 1/120 sn adım: daireler
  (atıştırmalık, taş, balon), statik kutu/kapsül/disk, ip = sabitlenmiş halka
  zinciri + uzun menzilli bağ (asla uzamaz), balon ipi = en fazla uzaklık bağı,
  durdurmalı ve eksen kaydırmalı tahterevalli (trigonometrisiz döndürme), geri
  sekme, sürtünme, hız sınırı (hiçbir şey tahtadan geçmez). Deterministik: aynı
  girdi → bit bit aynı sonuç (`World.stateHash`).
- **Seviyeler** (`lib/game/levels/`): 3 dünya × 12 seviye, sabit Dart verisi.
  Çayır (sarmaşık, tahta, mantar; ücretsiz), Şeker Bulutlar (balon,
  tahterevalli), Güneşli Kumsal (üfleyen bulut, sabun köpüğü); her dünya
  öncekileri de karıştırır, her yeni mekanik parmakla gösterilir. **Her
  seviyenin çözümü testli** (`test/levels_test.dart`): senaryo başsız simülasyonda
  oynatılır, arkadaş yer ve 3 yıldız toplanır; hiçbir şey yapmamak kazandırmaz.
- **Seviye tasarım aracı** (gönderilmez): `dart run tool/levels.dart` (hepsi),
  `… 2-5` (olay günlüğü, yol), `… 2-5 --scan 0` (zamanlama penceresi),
  `--grid 0 1`, `--stars` (yol üstünde yıldız önerisi),
  `--dump build/levels && python3 tool/draw_levels.py build/levels build/levels.png`.
- **Oyun ekranı** (`lib/ui/game/`): Ticker + CustomPainter, kare başına
  ayırmasız parçacık havuzu, ara kare yumuşatma, son yaklaşmada ağır çekim,
  hafif ekran sarsıntısı, ezilip esneme; arkadaşlar kodla çizilir (nefes alır,
  göz kırpar, gözüyle atıştırmalığı izler, yaklaşınca ağzını açar, hapır hupur
  yer). "Hareketi azalt" açıkken sarsıntı ve ağır çekim kapalı.
- **İlerleme**: `progress` belge deposu (seviye başına en iyi yıldız),
  `backupStores` içinde: şifreli yedekle yeni telefona taşınır.
- **Tek seferlik kilit açma**: 2. ve 3. dünya. Ödeme yapılandırılmamışsa
  (platform için RevenueCat anahtarı yok) hiçbir satın alma arayüzü görünmez ve
  tüm dünyalar açıktır (`purchasesAvailableProvider`, `worldsUnlockedProvider`).
- **Sesler**: `tool/make_sounds.py` ile sentez (lisans derdi yok); müzik yok.
- Kaynaklar ve lisanslar: [`ASSETS.md`](ASSETS.md). Mağaza metinleri:
  `store/listing.md`.
