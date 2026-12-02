# Play Console formları — hazır cevaplar

Play Console → uygulama → **Politika ve programlar → Uygulama içeriği**. Yanlış beyan en sık ret
sebebidir; aşağıdaki cevaplar kodun bugünkü haline göre yazıldı. Uygulamaya yeni bir SDK ya da
veri akışı eklenirse bu dosya güncellenir.

Kaynak: AdMob'un resmi Play beyan rehberi
(<https://developers.google.com/admob/android/privacy/play-data-disclosure>): Google Mobile Ads
SDK'sı **IP adresini (yaklaşık konum için), kullanıcı etkileşimlerini, teşhis bilgilerini ve
cihaz kimliklerini (reklam kimliği, uygulama grubu kimliği)** otomatik olarak *toplar ve
paylaşır*; amaçlar: reklam, analiz, dolandırıcılığı önleme; hepsi TLS ile şifreli aktarılır.

---

## Vakit / Salah (`com.appfactory.prayer`)

| Form | Cevap |
| --- | --- |
| **Gizlilik politikası** | `https://api.187-77-66-202.sslip.io/privacy/prayer` |
| **Uygulama erişimi** | Tüm işlevler özel erişim gerekmeden kullanılabilir (giriş yok). |
| **Reklamlar** | Evet, uygulamamda reklam var. |
| **İçerik derecelendirme** | Kategori: *Diğer tüm uygulama türleri*. Şiddet, korku, cinsellik, kumar, küfür, uyuşturucu, kaba mizah: **Hayır**. Kullanıcılar birbiriyle etkileşim kuramaz / içerik paylaşamaz: **Hayır**. Konumu başka kullanıcılarla paylaşır mı: **Hayır**. Dijital ürün satın alma: **Hayır** (ödeme sistemi açılınca **Evet** yapılır). Sonuç: herkes / PEGI 3. |
| **Hedef kitle** | **18 ve üzeri** (istersen 16–17 de). "Çocuklara hitap ediyor mu?": **Hayır**. |
| **Haber uygulaması** | Hayır. |
| **Sağlık özellikleri** | Hayır. |
| **Finansal özellikler** | Uygulamamda finansal özellik yok. |
| **Devlet uygulaması** | Hayır. |
| **Reklam kimliği** | Evet, reklam kimliği kullanıyor → amaçlar: Reklam veya pazarlama, Analiz, Dolandırıcılığı önleme/güvenlik. |
| **Ön plan hizmetleri / tam zamanlı alarm** | Beyan gerekmez: `SCHEDULE_EXACT_ALARM` kullanıcı izniyle çalışır (`USE_EXACT_ALARM` yok), konum ön plan hizmeti türü yok (CI'daki Play kontrolü bunu her derlemede denetler). |

### Veri güvenliği (Data safety)

- Uygulama gerekli kullanıcı verisi türlerini topluyor veya paylaşıyor mu? **Evet**
- Toplanan tüm veriler aktarım sırasında şifreleniyor mu? **Evet**
- Hesap: **Uygulamada hesap oluşturulamaz.**
- Kullanıcılar verilerinin silinmesini isteyebilir mi? **Evet** — e-posta ile (gizlilik politikasındaki iletişim).

| Veri türü (Play kategorisi) | Toplanıyor | Paylaşılıyor | İsteğe bağlı mı | Amaçlar | Neden |
| --- | --- | --- | --- | --- | --- |
| Konum → **Yaklaşık konum** | Evet | Evet | Hayır | Reklam veya pazarlama, Analiz, Dolandırıcılığı önleme | AdMob IP adresinden yaklaşık konum çıkarır. *Uygulamanın kendi konum kullanımı (yaklaşık; internet yoksa ve kullanıcı hassas konuma izin verdiyse GPS) cihazda kalır, sunucuya gitmez; o beyan edilmez.* |
| Uygulama etkinliği → **Uygulama etkileşimleri** | Evet | Evet | Hayır | Analiz, Reklam veya pazarlama, Dolandırıcılığı önleme | AdMob + kendi anonim istatistiğimiz ("uygulama açıldı" gibi olaylar). |
| Uygulama bilgileri ve performans → **Kilitlenme günlükleri**, **Teşhis** | Evet | Evet | Hayır | Analiz, Dolandırıcılığı önleme | AdMob teşhis bilgisi + uygulamanın kendi hata olayları (`app_error`). |
| **Cihaz veya diğer kimlikler** | Evet | Evet | Hayır | Reklam veya pazarlama, Analiz, Dolandırıcılığı önleme | AdMob reklam kimliği + bizim rastgele kurulum kimliğimiz. |

Beyan edilmeyenler (toplanmıyor): ad, e-posta, telefon, kesin konum, kişiler, fotoğraf, dosya,
mesaj, takvim, sağlık, web geçmişi. Şifreli yedek uçtan uca şifreli olduğu için (anahtar cihazda)
Play tanımına göre "toplama" sayılmaz.

Ödeme sistemi (RevenueCat) açılınca eklenecek: **Finansal bilgiler → Satın alma geçmişi**
(toplanıyor, paylaşılıyor: Hayır, amaç: Uygulama işlevselliği) ve içerik derecelendirmede
"dijital ürün satın alma: Evet".

---

## Diğer uygulamalar

Reklamlı uygulamalar (Seri, Damla, Pencere, Hal, Uyku, Odak, Kumbara, Tesbih) için **Veri
güvenliği** tablosu Vakit ile aynıdır (hepsinde aynı AdMob + anonim istatistik + hata olayları
var; kayıtlar cihazda kalır). Farklar:

| Uygulama | Fark |
| --- | --- |
| Pencere, Hal, Uyku, Damla | **Sağlık özellikleri** sorusu: sağlık *takibi* gibi görünse de veriler cihazda kalır ve tıbbi iddia yoktur; Play'in sağlık beyanında "Sağlık ve fitness"/"Ruh sağlığı" kutularını seçmen istenebilir — formu açtığında ekran görüntüsünü at, birlikte dolduralım. |
| Kumbara | **Finansal özellikler** sorusu: banka bağlantısı, ödeme, kredi yok; yalnızca kişisel harcama defteri. Formu açtığında birlikte bakalım. |
| Pofuduk, Hapır Hupur | **Reklam yok, analitik yok, reklam kimliği yok** (CI'daki Play kontrolü bunu denetler). Hedef kitle: 0–5 / 6–8 → **Families (Aileler) programı**; Veri güvenliği: veri toplamıyor; "Öğretmen onaylı" programına başvurmak isteğe bağlı. |
