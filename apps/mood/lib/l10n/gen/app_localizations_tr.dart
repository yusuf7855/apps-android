// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Hal';

  @override
  String get navToday => 'Bugün';

  @override
  String get navCalendar => 'Takvim';

  @override
  String get navInsights => 'Analiz';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get moodAwful => 'Berbat';

  @override
  String get moodBad => 'Kötü';

  @override
  String get moodOkay => 'İdare eder';

  @override
  String get moodGood => 'İyi';

  @override
  String get moodGreat => 'Harika';

  @override
  String get greetingMorning => 'Günaydın';

  @override
  String get greetingAfternoon => 'İyi günler';

  @override
  String get greetingEvening => 'İyi akşamlar';

  @override
  String get greetingNight => 'Merhaba, gece kuşu';

  @override
  String get howAreYou => 'Nasıl hissediyorsun?';

  @override
  String get tapToCheckIn => 'Kaydetmek için bir yüze dokun';

  @override
  String get reactionGreat => 'Buna bayıldım! ✨';

  @override
  String get reactionGood => 'Güzel, sevindim 🙂';

  @override
  String get reactionOkay => 'Kendine kulak verdiğin için teşekkürler';

  @override
  String get reactionLow => 'Paylaştığın için teşekkürler. Kendine nazik ol 💛';

  @override
  String savedAt(String time) {
    return 'Kaydedildi · $time';
  }

  @override
  String get whatsUp => 'Neler yaptın?';

  @override
  String get noteHint => 'Not ekle…';

  @override
  String get notePrivate => 'Gizli: günlüğün bu cihazda kalır';

  @override
  String get done => 'Tamam';

  @override
  String get thisWeek => 'Bu hafta';

  @override
  String get todayTitle => 'Bugün';

  @override
  String averageValue(String value) {
    return 'ort. $value';
  }

  @override
  String get noEntriesToday => 'Bugünkü kayıtların burada görünecek.';

  @override
  String get streakTooltip => 'Kayıt serisi';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün',
    );
    return '$_temp0';
  }

  @override
  String milestoneToast(int days) {
    return '$days günlük seri! 🎉';
  }

  @override
  String milestoneGentle(int days) {
    return '$days gündür kendini dinliyorsun. Bugün kendine nazik ol 💛';
  }

  @override
  String get entrySaved => 'Kayıt eklendi';

  @override
  String get entryUpdated => 'Kayıt güncellendi';

  @override
  String get entryDeleted => 'Kayıt silindi';

  @override
  String get undo => 'Geri al';

  @override
  String get newEntryTitle => 'Yeni kayıt';

  @override
  String get editEntryTitle => 'Kaydı düzenle';

  @override
  String get time => 'Saat';

  @override
  String get errorFuture => 'Kayıt gelecekte olamaz.';

  @override
  String get tagsTitle => 'Etkinlikler';

  @override
  String get deleteEntry => 'Kaydı sil';

  @override
  String get discardEntryTitle => 'Bu kayıttan vazgeçilsin mi?';

  @override
  String get discardChangesTitle => 'Değişikliklerden vazgeçilsin mi?';

  @override
  String get discardBody => 'Girdiklerin kaydedilmeyecek.';

  @override
  String get discard => 'Vazgeç';

  @override
  String get keepEditing => 'Düzenlemeye devam et';

  @override
  String get tagSleep => 'İyi uyku';

  @override
  String get tagExercise => 'Spor';

  @override
  String get tagNature => 'Doğa';

  @override
  String get tagFriends => 'Arkadaşlar';

  @override
  String get tagFamily => 'Aile';

  @override
  String get tagLove => 'Aşk';

  @override
  String get tagWork => 'İş';

  @override
  String get tagReading => 'Okuma';

  @override
  String get tagRest => 'Dinlenme';

  @override
  String get tagFood => 'Güzel yemek';

  @override
  String get tagMusic => 'Müzik';

  @override
  String get tagCreative => 'Yaratıcılık';

  @override
  String get tagSelfcare => 'Öz bakım';

  @override
  String get tagUnwell => 'Halsizlik';

  @override
  String get newTag => 'Yeni';

  @override
  String get newTagTitle => 'Yeni etkinlik';

  @override
  String get tagNameHint => 'Ad, ör. Yoga';

  @override
  String get createTag => 'Etkinlik ekle';

  @override
  String tagCreated(String name) {
    return '$name eklendi';
  }

  @override
  String get manageTags => 'Etkinlikler';

  @override
  String get manageTagsSub =>
      'Hazırları gizle, kendi etkinliklerini ekle veya sil';

  @override
  String get yourTags => 'Senin etkinliklerin';

  @override
  String get noCustomTags => 'Henüz eklemedin.';

  @override
  String get builtInTags => 'Hazır etkinlikler';

  @override
  String freeTagsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count özel etkinlik daha ücretsiz',
      zero: 'Ücretsiz özel etkinlik hakkın bitti. Premium\'da sınırsız.',
    );
    return '$_temp0';
  }

  @override
  String deleteTagTitle(String name) {
    return '“$name” silinsin mi?';
  }

  @override
  String get deleteTagBody =>
      'Kayıtlarından kaldırılır. Ruh hâllerin ve notların kalır.';

  @override
  String get tagDeleted => 'Etkinlik silindi';

  @override
  String get calendarTitle => 'Takvim';

  @override
  String get viewMonth => 'Ay';

  @override
  String get viewYear => 'Yıl';

  @override
  String get previousMonth => 'Önceki';

  @override
  String get nextMonth => 'Sonraki';

  @override
  String get monthEntriesTitle => 'Bu ayın kayıtları';

  @override
  String get noEntriesMonth => 'Bu ay kayıt yok.';

  @override
  String get monthAverage => 'Ay ortalaması';

  @override
  String get daysLogged => 'Kayıtlı gün';

  @override
  String daysLoggedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kayıtlı gün',
    );
    return '$_temp0';
  }

  @override
  String get lockedMonthTitle => 'Her ayı renkli gör';

  @override
  String get lockedMonthBody =>
      'Kayıtların güvende ve aşağıda listeleniyor. Premium hepsini takvimde gösterir.';

  @override
  String get lockedYearBody => 'Premium tüm yılını piksel piksel gösterir.';

  @override
  String get unlock => 'Kilidi aç';

  @override
  String get dayEmpty => 'Bu gün için kayıt yok.';

  @override
  String checkIns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kayıt',
    );
    return '$_temp0';
  }

  @override
  String get addForDay => 'Kayıt ekle';

  @override
  String get insightsTitle => 'Analiz';

  @override
  String get rangeMonth => '30 gün';

  @override
  String get rangeQuarter => '90 gün';

  @override
  String get rangeYear => 'Yıl';

  @override
  String get statStreak => 'Güncel seri';

  @override
  String get statBestStreak => 'En uzun seri';

  @override
  String get statCheckIns => 'Kayıt';

  @override
  String get statAverage => 'Ortalama ruh hâli';

  @override
  String get trendTitle => 'Zaman içinde ruh hâlin';

  @override
  String get weekdayTitle => 'Günlere göre';

  @override
  String get distributionTitle => 'Ruh hâli dağılımı';

  @override
  String get liftsTitle => 'Seni ne iyi hissettiriyor?';

  @override
  String get liftsSubtitle =>
      'Her etkinlik varken ve yokken ortalama ruh hâlin';

  @override
  String get liftsEmpty =>
      'Örüntüleri görmek için birkaç kayda daha etkinlik ekle.';

  @override
  String get lowsTitle => 'Zor günlerde sık görülenler';

  @override
  String get liftsLockedTitle => 'Seni neyin iyi hissettirdiğini keşfet';

  @override
  String get liftsLockedBody =>
      'Hangi etkinliklerin iyi günlerine eşlik ettiğini gör.';

  @override
  String withVsWithout(String withValue, String withoutValue) {
    return '$withValue varken · $withoutValue yokken';
  }

  @override
  String get emptyInsightsTitle => 'Henüz kayıt yok';

  @override
  String get emptyInsightsBody =>
      'Birkaç gün kayıt tut, örüntülerin burada görünsün.';

  @override
  String get disclaimer =>
      'Hal kişisel bir günlüktür; tıbbi bir araç ya da ruh sağlığı aracı değildir. Zor zamanlar geçiriyorsan lütfen güvendiğin biriyle ya da bir sağlık uzmanıyla konuş.';

  @override
  String get journalSection => 'Günlük';

  @override
  String get reminder => 'Günlük hatırlatıcı';

  @override
  String reminderSub(String time) {
    return 'Nazik bir hatırlatma: $time';
  }

  @override
  String get reminderTime => 'Hatırlatma saati';

  @override
  String get reminderBlocked => 'Bu uygulamanın bildirimleri kapalı';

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
  String get notMedicalTitle => 'Tıbbi bir araç değildir';

  @override
  String get notMedicalBody =>
      'Zor zamanlar geçiriyorsan lütfen güvendiğin biriyle ya da bir uzmanla konuş.';

  @override
  String get reminderTitle => 'Nasıl hissediyorsun? 🌤️';

  @override
  String get reminderBody1 => 'Kendine on saniye ayır, nasıl olduğunu kaydet.';

  @override
  String get reminderBody2 => 'Kısa bir kayıt serini sürdürür.';

  @override
  String get reminderBody3 => 'Günün nasıl geçti? Günlüğüne ekle.';

  @override
  String get onboarding1Title => 'Nasıl hissettiğini fark et';

  @override
  String get onboarding1Body =>
      'Tek dokunuşla kaydet. İstersen ne yaptığını ve bir not ekle.';

  @override
  String get onboarding2Title => 'Örüntülerini gör';

  @override
  String get onboarding2Body =>
      'Renkli günlerin, haftalık grafikler ve seni neyin iyi hissettirdiği.';

  @override
  String get onboarding3Title => 'Gizlilik öncelikli';

  @override
  String get onboarding3Body =>
      'Günlüğün cihazında kalır. Nazik bir günlük hatırlatıcı devam etmene yardım eder.';

  @override
  String get paywallF1 => 'Tüm geçmişin renkli + piksel piksel yılın';

  @override
  String get paywallF2 => 'Seni ne iyi hissettiriyor?';

  @override
  String get paywallF3 => '90 günlük ve yıllık eğilimler';

  @override
  String get paywallF4 => 'Sınırsız özel etkinlik';

  @override
  String get paywallF5 => 'Reklamsız';
}
