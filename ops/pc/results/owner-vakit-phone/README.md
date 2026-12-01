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
