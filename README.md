# App Factory — iOS & Android uygulama fabrikası

Tek bir ortak çekirdek (`app_core`) üzerine **çok sayıda küçük uygulama** çıkarmak için kurulmuş Flutter monorepo'su. Her uygulama sadece kendi özelliğini yazar; monetizasyon, tasarım, animasyonlar, ayarlar, onboarding, paywall, yedekleme, analitik, bildirimler, değerlendirme isteği ve uzaktan ayarlar çekirdekten gelir.

```
app_factory/
├── packages/app_core/      Ortak çekirdek (tüm uygulamalar bunu kullanır)
├── packages/app_ads/       AdMob + GDPR/KVKK onayı + iOS ATT (sadece reklam gösteren uygulamalar)
├── apps/habit/             Uygulama 1: Seri — Alışkanlık Takibi
├── apps/water/             Uygulama 2: Damla — Su Takibi
├── apps/kids/              Uygulama 3: Pofuduk — 2-6 yaş çocuk oyunları (reklamsız)
├── apps/fasting/           Uygulama 4: Pencere — Aralıklı oruç zamanlayıcı
├── apps/mood/              Uygulama 5: Hal — Ruh hali günlüğü
├── apps/sleep/             Uygulama 6: Uyku — Manuel uyku takibi
├── apps/focus/             Uygulama 7: Odak — Odak zamanlayıcı (Pomodoro)
├── apps/budget/            Uygulama 8: Kumbara — Bütçe ve harcama takibi
├── apps/prayer/            Uygulama 9: Vakit — Namaz vakitleri, vakit bildirimi, günün ayeti, Ramazan
├── apps/tesbih/            Uygulama 10: Tesbih — Dijital tesbih ve zikirmatik
├── apps/snack/             Uygulama 11: Hapır Hupur — 4-8 yaş fizik bulmacası (reklamsız)
├── backend/                Dart sunucu + MongoDB (uzak ayar, çapraz tanıtım, analitik, şifreli yedek)
├── tools/                  new_app / configure_app / generate_icons
├── deploy/                 Caddy (otomatik HTTPS)
├── docs/                   Strateji, yayın rehberi, gizlilik politikası
└── docker-compose.yml      MongoDB + API (+ prod'da HTTPS)
```

![Ekranlar](docs/screenshots/overview.png)

*Seri: bugün, alışkanlık detayı (ısı haritası), istatistik (koyu), paywall · Damla: bugün (açık/koyu), geçmiş. Hepsi `--dart-define=DEMO_DATA=true` ile örnek verilerle.*

## Uygulamalar

