# Yayın rehberi — App Store & Google Play kontrol listesi

Her yeni uygulama için baştan sona. Bir kez hesapları kurduktan sonra uygulama başına ~2 saat.

## 0. Bir kerelik hesaplar

- [ ] **Apple Developer Program** ($99/yıl) — şirket olarak açarsan D-U-N-S numarası gerekir (birkaç gün sürer).
- [ ] **Google Play Console** ($25 tek sefer). ⚠️ 2023 sonrası açılan **kişisel** hesaplarda yayından önce *en az 12 test kullanıcısıyla 14 gün kesintisiz kapalı test* zorunlu (Google bu sayıyı Aralık 2024'te 20'den 12'ye indirdi; güncel kuralı Play Console'da kontrol et). Şirket hesabında bu yok → mümkünse kuruluş hesabı aç.
- [ ] **AdMob** hesabı → ödeme bilgileri, vergi formu (W-8BEN), `app-ads.txt` için bir web sitesi.
- [ ] **RevenueCat** hesabı (ücretsiz başlar) → App Store Connect API anahtarı + Google Play servis hesabı bağla.
- [ ] Gizlilik politikası, kullanım koşulları ve destek sayfaları **hazır**: arka uç her uygulama için TR/EN sunuyor (`/privacy/<app>`, `/terms/<app>`, `/support/<app>`; dil tarayıcıya göre, `/tr` ya da `/en` ekiyle sabitlenir). Sunucudaki `.env`'e `LEGAL_NAME`, `LEGAL_EMAIL`, `SERVER_COUNTRY` yaz. Alan adı alınca `Env.productionApiBaseUrl`'i değiştir; `app-ads.txt` için alan adının kökünde bir dosya gerekir.
- [ ] Arka uç: bir VPS (2 GB RAM yeter) → `docker compose --profile prod up -d`, DNS'te `api.alanadin.com`.

## 1. Kimlik ve yapılandırma

