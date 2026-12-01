# Vakit — sahibinin gerçek telefondaki denemesi (2026-12-01)

Kuyrukta bir işe bağlı değil; sahibi Vakit'i kendi telefonunda denedi, geri bildirimini ve logları buraya koydum.
Cihaz: Xiaomi POCO X3 NFC (M2007J20CI, MIUI, Android 12), USB. APK: `prayer` release, main `ca8dcad`
(debug anahtarıyla imzalı), sıfırdan kuruldu.

## 1. Hata: "Konumumu kullan" → izin verildi → "Konum bulunamadı"

Sahibi: "Konumu kullan dedim, izin verme ekranı çıktı, 'Uygulamayı kullanırken' dedim, konum bulunamadı dedi."
Ekran: `phone-now.png` ("Konum bulunamadı — Telefonunuz şu an konum bilgisi alamadı…", Tekrar dene).

Kanıt (ham log ve dumpsys yalnızca PC'de tutuldu, gizlilik için git'e konmadı; özet:)
- İzin verildi: `18:55:06 GrantPermissionsViewModel … LOCATION … package=com.appfactory.prayer`;
  `ACCESS_COARSE_LOCATION: granted=true`. Konum açık (`location_mode=3`).
- Telefonun HİÇBİR sağlayıcısında son konum yok: passive/network/fused/gps `last location=null`.
  Konum servisi 18:46:29'da yeni açılmış; 18:51:30'da GMS fused 30 sn GPS (HIGH_ACCURACY) denemiş, fix alamamış
  (kapalı alan). Ağ konumu sağlayıcısı Xiaomi'nin (`com.xiaomi.metoknlp`), Google'ınki değil.
- **İzin verildikten (18:55:06) sonra konum servisinin Event Log'unda Vakit'ten ya da onun adına GMS'ten tek bir
  konum isteği (registration) YOK.** Yani uygulama büyük olasılıkla yalnızca son bilinen konuma bakıyor
  (`getLastKnownPosition`) ya da istek hiç sağlayıcıya ulaşmadan bitiyor; son bilinen konum olmayan telefonda
  sonuç her zaman "bulunamadı".
- Logcat'te Geolocator/flutter hata satırı yok (yalnızca `FlutterGeolocator: Creating service / Binding`).
  `JSONException: No value for karna` MIUI'nin kendi iç hatası, Vakit ile ilgisi yok.

Öneri (karar sizin): son bilinen konum yoksa gerçekten yeni konum iste (`getCurrentPosition`, düşük/orta doğruluk,
~15–20 sn zaman aşımı), beklerken "Konumunuz bulunuyor…" göster; zaman aşımında mevcut mesaj + liste iyi.
Xiaomi'de GMS fused yerine `forceAndroidLocationManager` ile ağ sağlayıcısını denemek de bir yedek olabilir.
Emülatörde (t038) çalışıyordu çünkü emülatörde son bilinen konum hep dolu.

## 2. Sahibinin metin / özellik geri bildirimi (olduğu gibi)

- Tanıtım ekranı başlığı **"Güvenebileceğiniz namaz vakitleri" saçma olmuş** — "namaz vakti o kadar da güvenilmesi
  zor bir şey değil". Değiştirilmeli.
- **"Hiçbir vakti kaçırmayın" kısmı iyi.**
- **"Ramazan'da yanında"** yerine **ayetlerle ilgili** bir şey yazılsın.
- **Kilit ekranına her gün farklı bir ayet bildirimi** gelsin (günlük ayet bildirimi; her gün farklı ayet).

## 3. Sahibinin ikinci geri bildirimi (yeni sürüm, main a01446e) — özellik istekleri

- **Namaz vakitleri kalıcı bildirim olarak üst çubuğa / kilit ekranına sabitlenebilmeli** (ör. "Sonraki: İkindi 15:21 · 14 dk"
  gösteren, sürekli duran bir bildirim; isteğe bağlı açılıp kapanabilir). Şu an böyle bir bildirim yok.
- **"Kilit ekranına ayet bildirimi hiç gelmedi."** Kontrol ettim: ayet bildirimi her sabah 09:00'a zamanlanmış
  (`dumpsys alarm`: 02 Ara 09:00, 03 Ara 09:00…); uygulama bugün 09:00'dan sonra kurulduğu için ilki yarın gelecek —
  hata değil, ama sahibi "kurunca hemen bir ayet görmeyi" bekliyor. Öneri: ilk kurulumda (ya da bildirim açılınca) hemen
  bir "bugünün ayeti" göstermek ve saati ayarlardan seçilebilir yapmak. Ayrıca kilit ekranında görünürlük (`visibility: public`)
  ve kanal önemi kontrol edilmeli.
- Namaz vakti bildirimleri doğru zamanlanmış görünüyor (Kadıköy/İstanbul: 01 Ara İkindi 15:21, Akşam 17:42, Yatsı 19:07;
  ertesi günler İmsak/Güneş(?) 06:30, Öğle 12:56…), `SCHEDULE_EXACT_ALARM` granted. 15:21 bildirimi sahibiyle kilit ekranında test ediliyor.
- Not: telefonun saati Wi-Fi'ye bağlanana kadar 17 Ağustos'tu (SIM yok); konum testi (t041) bu yüzden önce çevrimdışı yapıldı.