| Uygulama | Ne yapar | Gelir |
|---|---|---|
| **Seri / Streak** | Alışkanlık takibi: seriler, ısı haritası, hatırlatıcılar, sıralama | Reklam + abonelik/ömür boyu |
| **Damla / Drop** | Su takibi: dalga göstergesi, kişisel hedef, özel bardak boyutları | Reklam + abonelik/ömür boyu |
| **Pofuduk / Poffy** | 4 mini oyun: Hafıza, Balon Patlat (renkler), Sayalım (sayılar), Hayvanları Besle | Reklamsız; ebeveyn kapısı arkasında tek seferlik "Tümünü Aç" |
| **Pencere / Window** | Aralıklı oruç: canlı ilerleme halkası, 13:11–23:1 planları, oruç evreleri, seri ve istatistik, hedef bildirimi | Reklam + abonelik/ömür boyu (18:6, 20:4, OMAD, özel saat, 30/90 gün istatistik) |
| **Hal / Hue** | Ruh hali günlüğü: animasyonlu yüzlerle tek dokunuşla kayıt, etkinlik + not, renkli takvim ve piksel piksel yıl, haftalık grafik, seri, günlük hatırlatıcı | Reklam + abonelik/ömür boyu (tüm geçmiş renkli, "seni ne iyi hissettiriyor", 90 gün/yıl eğilimi, sınırsız özel etkinlik) |
| **Uyku / Drift** | Manuel uyku takibi: "Yatıyorum" / "Uyandım", saat çarklarıyla geçmiş gece, ay evresi kalite ölçeği + etiketler + not, hedef çizgili haftalık grafik, yatış düzeni, uyku borcu, seri, yatma hatırlatıcısı ve sabah hatırlatması | Reklam + abonelik/ömür boyu ("uykunu ne etkiliyor", 30/90 gün analiz) |
| **Odak / Tempo** | Odak zamanlayıcı (Pomodoro): büyük animasyonlu kadran, başlat/duraklat/atla/bitir, 25/5 dk ve her 4 oturumda 15 dk uzun mola, otomatik mola, emojili etiketler, günlük hedef + seri, hedef çizgili günlük grafik, etikete göre odak, elle oturum ekleme/düzenleme, oturum ve mola bildirimleri (uygulama kapalıyken de doğru) | Reklam + abonelik/ömür boyu (özel süreler, sınırsız etiket, 30/90 gün istatistik, en verimli saatler) |
| **Kumbara / Thrift** | Bütçe ve harcama: üç dokunuşla harcama (büyük tuş takımı, son kategori seçili), gelir, geçmiş güne kayıt, bütçeye karşı halka + "günde X harcayabilirsin", maaş gününe göre ay (1–28), kategoriye göre dağılım, son 6 ay grafiği, geçen ayın aynı günleriyle karşılaştırma, 10 hazır + özel kategori, akşam hatırlatıcısı, her para birimi (kesirsiz IDR/JPY dahil) | Reklam + abonelik/ömür boyu (sınırsız özel kategori, kategori başına aylık limit) |
| **Vakit / Salah** | Namaz vakitleri (Diyanet dahil 21 yöntem, cihazda, internetsiz), sonraki vakte geri sayım ve günün saatine göre gökyüzü, vakit bildirimleri + ön hatırlatma, Ramazan modu (iftar/sahur geri sayımı, imsakiye, sahur alarmı, iftar duası, bayram), günün ayeti (Arapça + meal), canlı kıble pusulası, dini günler (kandil/bayram hatırlatması) ve Cuma hatırlatması, Türkiye'nin 81 il / 973 ilçesi + 35 bin şehirlik çevrimdışı arama; varsayılan dil Türkçe | Yalnızca ikincil sayfalarda banner + abonelik/ömür boyu (sınırsız favori ayet, günde 3 ayet, reklamsız); vakitler, bildirimler ve Ramazan her zaman ücretsiz |
| **Tesbih / Tasbih** | Dijital tesbih: alt yarının tamamı tek dokunma alanı (dokunma anında sayar, hızlı dokunuşta sayım kaçmaz), her sayımda hafif, her turda güçlü, hedefte çift titreşim, isteğe bağlı tık sesi, geri al / onaylı sıfırla, hedef 33/99/100/özel/∞, namaz sonrası tesbihat (33·33·33 kendiliğinden ilerler, yüze tamamlayan tehlil), 12 hazır zikir (harekeli Arapça + her dilde okunuş ve anlam), kendi zikrin, günlük hedef + seri, 7/30 gün grafiği, Ramazan günü ve Kadir Gecesi duası, günlük hatırlatıcı | Banner yalnızca liste ve istatistikte (sayaçta asla, geçiş reklamı hiç yok) + abonelik/ömür boyu (tesbih temaları, sınırsız kendi zikrin, tüm geçmiş ve 30 gün istatistik) |
| **Hapır Hupur / Yum Drop** | 4–8 yaş için fizik bulmacası: atıştırmalığı aç arkadaşa ulaştır. Sarmaşığı kaydırarak kes, tahtaya dokun, balonu ve sabun köpüğünü patlat, bulutu üflet; zıp zıp mantar ve tahterevalli. 3 dünya × 12 seviye (Çayır: hamster, Şeker Bulutlar: kuzu, Kumsal: fok), seviye başına 3 yıldız, parmakla gösterilen ipuçları, süre/can/ceza yok. Kendi deterministik fizik motoru, kodla çizilen canlı arkadaşlar ve manzaralar, sentez sesler | Reklamsız; ebeveyn kapısı arkasında tek seferlik "tüm dünyalar" (ödeme yapılandırılmamışsa satın alma arayüzü yok, her şey açık) |