- [ ] `apps/<app>/factory.json`: `bundleId` (ör. `com.sirketin.habit`, **sonradan değişmez**), adlar.
- [ ] AdMob'da uygulamayı ekle (iOS + Android ayrı) → **uygulama kimliklerini** `factory.json`'a yaz.
- [ ] AdMob'da reklam birimleri oluştur: banner, geçiş, ödüllü (+ açılış) → kimlikleri `lib/config.dart`'a yaz.
- [ ] AdMob → Gizlilik ve mesajlar: **GDPR mesajı** ve **IDFA açıklama** mesajı oluştur (UMP formu bunları gösterir).
- [ ] `dart run tools/configure_app.dart apps/<app>`
- [ ] `lib/config.dart` → `appStoreId` (App Store Connect'te uygulamayı oluşturunca görünür) ve destek e-postası. Gizlilik/koşullar bağlantıları `StoreLinks.portfolio` ile arka uçtan gelir.
- [ ] iOS: Xcode → Runner → *Signing & Capabilities* → Team seç. *Push Notifications* gerekmez (yerel bildirim).
- [ ] iOS SKAdNetwork listesinin tamamını Google'ın güncel listesinden `Info.plist`'e ekle (araç sadece Google'ınkini ekliyor).
- [ ] (İsteğe bağlı) iOS'ta uygulama adı ve takip izni metnini dil başına göstermek için Xcode'da `InfoPlist.strings` ekle (File → New → Strings File → Localize → en, tr): `"CFBundleDisplayName" = "Seri";`

## 2. Satın almalar (RevenueCat)

- [ ] App Store Connect → Uygulama içi satın alımlar: `premium_weekly`, `premium_annual` (otomatik yenilenen, aynı abonelik grubu) + `premium_lifetime` (tüketilmeyen).
- [ ] Play Console → Abonelikler + Uygulama içi ürünler: aynı kimlikler.
- [ ] Ülke bazlı fiyatlandırma: Türkiye için ayrı fiyat belirle (TL fiyat algısı çok önemli).
- [ ] RevenueCat → Entitlement: `premium` → üç ürünü bağla → Offering `default` → paketler: `$rc_weekly`, `$rc_annual`, `$rc_lifetime`.
- [ ] Derleme: `--dart-define=RC_APPLE_KEY=appl_... --dart-define=RC_GOOGLE_KEY=goog_...`
- [ ] Sandbox / lisans test hesabıyla satın al → geri yükle → reklamlar kayboluyor mu kontrol et.

## 3. Derleme

```bash
cd apps/<app>
flutter test
# Android (Play'e .aab yüklenir)
flutter build appbundle --release \
  --dart-define=RC_GOOGLE_KEY=goog_xxx
# iOS (Mac gerekir)
flutter build ipa --release \
  --dart-define=RC_APPLE_KEY=appl_xxx
```

- [ ] Sunucu adresi: yayın derlemeleri `Env.productionApiBaseUrl` adresine bağlanır
  (`packages/app_core/lib/src/config/app_config.dart`). Mağazaya çıkmadan önce kendi alan adını
  (ör. `api.alanadin.com`) sunucuya yönlendirip bu adresi değiştir: mağazadaki sürümler bu adresi
  yıllarca kullanır, kullanıcı yedekleri de oradadır.
- [ ] Mağaza ekran görüntüleri: `node tools/store_shots/shoot.cjs [uygulama] --locales tr,en`
  → `build/store_shots/<uygulama>/<dil>/appstore` (1290×2796, iPhone 6.9"/6.7") ve `play` (1080×2160),
  ayrıca Play'in zorunlu öne çıkan görseli `<dil>/play_feature_1024x500.png` ve simgesi `play_icon_512.png`.
  Hangi ekranların, hangi başlıkla çekileceği `tools/store_shots/shots.json` içinde. Görseller demo
  verisiyle, internetsiz ve premium açık derlenir (`DEMO_DATA` + `DEMO_PREMIUM`; mağaza derlemesinde etkisizdir).
- [x] Android yükleme anahtarı: Mac'te bir kez oluşturuldu (`~/appfactory-keys/upload.jks`, PC işi
  `keystore`; şifre hiçbir yere yazılmadı). **Klasörü yedekle.** Bütün uygulamalar aynı yükleme
  anahtarını kullanır; Play App Signing açık kalsın (uygulama imza anahtarını Google tutar).
- [ ] İmzalı paket: PC işi `build_aab` (`apps/<app>`) → `~/appfactory-builds/<app>-<sürüm>.aab`.
  GitHub'ın derlediği AAB'ler hata ayıklama anahtarıyla imzalıdır, **Play'e yüklenmez**.
- [x] Her derlemede CI'daki **Play kontrolleri** (`tools/ci/play_check.py`): hedef SDK, 16 KB sayfa
  uyumu, hata ayıklama kapalı, kısıtlı izinler, çocuk uygulamasında reklam kimliği yok.
- [ ] Sürüm: `pubspec.yaml` → `version: 1.0.0+1`; her yüklemede `+N` artmalı.
- [ ] Sunucuda `minBuild` ile eski, hatalı sürümleri zorunlu güncellemeye yönlendirebilirsin.

## 4. Mağaza sayfası

- [ ] Metinler: `apps/<app>/store/listing.md` (TR + EN; en az 3 dil daha ekle).
- [ ] Ekran görüntüleri: iPhone 6.9" (1320×2868) + 6.5" ve Android telefon (1080×1920+). İlk 2 görsel en önemlisi.
- [ ] Uygulama ikonu: `assets/branding/icon.png` (1024, saydamlık yok).
- [ ] Kategori: Sağlık ve Fitness / Verimlilik. Yaş: 4+ / Herkes.
- [ ] Destek URL'si: `https://<api>/support/<app>`, gizlilik politikası URL'si: `https://<api>/privacy/<app>`. Uygulamaya özel veri/uyarı metinleri `backend/seed/apps.json` → `legal` (`data`, `disclaimer`, `sensitive`, `kids`, `location`, `ads`, …).

## 5. Gizlilik formları (en sık ret sebebi)

**App Store — App Privacy (Nutrition label):**
| Veri türü | Toplanıyor mu | Kullanıcıya bağlı mı | Takip |
|---|---|---|---|
| Tanımlayıcılar → Cihaz kimliği (reklam, AdMob) | Evet | Hayır | **Evet** (ATT kabul edilirse) |
| Kullanım verisi → Ürün etkileşimi (kendi analitiğimiz) | Evet | Hayır | Hayır |
| Tanı → Çökme verisi (`app_error` olayı) | Evet | Hayır | Hayır |
| Satın almalar (RevenueCat) | Evet | Hayır | Hayır |
| Diğer kullanıcı içeriği (şifreli yedek) | Evet (sadece kullanıcı yedek alırsa) | Hayır | Hayır |

**Google Play — Data safety ve diğer Uygulama içeriği formları:** uygulama başına hazır cevaplar
`docs/PLAY_FORMLARI.md` dosyasında (AdMob'un resmi beyan rehberine göre). Ödeme sistemi (RevenueCat)
kurulmadan yayınlanan sürümlerde "Satın alma geçmişi" beyan edilmez ve içerik derecelendirmede
"dijital ürün satın alma: Hayır" seçilir.

**Diğer:**
- [ ] Play → İçerik derecelendirme anketi, hedef kitle (13+ seç; çocuklara yönelik değil → AdMob ayarlarıyla uyumlu), reklam içeriyor: **Evet**.
- [ ] Apple → Export compliance: araç `ITSAppUsesNonExemptEncryption = false` ekledi (HTTPS + kullanıcı verisi koruması muaftır).
- [ ] Apple → "Sign in" yok → demo hesabı gerekmez.

## 6. İnceleme tuzakları (önceden önlenmiş olanlar ✅)

- ✅ Ödeme sistemi kurulmadan (RevenueCat anahtarı yokken) hiçbir uygulamada premium/ödeme arayüzü görünmez, kilitli özellikler açıktır; mağaza metinlerinde de premium/abonelik geçmez (uygulamada olmayan şeyi vaat etmek ret sebebi)
- ✅ Ödeme açılınca paywall'da kapatma butonu, fiyat, süre, otomatik yenileme metni, Gizlilik + Şartlar bağlantıları, **Satın alımları geri yükle**
- ✅ ATT izni reklamdan önce ve kullanıcı uygulamayı tanıdıktan sonra (onboarding sonrası) soruluyor
- ✅ Bildirim izni bağlam içinde (onboarding son sayfası / hatırlatıcı açılırken) isteniyor
- ✅ Debug'da test reklamları; çocuklara yönelik değil
- ✅ Android 13+ bildirim izni bağlam içinde; reddedilirse açıklama, kalıcı reddedildiyse "Ayarları aç"
- ✅ Tam zamanlı alarm yalnızca Vakit'te ve `SCHEDULE_EXACT_ALARM` ile (kullanıcı izni; `USE_EXACT_ALARM` yok → Play beyanı gerekmez); konum ön plan hizmeti türü yok
- ⚠️ Apple 4.3 (spam): Portföydeki uygulamalar *farklı amaçlara* hizmet etmeli; aynı uygulamanın renk değiştirilmiş kopyalarını yükleme. Her uygulamada farklı ana özellik + farklı ikon/isim.
- ⚠️ Apple 3.1.2: Abonelik "sürekli değer" sunmalı → premium özellikleri (istatistik, sınırsız, temalar) somut tut.

## 7. Play'e ilk yükleme (sıra)

1. Play Console → **Uygulama oluştur** (ad, paket adı koddakiyle birebir: `com.appfactory.<app>`, varsayılan dil, uygulama/oyun, ücretsiz).
2. Mac'te imzalı paket: PC işi `build_aab` → `~/appfactory-builds/<app>-<sürüm>.aab`.
3. **Test → Dahili test** → yeni sürüm → AAB'yi yükle → kendini test kullanıcısı ekle. Play'in
   **ön yayın raporu** (gerçek cihazlarda otomatik test) birkaç saat içinde çıkar: çökme/ANR/erişilebilirlik uyarılarını düzelt.
4. **Mağaza girişi**: `apps/<app>/store/listing.md` (7 dil), görseller `node tools/store_shots/shoot.cjs <app>`.
5. **Uygulama içeriği**: `docs/PLAY_FORMLARI.md`.
6. 2023 sonrası açılmış kişisel hesapta: **Kapalı test**, en az 12 test kullanıcısı, 14 gün kesintisiz → sonra üretime erişim başvurusu.
7. Üretim → kademeli yayın (%20 → %100).

## 8. Yayın sonrası

- [ ] `backend/seed/apps.json` → `iosAppId`, `androidPackage`, `iconUrl` doldur → seed → çapraz tanıtım başlar.
- [ ] AdMob → `app-ads.txt` doğrulaması (sitende `/app-ads.txt`).
- [ ] İlk hafta: `admin stats <app> 7` → onboarding tamamlama, paywall dönüşümü, 1. gün tutma.
- [ ] Yorumlara cevap ver; 1 yıldızlıların sorununu bir sonraki sürümde çöz.
