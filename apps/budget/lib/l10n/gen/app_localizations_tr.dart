// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Kumbara';

  @override
  String get navHome => 'Ana sayfa';

  @override
  String get navStats => 'İstatistik';

  @override
  String get navCategories => 'Kategoriler';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get homeOverline => 'Bu ay';

  @override
  String get spent => 'Harcanan';

  @override
  String ofBudget(String amount) {
    return 'Bütçe: $amount';
  }

  @override
  String ofIncome(String amount) {
    return 'Gelir: $amount';
  }

  @override
  String get left => 'Kalan';

  @override
  String perDayHint(String amount, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Önümüzdeki $days gün, günde $amount harcayabilirsin',
      one: 'Bugün için $amount kaldı',
    );
    return '$_temp0';
  }

  @override
  String overBudget(String amount) {
    return 'Bütçeyi $amount aştın';
  }

  @override
  String overIncome(String amount) {
    return 'Bu ayın gelirini $amount aştın';
  }

  @override
  String get overBudgetHint => 'Ayın geri kalanını hafif tutmaya çalış.';

  @override
  String get fromIncome => 'Bu ayın gelirinden geri sayılıyor';

  @override
  String get budgetFallback =>
      'Bu ay gelir kaydı yok: bütçenden geri sayılıyor';

  @override
  String get noBudgetTitle => 'Henüz bütçe yok';

  @override
  String get noBudgetBody =>
      'Her gün ne kaldığını görmek için aylık bütçe belirle.';

  @override
  String get setBudget => 'Bütçe belirle';

  @override
  String get noIncomeTitle => 'Bu ay henüz gelir yok';

  @override
  String get noIncomeBody =>
      'Her gün ne kaldığını görmek için bu ayın gelirini ekle.';

  @override
  String get addIncome => 'Gelir ekle';

  @override
  String dayOfPeriod(int day, int days) {
    return '$days günün $day. günü';
  }

  @override
  String get spentToday => 'Bugün harcanan';

  @override
  String get spentThisWeek => 'Bu hafta';

  @override
  String get incomeMinusSpent => 'Gelir − harcanan';

  @override
  String get incomeThisMonth => 'Gelir';

  @override
  String get averagePerDay => 'Günlük ortalama';

  @override
  String get transactions => 'Hareketler';

  @override
  String get today => 'Bugün';

  @override
  String get yesterday => 'Dün';

  @override
  String get emptyTitle => 'Henüz kayıt yok';

  @override
  String get emptyBody => 'İlk harcamanı ekle: tutar, kategori, kaydet.';

  @override
  String get addExpense => 'Harcama ekle';

  @override
  String get emptyPeriodBody => 'Bu ay henüz bir şey kaydedilmedi.';

  @override
  String get newExpense => 'Yeni harcama';

  @override
  String get newIncome => 'Yeni gelir';

  @override
  String get editEntry => 'Kaydı düzenle';

  @override
  String get expense => 'Gider';

  @override
  String get income => 'Gelir';

  @override
  String get noteHint => 'Not ekle';

  @override
  String get deleteEntry => 'Kaydı sil';

  @override
  String get deleteEntryTitle => 'Bu kayıt silinsin mi?';

  @override
  String get deleteEntryBody => 'Artık toplamlarına sayılmayacak.';

  @override
  String get entryDeleted => 'Kayıt silindi';

  @override
  String get entryUpdated => 'Kayıt güncellendi';

  @override
  String entryAdded(String category, String amount) {
    return '$category · $amount eklendi';
  }

  @override
  String get undo => 'Geri al';

  @override
  String get keypadBackspace => 'Rakamı sil';

  @override
  String get pickDay => 'Günü değiştir';

  @override
  String get addCategory => 'Yeni';

  @override
  String get discardExpenseTitle => 'Bu harcamadan vazgeçilsin mi?';

  @override
  String get discardIncomeTitle => 'Bu gelirden vazgeçilsin mi?';

  @override
  String get discardChangesTitle => 'Değişikliklerden vazgeçilsin mi?';

  @override
  String get discardBody => 'Girdiklerin kaydedilmeyecek.';

  @override
  String get discard => 'Vazgeç';

  @override
  String get keepEditing => 'Düzenlemeye devam et';

  @override
  String get statsTitle => 'İstatistik';

  @override
  String get previousPeriod => 'Önceki ay';

  @override
  String get nextPeriod => 'Sonraki ay';

  @override
  String compareLess(String percent) {
    return 'Geçen aydan $percent az';
  }

  @override
  String compareMore(String percent) {
    return 'Geçen aydan $percent fazla';
  }

  @override
  String get compareSame => 'Geçen ayla hemen hemen aynı';

  @override
  String get compareSameDays => 'Geçen ayın aynı günleriyle karşılaştırıldı';

  @override
  String get compareNone => 'Henüz karşılaştıracak bir ay yok';

  @override
  String get statBiggest => 'En büyük kategori';

  @override
  String get statExpenses => 'Harcama sayısı';

  @override
  String get byCategory => 'Kategoriye göre';

  @override
  String get byCategoryEmpty => 'Bu ay harcama yok.';

  @override
  String get lastMonths => 'Son 6 ay';

  @override
  String get chartLegend => 'Kesikli çizgi: aylık bütçen';

  @override
  String get emptyStatsTitle => 'Henüz rakam yok';

  @override
  String get emptyStatsBody =>
      'Birkaç harcama ekleyince kategori ve aylara göre dağılım burada görünür.';

  @override
  String get statsEmptyCurrentTitle => 'Bu ay henüz kayıt yok';

  @override
  String get statsEmptyCurrentBody =>
      'Harcama ekledikçe bu ayın rakamları burada görünür.';

  @override
  String get statsEmptyPastTitle => 'O ay hiçbir şey kaydedilmemiş';

  @override
  String get statsEmptyPastBody => 'Diğer aylara oklarla geçebilirsin.';

  @override
  String ofLimit(String spent, String limit) {
    return '$spent / $limit';
  }

  @override
  String overLimit(String amount) {
    return 'Limit $amount aşıldı';
  }

  @override
  String get categoriesTitle => 'Kategoriler';

  @override
  String categorySpent(String amount) {
    return 'Bu ay $amount';
  }

  @override
  String get nothingSpent => 'Bu ay harcama yok';

  @override
  String get newCategory => 'Yeni kategori';

  @override
  String get editCategory => 'Kategoriyi düzenle';

  @override
  String get categoryNameHint => 'Kategori adı';

  @override
  String get createCategory => 'Kategori oluştur';

  @override
  String get yourCategories => 'Kategorilerin';

  @override
  String get builtInCategories => 'Hazır kategoriler';

  @override
  String get noCustomCategories =>
      'Kendi kategorilerini oluştur: spor, evcil hayvan, çocuklar…';

  @override
  String freeCategoriesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ücretsiz özel kategori hakkın kaldı',
      zero: 'Ücretsiz özel kategori hakkın kalmadı',
    );
    return '$_temp0';
  }

  @override
  String deleteCategoryTitle(String name) {
    return '“$name” silinsin mi?';
  }

  @override
  String get deleteCategoryBody => 'Harcamaları kalır ve Diğer\'e sayılır.';

  @override
  String get deleteCategory => 'Kategoriyi sil';

  @override
  String get categoryDeleted => 'Kategori silindi';

  @override
  String categoryCreated(String name) {
    return '“$name” eklendi';
  }

  @override
  String get monthlyLimit => 'Aylık limit';

  @override
  String get monthlyLimitSub => 'Bir kategori aşıldığında gör';

  @override
  String get noLimit => 'Yok';

  @override
  String limitTitle(String category) {
    return '$category: aylık limit';
  }

  @override
  String get removeLimit => 'Limit olmasın';

  @override
  String get color => 'Renk';

  @override
  String get icon => 'Simge';

  @override
  String get catFood => 'Dışarıda yemek';

  @override
  String get catGroceries => 'Market';

  @override
  String get catTransport => 'Ulaşım';

  @override
  String get catHome => 'Ev ve kira';

  @override
  String get catBills => 'Faturalar';

  @override
  String get catShopping => 'Alışveriş';

  @override
  String get catHealth => 'Sağlık';

  @override
  String get catFun => 'Eğlence';

  @override
  String get catCoffee => 'Kahve';

  @override
  String get catOther => 'Diğer';

  @override
  String get budgetSection => 'Bütçe';

  @override
  String get currency => 'Para birimi';

  @override
  String get currencyNote => 'Değiştirince tutarlar aynı kalır, çevrilmez.';

  @override
  String get monthlyBudget => 'Aylık bütçe';

  @override
  String get monthlyBudgetSub => 'Bir ayda harcamayı planladığın tutar';

  @override
  String get monthlyBudgetFallbackSub => 'Gelir olmayan aylarda kullanılır';

  @override
  String get budgetSheetHint =>
      'Kira ve faturalar dahil, bir ayda harcamayı planladığın her şey.';

  @override
  String get removeBudget => 'Bütçe olmasın';

  @override
  String get none => 'Yok';

  @override
  String get startDay => 'Ay başlangıcı';

  @override
  String get startDaySub => 'Örneğin maaş günün';

  @override
  String startDayValue(int day) {
    return 'Ayın $day. günü';
  }

  @override
  String get startDayTitle => 'Ayın hangi gün başlasın?';

  @override
  String startDayPreview(String range) {
    return 'Bu ay: $range';
  }

  @override
  String get incomeBased => 'Gelirden geri say';

  @override
  String get incomeBasedSub => '“Kalan” bu ayın geliri eksi harcamalar olur';

  @override
  String get reminder => 'Akşam hatırlatıcısı';

  @override
  String reminderSub(String time) {
    return 'Her gün $time';
  }

  @override
  String get reminderTime => 'Hatırlatma saati';

  @override
  String get reminderBlocked => 'Bu uygulamanın bildirimleri engelli';

  @override
  String get reminderNeedsPermission =>
      'Hatırlatıcı için bildirim izni gerekiyor. Telefon sorduğunda izin ver.';

  @override
  String get notificationsOffTitle => 'Bildirimler kapalı';

  @override
  String notificationsOffAndroid(String app) {
    return 'Telefonun artık sormayacak. Hatırlatıcı için Ayarlar › Uygulamalar › $app › Bildirimler\'den bildirimlere izin ver.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Telefonun artık sormayacak. Hatırlatıcı için Ayarlar › $app › Bildirimler\'den bildirimlere izin ver.';
  }

  @override
  String get reminderTitle => 'Bugün harcama yaptın mı? 🐷';

  @override
  String get reminderBody1 => 'Bugünün harcamalarını birkaç dokunuşla kaydet.';

  @override
  String get reminderBody2 => 'Kısa bir güncelleme ayını yolunda tutar.';

  @override
  String get reminderBody3 => 'Kahve, öğle yemeği, market? Unutmadan ekle.';

  @override
  String get unlock => 'Kilidi aç';

  @override
  String get onboarding1Title => 'Paran nereye gidiyor, bil';

  @override
  String get onboarding1Body =>
      'Harcamalarını saniyeler içinde kaydet, tüm ayını bir bakışta gör.';

  @override
  String get onboarding2Title => 'Üç dokunuş, bitti';

  @override
  String get onboarding2Body =>
      'Tutarı yaz, kategoriyi seç, kaydet. Bugünün tarihi zaten hazır.';

  @override
  String get onboarding3Title => 'Sana ayak uyduran bütçe';

  @override
  String get onboarding3Body =>
      'Aylık bütçeni ve maaş gününü belirle; Kumbara her gün ne kadar harcayabileceğini gösterir.';

  @override
  String get paywallF1 => 'Sınırsız özel kategori';

  @override
  String get paywallF2 => 'Kategori başına aylık limit';

  @override
  String get paywallF3 => 'Reklamsız';

  @override
  String get paywallF4 => 'Bağımsız bir geliştiriciye destek ol';
}