Seri, Damla, Pencere, Hal, Uyku, Odak, Kumbara, Vakit, Tesbih ve Hapır Hupur 7 dilde (TR, EN, ES, PT, DE, FR, ID); Pofuduk TR + EN (sesli anlatımlı).

![Pofuduk](docs/screenshots/kids_overview.png)

![Pencere](docs/screenshots/fasting_overview.png)

*Pencere: sayaç, geçmiş, plan seçimi (açık, EN) ve sayaç (koyu, TR). Ücretsiz planlar uzaktan ayarla (`fasting.freePlans`) değiştirilebilir. Evre açıklamaları bilgilendirme amaçlıdır, tıbbi iddia içermez.*

![Hal](docs/screenshots/mood_overview.png)

*Hal: kayıt + etkinlikler, renkli takvim, "seni ne iyi hissettiriyor" (açık, EN) ve piksel piksel yıl (koyu, TR). Ücretsiz özel etkinlik sayısı ve renkli görünen ay sayısı uzaktan ayarlanır (`mood.freeTags`, `mood.freeHistoryMonths`); eski kayıtlar listede hiçbir zaman gizlenmez. Günlük içeriği cihazda ve şifreli yedekte kalır, analitiğe gitmez. Tıbbi bir araç değildir.*

![Uyku](docs/screenshots/sleep_overview.png)

*Uyku: bu gece, geceyi düzenleme (saat çarkları, ay evresi kalite, etiketler), analiz (açık, EN) ve "uykunu ne etkiliyor" (koyu, TR). Gece yarısını geçen uyku uyandığın güne yazılır; süre gerçek geçen zamandır (yaz saati gecesi 7 / 9 saat). Ücretsiz analiz aralığı ve etki analizi uzaktan ayarlanır (`sleep.freeHistoryDays`, `sleep.freeImpacts`); geceler listede hiçbir zaman gizlenmez. Uyku günlüğü cihazda ve şifreli yedekte kalır, analitiğe gitmez. Uykuyu otomatik ölçmez, tıbbi bir cihaz değildir.*

![Odak](docs/screenshots/focus_overview.png)

*Odak: çalışan oturum, oturumu düzenleme, istatistik (açık, EN) ve en verimli saatler (koyu, TR). Sayaç yalnızca mutlak zamanları saklar (başlangıç, süre, duraklatmalar); uygulama kapalıyken biten oturum planlanan anda tamamlanır ve "Sen yokken" kartında gösterilir, mola kendiliğinden başlar, yeni odak oturumu ise yalnızca uygulama açıkken. Oturum başladığı güne yazılır; süreler gerçek geçen zamandır (yaz saati gecesi de 25 dk). Ücretsiz özel etiket sayısı, istatistik aralığı ve en verimli saatler uzaktan ayarlanır (`focus.freeCustomLabels`, `focus.freeHistoryDays`, `focus.freeBestHours`); oturumlar listede hiçbir zaman gizlenmez. Oturumlar ve etiketler cihazda ve şifreli yedekte kalır, etiket adları analitiğe gitmez.*

![Kumbara](docs/screenshots/budget_overview.png)

