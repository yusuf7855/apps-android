# Kumbara / Thrift — Basit bütçe ve harcama takibi

app_core üzerine kurulu portföy uygulaması. Genel bilgi için kök [README](../../README.md).

```bash
flutter run                                      # normal
flutter run --dart-define=DEMO_DATA=true         # örnek verilerle (ekran görüntüsü / demo)
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080   # yerel arka uç (Android emülatör)
flutter test
TZ=Europe/Berlin flutter test test/period_test.dart test/reminders_test.dart   # yaz saati (DST) testleri gerçek sayılarla
flutter build web --no-web-resources-cdn --dart-define=DEMO_DATA=true      # mağaza görselleri için web demosu
```

- Uygulamaya özel kod: `lib/` (`config.dart` = mağaza/reklam/satın alma ayarları)
- Yerel ayarlar: `factory.json` → `dart run tools/configure_app.dart apps/budget` (kökten)
- İkon/splash: `python3 ../../tools/generate_icons.py .` → `dart run flutter_launcher_icons` → `dart run flutter_native_splash:create` (glif: `piggy`, kumbara)
- Mağaza metinleri: `store/listing.md`
- **Para asla double değil:** tutarlar para biriminin en küçük biriminde tam sayı (kuruş, sent; IDR/JPY gibi kesirsiz birimlerde tam birim). Ondalık basamak sayısı intl'in ISO tablosundan gelir (`currencyDigits`); tuş takımı (`AmountInput`), biçimlendirme (`Money`) ve ayrıştırma hep buna uyar: IDR'de ondalık tuşu yerine `000` tuşu çıkar.
- Para birimi ayarlardan seçilir; varsayılan cihaz bölgesinden/dilinden (tr → TRY, de/es/fr → EUR, pt → BRL, id → IDR, en_GB → GBP, aksi hâlde USD) ve ilk kayıtta profile sabitlenir (sonradan dil değişse de tutarların anlamı değişmez). Para birimi değiştirmek tutarları **çevirmez**, aynı rakamla yeniden etiketler (12,50 → 12,50; ondalık sayısı farklıysa tek işlemde yeniden ölçeklenir).
- Dönem: "ay başlangıcı" 1–28 (maaş günü). `BudgetPeriod` saf bir sınıftır ve yalnızca tarih bileşenleriyle çalışır (`Dates`; günler arası `Duration(days:)` yok): 15 → 15 Kas – 14 Ara; ay uzunlukları, şubat/artık yıl ve yaz saati günleri testli. "Kalan gün" ve "geçen gün" bugünü de sayar.
- Ana sayfa: dönem başlığı, bütçeye karşı harcama halkası, kalan tutar ve "önümüzdeki N gün, günde X" (tam birime aşağı yuvarlanır, kalandan fazlasını vaat etmez; bütçe aşılınca ne kadar aşıldığı yazar), bugün ve bu hafta, güne göre hareketler. "Gelirden geri say" açıksa kalan, dönemin gelirinden hesaplanır.
- Ekleme ekranı (`/entry/new`, düzenleme `/entry/:id`): büyük tuş takımı, en çok kullanılan kategoriler önde ve son kullanılan seçili gelir, yani çoğu zaman üç dokunuş: + → tutar → Kaydet. Gün geçmişe alınabilir, not eklenebilir; gelir için tek dokunuşla geçiş. Silme geri alınabilir.
- İstatistik: dönemler arasında gezinme, bu ay ve geçen ayın **aynı günleri** karşılaştırması (bitmiş dönemlerde tüm dönem), günlük ortalama, en büyük kategori, kategori dağılımı (yüzdeler `NumberFormat.percentPattern`), son 6 dönem grafiği ve dönemin hareketleri.
- Kategoriler: 10 hazır kategori (adları ARB'de) + özel kategoriler (emoji, ad, renk). Silinen özel kategorinin harcamaları "Diğer"e sayılır. Uzak ayar `budget.freeCustomCategories` (ücretsiz özel kategori, 3); fazlası ve kategori başına aylık limit premium.
- Hatırlatıcı: akşam "bugün ne harcadın" bildirimi (varsayılan kapalı, ayarlardan ya da onboarding izniyle açılır), bir haftalık tek seferlik bildirimler olarak her açılışta yeniden planlanır; bugün bir şey kaydedildiyse bugünkü atlanır.
- Reklam: banner sekmelerin üstünde; geçiş reklamı yalnızca `ads.onAction('stats_leave')` ile istatistikten çıkarken, harcama kaydederken asla. Premium'da hiçbiri yok.
- Gizlilik: kayıtlar, kategoriler ve profil cihazda ve şifreli yedekte (`entries`, `categories`, `profile`); analitik tutar ya da not taşımaz (`entry_added {kind, category, has_note, backdated}`, `category_created`, `budget_set {has_budget}`, `currency_changed {currency}` …; özel kategori adı asla, yalnızca `custom`).
- Demo verisi `lib/demo.dart` içinde saf bir fonksiyondur (`buildDemo`): dile uygun para birimi ve notlarla 6 dönem (dönem başında maaş, kira ve faturalar, haftalık market, hafta içi kahve, hafta sonu eğlence, birkaç büyük alışveriş), iki özel kategori ve iki limit. Bugün dönemin ortasına denk gelecek şekilde ay başlangıcı 1 ya da 15 seçilir. Tohum (`kDemoSeed`) `test/demo_test.dart` ile seçildi: bütçenin rahatça altında, geçen aya göre daha az harcama, zengin kategori karışımı, bugün bir şey var; 7 dilde ve haftanın her gününde. Yeni tohum: `DEMO_SEED_SEARCH=1 flutter test test/demo_test.dart`.
