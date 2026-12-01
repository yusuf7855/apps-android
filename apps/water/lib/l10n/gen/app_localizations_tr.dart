// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Damla';

  @override
  String get navToday => 'Bugün';

  @override
  String get navHistory => 'Geçmiş';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get headline => 'Su içmeyi unutma';

  @override
  String ofGoal(String goal) {
    return 'hedef $goal';
  }

  @override
  String remaining(String amount) {
    return '$amount kaldı';
  }

  @override
  String get goalReached => 'Hedefe ulaştın! 🎉';

  @override
  String get goalReachedToast =>
      'Günlük hedefe ulaştın! Vücudun sana teşekkür ediyor 💧';

  @override
  String get quickAdd => 'Hızlı ekle';

  @override
  String get custom => 'Özel';

  @override
  String get todayLog => 'Bugünkü kayıtlar';

  @override
  String get emptyLog =>
      'Bugün henüz bir şey kaydetmedin. Bir bardak suyla başla!';

  @override
  String get entryDeleted => 'Kayıt silindi';

  @override
  String get undo => 'Geri al';

  @override
  String addAmount(String amount) {
    return '$amount ekle';
  }

  @override
  String get drink => 'İçecek';

  @override
  String get drinkWater => 'Su';

  @override
  String get drinkTea => 'Çay';

  @override
  String get drinkCoffee => 'Kahve';

  @override
  String get drinkJuice => 'Meyve suyu';

  @override
  String get drinkMilk => 'Süt';

  @override
  String get drinkSparkling => 'Maden suyu';

  @override
  String get lockedDrink => 'Premium içecek';

  @override
  String get unlockDrinks => 'Reklam izle: 24 saat tüm içecekler';

  @override
  String get drinksUnlocked => 'Tüm içecekler 24 saatliğine açıldı!';

  @override
  String get cupSizeTitle => 'Bardak boyutu';

  @override
  String get cupSizeHint =>
      'Bu hızlı ekleme düğmesinin ne kadar ekleyeceğini seç.';

  @override
  String get cupSizesReset => 'Varsayılan boyutlara dön';

  @override
  String get editEntry => 'Kaydı düzenle';

  @override
  String get entryTime => 'Saat';

  @override
  String get entryUpdated => 'Kayıt güncellendi';

  @override
  String get historyTitle => 'Geçmiş';

  @override
  String get lastSevenDays => 'Son 7 gün';

  @override
  String get average => 'Günlük ortalama';

  @override
  String get goalDays => 'Hedefe ulaşılan gün (30 gün)';

  @override
  String get streak => 'Hedef serisi';

  @override
  String get bestDay => 'En iyi gün';

  @override
  String get trendTitle => '30 günlük gidişat';

  @override
  String get unlockStats => 'Tüm geçmişi Premium ile aç';

  @override
  String days(int count) {
    return '$count gün';
  }

  @override
  String get hydrationSection => 'Su takibi';

  @override
  String get dailyGoal => 'Günlük hedef';

  @override
  String get unit => 'Birim';

  @override
  String get reminders => 'Hatırlatıcılar';

  @override
  String remindersSub(int hours, String start, String end) {
    return '$start–$end arası $hours saatte bir';
  }

  @override
  String get interval => 'Aralık';

  @override
  String everyHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saatte bir',
      one: 'Saatte bir',
    );
    return '$_temp0';
  }

  @override
  String get startTime => 'Başlangıç';

  @override
  String get endTime => 'Bitiş';

  @override
  String get goalCalcTitle => 'Hedefini kişiselleştir';

  @override
  String get goalCalcBody =>
      'Kilonu söyle, sana sağlıklı bir günlük hedef önerelim.';

  @override
  String get weight => 'Kilo';

  @override
  String get active => 'Düzenli egzersiz yapıyorum';

  @override
  String suggested(String amount) {
    return 'Önerilen: $amount';
  }

  @override
  String get useGoal => 'Bu hedefi kullan';

  @override
  String get setGoal => 'Hedef belirle';

  @override
  String get reminderTitle => 'Damla 💧';

  @override
  String get reminder1 => 'Bir bardak su zamanı.';

  @override
  String get reminder2 => 'Vücudun sana teşekkür edecek. Birkaç yudum al!';

  @override
  String get reminder3 => 'Zinde kal: su odaklanmana yardım eder.';

  @override
  String reminderRemaining(String amount) {
    return 'Bugünkü hedefe $amount kaldı.';
  }

  @override
  String get onboarding1Title => 'Daha çok iç, daha iyi hisset';

  @override
  String get onboarding1Body =>
      'Yeterli su enerjini, odağını ve ruh halini yükseltir. Damla bunu zahmetsiz kılar.';

  @override
  String get onboarding2Title => 'Tek dokunuşla kaydet';

  @override
  String get onboarding2Body =>
      'Her zamanki bardağını veya şişeni hızlıca ekle, dalganın yükselişini izle.';

  @override
  String get onboarding3Title => 'Nazik hatırlatıcılar';

  @override
  String get onboarding3Body =>
      'Gün içinde dostça hatırlatmalar al; hedefe ulaştıktan sonra asla.';

  @override
  String get paywallF1 => 'Tüm içecek türleri';

  @override
  String get paywallF2 => 'Reklamsız';

  @override
  String get paywallF3 => 'Tüm geçmiş ve trendler';

  @override
  String get paywallF4 => 'Bağımsız bir geliştiriciyi destekle';

  @override
  String get quickAddHint => 'Boyutunu değiştirmek için bardağa uzun bas';

  @override
  String get paywallF5 => 'Kendi bardak boyutların';

  @override
  String get reminderBlocked => 'Bu uygulamanın bildirimleri engelli';

  @override
  String get reminderNeedsPermission =>
      'Hatırlatıcılar için bildirim izni gerekiyor. Telefon sorduğunda izin ver.';

  @override
  String get notificationsOffTitle => 'Bildirimler kapalı';

  @override
  String notificationsOffAndroid(String app) {
    return 'Telefonun artık sormayacak. Hatırlatıcılar için Ayarlar › Uygulamalar › $app › Bildirimler\'den bildirimlere izin ver.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Telefonun artık sormayacak. Hatırlatıcılar için Ayarlar › $app › Bildirimler\'den bildirimlere izin ver.';
  }

  @override
  String get reminderWindowInvalid => 'Başlangıç saati bitişten önce olmalı.';

  @override
  String get entryTimeFuture => 'Bu saat henüz gelmedi.';
}