*Kumbara: bu ay, harcama ekleme, istatistik (açık, EN) ve kategoriye göre dağılım (koyu, TR). Tutarlar para biriminin en küçük biriminde tam sayı olarak saklanır (asla double değil); ondalık sayısı ISO tablosundan gelir, rupi gibi kesirsiz birimlerde tuş takımında ondalık yerine `000` tuşu çıkar. Para birimi değişince tutarlar çevrilmez, aynı rakamla yeniden etiketlenir. Dönem "ay başlangıcı" gününden (1–28, maaş günü) bir sonrakine kadar sürer ve yalnızca tarih bileşenleriyle hesaplanır. Ücretsiz özel kategori sayısı uzaktan ayarlanır (`budget.freeCustomCategories`); geçiş reklamı yalnızca istatistikten çıkarken, harcama kaydederken asla. Kayıtlar, notlar ve kategoriler cihazda ve şifreli yedekte kalır; analitiğe tutar, not ya da kategori adı gitmez.*

![Vakit](docs/screenshots/prayer_overview.png)

*Vakit: bugün (İstanbul, açık, TR), Ramazan'da iftara geri sayım (İstanbul, koyu, TR), dini günler (Diyanet takvimi) ve canlı kıble pusulası (web demosunda telefon kıbleye dönük varsayılır). Diyanet yöntemi kendi motorumuz ve resmî 2026 cetvelleriyle (25 şehir × 365 gün) ±1 dakika test edildi; diğer yöntemler `adhan_dart` + adhan-js test tabloları. Vakitler seçili şehrin saat diliminde gösterilir. Bildirimler saf bir planlayıcıdan gelir (iOS'ta 64 bildirim sınırı, Android'de tam zamanlı alarm izni `SCHEDULE_EXACT_ALARM`). Geçiş/açılış reklamı ve açılış paywall'ı yok; ücretsiz favori sayısı uzaktan ayarlanır (`prayer.freeFavorites`). Şehir ve konum analitiğe gitmez. Kaynaklar ve lisanslar: `apps/prayer/ASSETS.md`.*

![Tesbih](docs/screenshots/tesbih_overview.png)

*Tesbih: sayaç, namaz sonrası tesbihat, istatistik (açık, EN) ve zikirler (koyu, TR). Sayım parmağın kalkmasını beklemeden dokunma anında olur (her parmak ayrı); durum anında değişir, yazma en geç 250 ms sonra tek seferde ve uygulama arka plana geçerken hemen yapılır (önce sayaç), böylece uygulama öldürülse de ekrandaki sayı kaybolmaz. Her zikir kendi sayısını korur; gün toplamları dokunuşun gününe yazılır (gece yarısını geçen tur ikiye bölünür). Arapça metinler Tanzil "simple" yazımıyla harekeli; testler harf iskeletini ikinci bir kopyayla ve hareke kurallarını denetler. Ramazan 1448 tarihleri tek, testli bir tabloda. Banner yalnızca zikir listesi ve istatistikte; `ads.onAction` hiç çağrılmaz, uzak ayar varsayılanı `ads.interstitial: false`, `ads.appOpen: false`. Ücretsiz kendi zikir sayısı ve geçmiş günleri uzaktan ayarlanır (`tesbih.freeCustomDhikr`, `tesbih.freeHistoryDays`). Gün toplamları, kendi zikirler ve ayarlar cihazda ve şifreli yedekte; analitiğe zikrin adı, metni ya da dokunuş başına sayım gitmez.*

![Hapır Hupur](docs/screenshots/snack_overview.png)

