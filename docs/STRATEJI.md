# Portföy stratejisi: "çok uygulama × küçük gelir"

## 1. Temel fikir

Tek bir hit yerine, aynı çekirdeği kullanan **20–50 niş uygulama**. Her biri ayda $50–$500 getirirse toplam ciddi bir gelire dönüşür. Riskler dağılır; biri mağazadan düşse de diğerleri devam eder.

Bu repo bunun için kuruldu: yeni bir uygulamanın **yalnızca kendi özelliği** yazılır (genelde 1–3 gün), gerisi `app_core`'dan gelir.

## 2. Gelir modeli (her uygulamada aynı)

| Kaynak | Nasıl | Varsayılan ayar (sunucudan değiştirilebilir) |
|---|---|---|
| Banner | Alt menünün üstünde tek adaptif banner | Açık |
| Geçiş reklamı | Sadece doğal molalarda (kaydetme, geçmiş ekranı) | En az 4 işlemde bir, 120 sn arayla, ilk 2 oturumda yok |
| Ödüllü reklam | "Reklam izle → +1 slot / 24 saat premium içecek" | Açık |
| Açılış reklamı | Uygulamaya geri dönünce | **Kapalı**, A/B testten sonra aç |
| Abonelik | Haftalık + yıllık | Onboarding sonrası yumuşak paywall + her 5. oturumda |
| Ömür boyu | Tek seferlik | "En avantajlı" rozeti |

**Kabaca hesap (uygulama başına, Türkiye + global karışık):**
- 300 günlük aktif kullanıcı × (banner + geçiş) eCPM ortalaması ≈ **$1.5–4/gün** reklam
- 10.000 indirmede %1–2 dönüşüm × ~$15 ortalama ≈ **$1.500–3.000 toplam satın alma**
- → Uygulama başına **$100–300/ay** gerçekçi bir hedef; 20 uygulama ≈ $2.000–6.000/ay

Gelirin büyük kısmını birkaç uygulama getirir (ilk %10 gelirin çoğunu yapar). Bu yüzden **çabuk dene, veriye bak, iyiye yatırım yap**.

## 3. Haftalık döngü

1. **Pazartesi**: Bir niş seç (aşağıdaki listeden), mağazada rakiplere bak (yorumlardaki şikâyetler = senin özelliklerin).
2. **Salı–Çarşamba**: `dart run tools/new_app.dart ...` → özelliği yaz → testler.
3. **Perşembe**: Mağaza görselleri, metinler (TR + EN + en az 3 dil daha), yayın.
4. **Cuma**: Önceki uygulamaların istatistiklerine bak (`admin stats`), sunucudan reklam/paywall ayarlarını değiştir.

## 4. Metrikler ve hedefler

| Metrik | Nereden | Hedef |
|---|---|---|
| 1. gün tutma | `installs` + `dau` | > %30 |
| 7. gün tutma | aynı | > %12 |
| Onboarding tamamlama | `onboarding_complete / first_open` | > %80 |
| Paywall → satın alma | `purchase_success / paywall_view` | > %2 |
| Mağaza puanı | Konsollar | > 4.5 |

Tutma düşükse önce **bildirim izni oranına** ve **ilk günkü deneyime** bak (değerlendirme ve reklam ayarlarıyla oynamadan önce).

## 5. ASO (mağaza optimizasyonu) — en ucuz büyüme

- **Başlık**: "Marka: Ana anahtar kelime" (ör. "Seri: Alışkanlık Takibi"). Apple 30, Google 30 karakter.
- **Alt başlık / kısa açıklama**: ikinci anahtar kelime grubu.
- **Apple anahtar kelime alanı** (100 karakter): virgülle, boşluksuz, başlıktaki kelimeleri tekrarlama.
- **Yerelleştir**: Her dil ayrı bir arama pazarıdır. Çeviriyi en az TR, EN, DE, ES, PT, FR, ID, JA'ya genişlet (`lib/l10n/*.arb` + mağaza metni).
- **Ekran görüntüleri**: İlk 2 görsel indirme kararının %80'i. Fayda yazan büyük başlık + koyu/açık tema.
- **Puan**: Uygulama zaten sadece mutlu anlarda değerlendirme istiyor; destek e-postalarına 24 saatte cevap ver.
- **Güncelleme ritmi**: Ayda en az 1 güncelleme, mağaza algoritmaları aktif uygulamaları sever.

