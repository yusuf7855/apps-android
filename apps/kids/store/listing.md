# Pofuduk / Poffy — mağaza metinleri ve çocuk uygulaması kuralları

## Türkçe (tr-TR)

**Uygulama adı (30):** Pofuduk: Çocuk Oyunları 2-6
**Alt başlık – iOS (30):** Reklamsız eğitici oyunlar
**Kısa açıklama – Play (80):** Hafıza, renkler ve hayvanlar! 2-6 yaş için reklamsız, güvenli oyunlar 🐻
**Anahtar kelimeler – iOS (100):** çocuk,oyun,bebek,eğitici,hafıza,renkler,hayvanlar,okul öncesi,anaokulu,reklamsız,yürümeye

**Açıklama:**
Pofuduk, 2-6 yaş arası çocuklar için sevimli, renkli ve tamamen reklamsız bir oyun bahçesi! 🐻

🧩 HAFIZA — Sevimli hayvan kartlarını çevir, eşlerini bul. Her eşleşmede hayvanın adını duy, kelime dağarcığı gelişsin.
🎈 BALON PATLAT — "Kırmızı balonları patlat!" Sesli yönergelerle renkleri eğlenerek öğren.
🥕 HAYVANLARI BESLE — Tavşana havuç, maymuna muz! Doğru yiyeceği sürükle, kimin ne yediğini keşfet.

👶 MİNİKLER İÇİN TASARLANDI
• Büyük düğmeler, basit dokunuşlar, cezasız oyun: yanlış yoktur, sadece öğrenme vardır
• Sesli anlatım (Türkçe ve İngilizce), yumuşak ses efektleri
• Yıldız toplama ile motivasyon

🔒 EBEVEYNLER İÇİN GÜVENLİ
• Reklam YOK, veri toplama YOK, internet bağlantısı gerekmez
• Satın alma ve ayarlar ebeveyn kapısının arkasında
• Tek seferlik "Tümünü Aç": abonelik yok

**Ekran görüntüsü başlıkları:** 1) Reklamsız, güvenli oyun bahçesi 2) Hafıza: eşleri bul 3) Renkleri öğren 4) Hayvanları besle 5) Ebeveyn kontrolü

---

## English (en-US)

**App name (30):** Poffy: Toddler Games 2-6
**Subtitle – iOS (30):** Ad-free learning games
**Short description – Play (80):** Memory, colors and animals! Safe, ad-free games for ages 2-6 🐻
**Keywords – iOS (100):** kids,toddler,baby,preschool,learning,memory,colors,animals,educational,games for kids,no ads

**Description:**
Poffy is a cute, colorful and completely ad-free playground for kids aged 2-6! 🐻
🧩 MEMORY — flip adorable animal cards and find the pairs; hear each animal's name.
🎈 BALLOON POP — "Pop the red balloons!" Learn colors with spoken prompts.
🥕 FEED THE ANIMALS — carrots for the bunny, a banana for the monkey: drag the right food.
Big buttons, no penalties, voice in English and Turkish. No ads, no data collection, works offline. Purchases and settings are behind a parental gate. One-time unlock, no subscription.

---

## Çocuk uygulaması yayın kuralları (önemli)

**App Store — Kids kategorisi**
- App Store Connect → App Information → **Kids** kategorisi, yaş bandı **5 ve altı** (veya 6–8).
- Kids kategorisinde üçüncü taraf reklam/analitik yasak → bu uygulama `app_ads` paketine **bağlı değil**, analitik kapalı (`kidsMode`). `factory.json` → `"ads": false` olduğu için Info.plist'te ATT metni / AdMob kimliği yok.
- Satın alma, dış bağlantı (gizlilik politikası) ve ayarlar **ebeveyn kapısı** arkasında (Guideline 1.3).
- App Privacy: **Data Not Collected** (RevenueCat yalnızca satın alma doğrulaması için anonim kimlik kullanır; App Store Connect'te "Purchases – not linked to user, not used for tracking" olarak işaretle).

**Google Play — Families politikası**
- Play Console → Uygulama içeriği → **Hedef kitle**: 0-5 ve 6-8 yaş; "Çocuklara yönelik" → Families politikasına tabi.
- Reklam yok → "Uygulama reklam içeriyor mu?" **Hayır**.
- Data safety: veri toplanmıyor / paylaşılmıyor (satın alma Google Play tarafından işlenir).
- İsteğe bağlı: **Teacher Approved** programına başvuru (öğretmen onaylı rozetiyle görünürlük artar).

**Ürün**
- Tek tüketilmeyen ürün: `kids_unlock_all` (App Store "Non-Consumable", Play "In-app product") → RevenueCat entitlement `premium`, offering'de **lifetime** paket.
- Fiyat önerisi: TR ₺99,99 / US $3.99.