*Hapır Hupur / Yum Drop: başlık ekranı, iki sarmaşık ve parmak ipucu, üç yıldızlı "Delicious!" kartı (EN) ve Şeker Bulutlar haritası, tahterevalliyle fırlayan kurabiye, köpükte süzülen çilek (TR). Fizik motoru saf Dart (`apps/snack/lib/physics/`, eklentisiz: web derlemesi çalışır): konum tabanlı dinamik, sabit 1/120 sn adım, uzamayan ipler (bağlı uzun menzilli bağ + kesilen ucun tek yönlü bağı, nereden kesilirse kesilsin uçuş aynı), balon ipi, durdurmalı tahterevalli (trigonometrisiz döndürme), hız sınırı (hiçbir şey tahtadan geçmez); aynı hamleler bit bit aynı sonucu verir. 36 seviyenin her birinin senaryolu çözümü testte başsız oynatılır: arkadaş yer, 3 yıldız toplanır, hiçbir şey yapmamak kazandırmaz. Seviye tasarımı için `apps/snack/tool/levels.dart` (zamanlama penceresi taraması, yol üstünde yıldız önerisi, çizim). Görseller Fluent Emoji (MIT), Baloo 2 (OFL), sesler sentez; kaynaklar `apps/snack/ASSETS.md`. Demo derlemesinde `/#/play/2-5?demo=1&t=1.5` seviyenin kendi çözümünü 1,5 sn'den oynatır.*

### Çocuk uygulamaları (`kidsMode`)
App Store Kids kategorisi ve Google Play Families kuralları gereği `AppConfig(kidsMode: true)`: reklam SDK'sı yok (uygulama `app_ads`'e bağlı değil), analitik yok, değerlendirme isteği yok, tanıtım/paywall yok. Satın alma, dış bağlantı ve ayarlar **ebeveyn kapısı** arkasında (sayılar yazıyla gösterilir, rakamla girilir). `factory.json` → `"ads": false`. Ayrıntılar: `apps/kids/store/listing.md`.

## Teknoloji seçimleri ve nedenleri