## 6. Çapraz tanıtım (portföyün gizli silahı)

Her uygulamanın ayarlarında "Diğer uygulamalarımız" bölümü var ve sunucudaki `apps` koleksiyonundan beslenir. Yeni uygulama yayınlanınca `backend/seed/apps.json`'a ekle → **mevcut tüm kullanıcılar** yeni uygulamayı görür. Bedava kullanıcı edinimi.

## 7. Fabrikaya uygun sıradaki 20 uygulama

Hepsi internetsiz çalışır, sunucu maliyeti yok, mevcut bileşenlerle 1–3 günde biter:

| # | Uygulama | Ana özellik | Premium kancası | Not |
|---|---|---|---|---|
| 1 | Oruç/Aralıklı oruç zamanlayıcı | Pencere sayacı, ilerleme halkası | Özel planlar, istatistik | Yüksek arama hacmi |
| 2 | Ruh hali günlüğü | Günde 1 emoji + not, ısı haritası | Trendler, dışa aktarma | Alışkanlık bileşenleri hazır |
| 3 | Uyku takibi (manuel) | Yatma/kalkma, hedef | Haftalık rapor | Akşam bildirimi hazır |
| 4 | Odak zamanlayıcı (Pomodoro) | Halka + bildirim | Özel süreler, ses | |
| 5 | Basit bütçe / harcama | Kategori + aylık grafik | Sınırsız kategori, yedek | Çubuk grafik hazır |
| 6 | Abonelik takipçisi | Yenileme hatırlatıcı | Sınırsız abonelik | Bildirim kritik |
| 7 | Kitap okuma takibi | Sayfa hedefi, seri | İstatistik | |
| 8 | Adım hedefi (manuel/sağlık) | Halka | — | Sağlık API'si sonra |
| 9 | Vitamin / ilaç hatırlatıcı | Zamanlı bildirim | Sınırsız ilaç | Çok yüksek tutma |
| 10 | Bebek beslenme/uyku kaydı | Hızlı kayıt butonları | Çoklu bebek, rapor | Ebeveynler çok sadık |
| 11 | Sigara bırakma sayacı | Geçen süre, kazanılan para | Rozetler | Konfeti/kilometre taşı hazır |
| 12 | Diş fırçalama / bakım rutini | Sabah-akşam check | Rutin şablonları | |
| 13 | Etkinlik geri sayımı | Widget'lık sayaçlar | Sınırsız sayaç, temalar | |
| 14 | Antrenman günlüğü (basit) | Set/tekrar kaydı | Grafikler | |
| 15 | Bitki sulama hatırlatıcı | Bitki listesi + aralık | Sınırsız bitki | |
| 16 | Dua/zikir sayacı (tesbih) | Büyük sayaç butonu | Hedefler, temalar | TR/Orta Doğu'da güçlü |
| 17 | Namaz vakitleri | Konuma göre vakitler | Ezan sesleri | İnternetsiz hesaplama mümkün |
| 18 | Kelime ezberleme (kartlar) | Aralıklı tekrar | Hazır desteler | |
| 19 | Şükür günlüğü | Günde 3 madde | Hatırlatıcı saatleri | |
| 20 | Ekran süresi hedefi (manuel) | Günlük hedef ve seri | — | Sonra native kilit sürümü |

Önceki analizdeki yapay zekâ fikirleri (evrak asistanı, YKS koçu) daha büyük ama **sunucu maliyetli** projeler. Bu fabrikada portföy geliri oturduktan sonra ayrı bir hat olarak eklemek mantıklı (`ApiClient` + arka uca bir AI vekil ucu).