| Konu | Seçim | Neden |
|---|---|---|
| Dil / UI | Flutter 3.50, Dart 3.14, `material_ui` | Tek kod tabanı → iOS + Android. 3.47'den itibaren Material ayrı paket. |
| State | Riverpod 3 | Test edilebilir, servisleri tek yerden enjekte eder |
| Navigasyon | go_router 18 | Alt sekme (StatefulShellRoute), modal paywall, yönlendirme kuralları |
| Cihaz veritabanı | **sembast** (NoSQL, belge tabanlı) | MongoDB telefonda çalışamaz (Realm/Device SDK'nın desteği bitti). sembast, MongoDB'ye benzer JSON belgeleri saklar, internetsiz çalışır, web'de de çalışır. |
| Sunucu veritabanı | **MongoDB 8** (yerel/kendi sunucun, Docker) | İstediğin MongoDB; Atlas'a bağlı değilsin |
| Sunucu | Dart (shelf) | Aynı dil; ~9 MB tek dosya derlenir |
| Reklam | Google AdMob + UMP (GDPR/KVKK) + iOS ATT, ayrı `app_ads` paketinde | Banner + geçiş + ödüllü + (uzaktan açılabilir) açılış reklamı; uygulama `adsBuilder: admobAds` ile dahil eder |
| Oyun grafikleri | Microsoft Fluent Emoji 3D (MIT), Baloo 2 fontu (OFL), çizim manzaralar, sentez sesler, TTS | Lisansı temiz, internetsiz, düşük boyut |
| Satın alma | RevenueCat | Makbuz doğrulama, iki mağaza tek API, $2.5k/ay'a kadar ücretsiz, tüm uygulamalar tek panel |
| Bildirim | flutter_local_notifications | Hatırlatıcılar = günlük aktif kullanıcının 1 numaralı kaynağı |
| Animasyon | flutter_animate + özel painter'lar | Aurora arka plan, ilerleme halkası, su dalgası, konfeti, ısı haritası |

## Hızlı başlangıç

```bash
# 1) Flutter 3.50+ kurulu olmalı
flutter pub get                       # tüm workspace (core + uygulamalar)

# 2) Bir uygulamayı çalıştır
cd apps/habit && flutter run          # veya apps/water

# 3) (İsteğe bağlı) Arka ucu başlat
cp .env.example .env                  # şifreleri doldur
docker compose up -d                  # MongoDB + API → http://localhost:8080
docker compose run --rm --entrypoint /app/admin api seed seed/apps.json

# 4) Uygulamayı arka uca bağla
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080   # Android emülatör
flutter run --dart-define=API_BASE_URL=http://localhost:8080  # iOS simülatör
```

Sunucu adresi: **yayın (release) derlemeleri** varsayılan olarak canlı sunucuya bağlanır
(`Env.productionApiBaseUrl`, şu an `https://api.187-77-66-202.sslip.io`). Geliştirme derlemeleri ve
testler `API_BASE_URL` verilmedikçe **tamamen internetsiz** çalışır (uzak ayar varsayılanları, analitik
kapalı, yedekleme menüsü gizli). `--dart-define=API_BASE_URL=...` her zaman önceliklidir;
`API_BASE_URL=none` yayın derlemesini de internetsiz yapar.

## Yeni uygulama eklemek (fabrika)

```bash
dart run tools/new_app.dart notes --name "Quick Notes" --name-tr "Hızlı Notlar" \
    --org com.sirketin --colors "#F97316,#EF4444" --glyph check
```

Bu komut: Flutter projesini oluşturur, çekirdeğe bağlar, TR/EN çevirileri, onboarding, paywall, ayarlar, reklam alanları, yedekleme, analitik, ikon, splash ve yerel (Android/iOS) ayarları hazırlar. Senin işin `lib/ui/home_page.dart` dosyasına uygulamanın asıl özelliğini yazmak.

## Her uygulamada hazır gelenler (app_core)

- **Onboarding** (animasyonlu, 3 sayfa) → bildirim izni → **yumuşak paywall**
- **Paywall**: haftalık/yıllık/ömür boyu, "%X tasarruf" ve haftalık fiyat hesabı, geri yükleme, yasal metinler (Apple şartları)
- **Reklamlar**: premium'da hiç reklam yok; ilk 2 oturumda tam ekran reklam yok; geçiş reklamı en az her N işlemde ve M saniyede bir; ödüllü reklamla özellik açma; hepsi sunucudan ayarlanabilir
- **Ayarlar**: tema (açık/koyu/sistem), dil, titreşim, yedekleme, değerlendir, paylaş, geri bildirim (cihaz bilgisiyle e-posta), diğer uygulamalarımız, anonim veri tercihi, reklam gizlilik seçenekleri (AB), satın alımları geri yükle
- **Uçtan uca şifreli yedek**: kullanıcı `7K2M-Q9TX-4HZD-W1PB` gibi bir kod alır; yeni telefona girince her şey geri gelir. Sunucu şifreli veriyi görür ama çözemez (AES-256-GCM, anahtar koddan türetilir).
- **Analitik** (kendi sunucunda, MongoDB'de): olaylar cihazda kuyruklanır, toplu gönderilir; günlük aktif kullanıcı, yeni kurulum ve olay sayıları. Kişisel veri yok.
- **Uzak ayar**: reklam sıklığı, paywall zamanlaması, ücretsiz limitler, zorunlu güncelleme (`minBuild`), çapraz tanıtım listesi
- **Değerlendirme isteği**: sadece mutlu anlarda (seri kilometre taşı, hedef tamamlama), en az 4 oturum + 2 gün sonra, 90 gün aralıkla, en fazla 3 kez
- **Tasarım sistemi**: Plus Jakarta Sans fontu, aurora arka plan, cam etkili kartlar, gradyan butonlar, basınca küçülme + titreşim, konfeti, ilerleme halkası, animasyonlu sayılar ve grafikler, hareket azaltma tercihine saygı, büyük yazı desteği (1.35x sınırı)

## Testler

```bash
(cd packages/app_core && flutter test)      # 14 birim test
(cd apps/habit && flutter test)             # seri hesaplama + uçtan uca akış testi
(cd apps/water && flutter test)             # modeller + "hedefe ulaştı" akış testi
(cd apps/fasting && flutter test)           # oruç modeli (gece yarısı/DST), bildirim planı + başlat→düzenle→bitir→geçmiş akışı
(cd apps/mood && flutter test)              # ruh hali modeli (gece yarısı/DST serileri, etkinlik etkisi, ay ızgarası), hatırlatıcı planı + kayıt→takvim/analiz, düzenle/sil/geri al, kilitli ay → paywall
(cd apps/sleep && flutter test)             # uyku modeli (gece yarısı, DST süreleri, düzen, borç, seri, etiket etkisi), hatırlatıcı planı + yatıyorum→uyandım→kalite/etiket→geçmiş, düzenle/sil/geri al, kilitli aralık → paywall
(cd apps/sleep && TZ=Europe/Berlin flutter test test/models_test.dart)   # + TZ=America/New_York: DST gecesi 7 / 9 saat
(cd apps/focus && flutter test)             # sayaç motoru (mutlak zamanlar: duraklat/devam, uygulama kapalıyken biten aşama, 4'te bir uzun mola, gece yarısı/DST), gün toplamları, seri, etiket toplamları, saat dağılımı, bildirim planı + başlat→duraklat→devam→bitir→mola→geçmiş, atla/bitir, hedef kutlaması, düzenle/sil/geri al/elle ekle, premium kapıları → paywall
(cd apps/focus && TZ=Europe/Berlin flutter test test/timer_test.dart test/models_test.dart)   # + TZ=America/New_York: 01:50 + 25 dk = 03:15
(cd apps/budget && flutter test)            # para (kuruş/IDR tam sayı, tuş takımı, biçim, para birimi değişimi), maaş günü dönemleri (ay uzunlukları, artık yıl, DST), toplamlar, günlük harcanabilir, aynı günlerle karşılaştırma, demo hikâyesi (7 dil × 7 gün), 7 dilde tüm anahtarlar + onboarding→paywall→hatırlatıcı, üç dokunuşla ekle→toplamlar, düzenle/sil/geri al, gelir + aşım, 3 ücretsiz özel kategori → paywall, limitler, istatistik + geçiş reklamı yeri, para birimi/maaş günü/hatırlatıcı, küçük ekran + büyük yazı + Almanca taşma yok
(cd apps/prayer && flutter test)            # Diyanet motoru resmî 2026 cetvellerine karşı (25 şehir × 365 gün, ±1 dk), adhan-js test tabloları, yüksek enlem/kutup günleri, saat dilimleri, Hicri + Ramazan tablosu, şehir arama, günün ayeti, bildirim planlayıcı (iOS bütçesi, iftar, sahur, kimlikler), 7 dil eksiksiz + kurulum→şehir→bildirim izni→ayet→favori sınırı → paywall akışları
(cd apps/snack && flutter test)             # fizik (entegrasyon, ip uzunluğu, tünelleme, tahterevalli, determinizm), 36 seviyenin çözümü + "hiçbir şey yapmamak kazanmaz", kesme/dokunma/köpük/üfleme kuralları, ilerleme ve kilitler, 7 dil, gerçek kaydırmayla seviye 1 → yeme → sonraki seviye, "hay aksi" + tek dokunuş, ebeveyn kapısı → kilit açma, ödemesiz sürümde satın alma arayüzü yok, küçük ekran + büyük yazı (en/de/tr)
(cd apps/tesbih && flutter test)            # sayaç motoru (tur/hedef/∞, geri al, 10.000 hızlı dokunuş), tesbihat 33·33·33, gün toplamları + seri (gece yarısı, DST), yazma sırası + yeniden başlatma, Arapça harf/hareke denetimi, 7 dilde okunuş + anlam, Ramazan tablosu, demo hikâyesi (7 dil × 7 gün), onboarding→paywall→hatırlatıcı, 33 dokunuş→tur + titreşimler, hedef/∞/özel, tesbihat akışı, istatistik + premium kilitleri, 3 ücretsiz zikir → paywall, Ramazan, temalar, arka plana geçince kayıt, klavye, animasyonu azalt, tablet, küçük ekran + büyük yazı (de/fr/tr/id)
(cd backend && MONGO_TEST_URL=mongodb://127.0.0.1:27017/portfolio_test dart test)

# Uygulama istemcilerinin gerçek sunucuya karşı sözleşme testi:
(cd packages/app_core && PORTFOLIO_API=http://127.0.0.1:8080 flutter test test/backend_contract_test.dart)
```

## Doğrulama durumu

| Kontrol | Sonuç |
|---|---|
| `flutter analyze` (core + 2 uygulama + araçlar) | ✅ 0 sorun |
| Birim + widget testleri | ✅ core 32, Seri 9, Damla 9, Pencere 21, Hal 33, Uyku 40, Odak 54, Kumbara 84, Vakit 145, Tesbih 90, Hapır Hupur 201 |
| Arka uç entegrasyon testleri (gerçek MongoDB 8) | ✅ 12 |
| İstemci ↔ sunucu sözleşme testi (yedek, analitik, uzak ayar) | ✅ 3 |
| Android release APK (Seri + Damla + Pencere + Hal + Uyku + Odak + Vakit) | ✅ derlendi; manifest, izinler, AdMob kimliği, bildirim alıcıları, TR/EN adlar APK içinde doğrulandı |
| `tools/new_app.dart` ile sıfırdan uygulama üretme | ✅ üretilen uygulama analiz + test geçti |
| iOS derlemesi | ⏳ Mac gerekir (CI'da `workflow_dispatch` ile `macos-latest` işi hazır) |
| Gerçek reklam / satın alma | ⏳ AdMob + RevenueCat hesapları ve gerçek cihaz gerekir (debug'da test reklamları + mağaza simülatörü çalışır) |

## Ekran görüntüleri / demo modu

```bash
flutter run --dart-define=DEMO_DATA=true        # örnek alışkanlıklar ve 2 aylık geçmişle açılır
flutter build web --dart-define=DEMO_DATA=true  # tarayıcıda demo (reklam/bildirim yok)
```

Demo verisi cihaz diline göre (TR/EN) oluşturulur; mağaza ekran görüntüleri için idealdir.

## Yayın öncesi doldurulacaklar (uygulama başına)

1. `apps/<app>/factory.json` → `bundleId`, AdMob **uygulama** kimlikleri → `dart run tools/configure_app.dart apps/<app>`
2. `apps/<app>/lib/config.dart` → AdMob **reklam birimi** kimlikleri, mağaza kimlikleri, gizlilik/şartlar URL'leri, destek e-postası
3. RevenueCat anahtarları: `--dart-define=RC_APPLE_KEY=appl_xxx --dart-define=RC_GOOGLE_KEY=goog_xxx`
4. Android imzalama: `android/key.properties` + keystore
5. `docs/YAYIN_REHBERI.md` adımları

Debug derlemeleri her zaman **Google'ın test reklamlarını** kullanır (kendi reklamına tıklayıp hesabının kapatılması riski yok).

## Dokümanlar

- [docs/STRATEJI.md](docs/STRATEJI.md) — portföy stratejisi, sıradaki 20 uygulama fikri, gelir hesabı, ASO
- [docs/YAYIN_REHBERI.md](docs/YAYIN_REHBERI.md) — App Store & Google Play adım adım yayın kontrol listesi
- [docs/GIZLILIK_POLITIKASI.md](docs/GIZLILIK_POLITIKASI.md) — KVKK/GDPR uyumlu gizlilik politikası şablonu (TR/EN)
- [docs/BACKEND.md](docs/BACKEND.md) — API uçları, veri saklama süreleri, yönetim komutları
- `apps/*/store/listing.md` — mağaza metinleri (başlık, alt başlık, anahtar kelimeler, açıklama)
