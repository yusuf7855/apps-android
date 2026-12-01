// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Uyku';

  @override
  String get navTonight => 'Bu gece';

  @override
  String get navHistory => 'Geçmiş';

  @override
  String get navInsights => 'Analiz';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get greetingMorning => 'Günaydın';

  @override
  String get greetingAfternoon => 'İyi günler';

  @override
  String get greetingEvening => 'İyi akşamlar';

  @override
  String get greetingNight => 'Merhaba gece kuşu';

  @override
  String get titleAsleep => 'İyi uykular';

  @override
  String hoursShort(int hours) {
    return '$hours sa';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes dk';
  }

  @override
  String durationHm(int hours, int minutes) {
    return '$hours sa $minutes dk';
  }

  @override
  String hoursValue(String value) {
    return '$value sa';
  }

  @override
  String nights(int count) {
    return '$count gece';
  }

  @override
  String get qualityTerrible => 'Berbat';

  @override
  String get qualityPoor => 'Kötü';

  @override
  String get qualityOkay => 'İdare eder';

  @override
  String get qualityGood => 'İyi';

  @override
  String get qualityGreat => 'Harika';

  @override
  String get tagCaffeine => 'Geç kafein';

  @override
  String get tagScreen => 'Yatakta ekran';

  @override
  String get tagExercise => 'Egzersiz';

  @override
  String get tagAlcohol => 'Alkol';

  @override
  String get tagStress => 'Stres';

  @override
  String get tagNap => 'Gündüz uykusu';

  @override
  String get tagNoise => 'Gürültü';

  @override
  String get targetBedtime => 'Hedef yatış saati';

  @override
  String get targetWake => 'Hedef kalkış saati';

  @override
  String bedtimeIn(String duration) {
    return 'Yatma saatine $duration';
  }

  @override
  String get bedtimeNow => 'Yatma vakti 🌙';

  @override
  String get pastBedtime => 'Yatma saatin geçti. Gevşeme vakti 🌙';

  @override
  String get goingToBed => 'Yatıyorum';

  @override
  String get logPastNight => 'Geçmiş bir gece ekle';

  @override
  String get sleepWellToast => 'İyi uykular 🌙 Sabah “Uyandım”a dokun.';

  @override
  String asleepSince(String time) {
    return 'Uykudasın · yatış $time';
  }

  @override
  String percentOfGoal(String percent) {
    return 'Hedefin $percent kadarı tamam';
  }

  @override
  String get wentToBed => 'Yattın';

  @override
  String get goalWakeUp => 'Hedef dolar';

  @override
  String get wokeUp => 'Uyandım';

  @override
  String get tooShortTitle => 'Çok kısa sürdü';

  @override
  String tooShortBody(int minutes) {
    return 'Yatalı $minutes dakika olmadı. Bu gece silinsin mi?';
  }

  @override
  String get forgotWakeTitle => 'Ne zaman uyandın?';

  @override
  String get goodMorning => 'Günaydın! Uyuduğun süre';

  @override
  String get goalReached => 'Hedefe ulaştın';

  @override
  String underGoal(String duration) {
    return 'Hedefin $duration altında';
  }

  @override
  String get howDidYouSleep => 'Nasıl uyudun?';

  @override
  String get tagsQuestion => 'Etkisi olmuş olabilecek bir şey var mı?';

  @override
  String get tagsTitle => 'Etiketler';

  @override
  String get noteHint => 'Not ekle…';

  @override
  String get notePrivate => 'Gizli: uyku günlüğün bu cihazda kalır';

  @override
  String get done => 'Tamam';

  @override
  String goalStreakToast(int nights) {
    return 'Üst üste $nights gece hedefte! 🎉';
  }

  @override
  String get lastNight => 'Dün gece';

  @override
  String get thisWeek => 'Bu hafta';

  @override
  String goalLine(String duration) {
    return 'Hedefin: gecede $duration';
  }

  @override
  String get logLastNight => 'Dün geceyi ekle';

  @override
  String get logLastNightBody => 'Dokunmayı mı unuttun? Birkaç saniyede ekle.';

  @override
  String get streakTooltip => 'Üst üste kaydedilen geceler';

  @override
  String get newNightTitle => 'Gece ekle';

  @override
  String get editNightTitle => 'Geceyi düzenle';

  @override
  String get editBedtimeTitle => 'Ne zaman yattın?';

  @override
  String get wokeUpOn => 'Uyandığın gün';

  @override
  String get previousDay => 'Önceki gün';

  @override
  String get nextDay => 'Sonraki gün';

  @override
  String get bedtime => 'Yatış';

  @override
  String get wakeUp => 'Kalkış';

  @override
  String asleepFor(String duration) {
    return '$duration uykuda';
  }

  @override
  String get errorFuture => 'Gece gelecekte olamaz.';

  @override
  String errorTooShort(int minutes) {
    return 'Bir gece en az $minutes dakika olmalı.';
  }

  @override
  String errorTooLong(int hours) {
    return 'Bu $hours saatten uzun. Saatleri kontrol et.';
  }

  @override
  String get errorOverlap => 'Başka bir geceyle çakışıyor.';

  @override
  String get deleteNight => 'Geceyi sil';

  @override
  String get discardChangesTitle => 'Değişikliklerden vazgeçilsin mi?';

  @override
  String get discardBody => 'Girdiklerin kaydedilmeyecek.';

  @override
  String get discard => 'Vazgeç';

  @override
  String get keepEditing => 'Düzenlemeye devam et';

  @override
  String get discardNewNightTitle => 'Bu geceden vazgeçilsin mi?';

  @override
  String get deleteNightTitle => 'Bu gece silinsin mi?';

  @override
  String get deleteNightBody => 'Saatleri, puanı, etiketleri ve notu silinir.';

  @override
  String get discardNight => 'Geceyi sil';

  @override
  String get nightSaved => 'Gece kaydedildi';

  @override
  String get nightUpdated => 'Gece güncellendi';

  @override
  String get nightDeleted => 'Gece silindi';

  @override
  String get nightDiscarded => 'Gece silindi';

  @override
  String get undo => 'Geri al';

  @override
  String get historyTitle => 'Geçmiş';

  @override
  String get logNight => 'Gece ekle';

  @override
  String get nightsTitle => 'Geceler';

  @override
  String weekSummary(String average, int met, int days) {
    return 'Ortalama $average · hedefte $met/$days gece';
  }

  @override
  String get emptyHistoryTitle => 'Henüz gece yok';

  @override
  String get emptyHistoryBody =>
      'Bu gece “Yatıyorum”a dokun ya da geçmiş bir gece ekle.';

  @override
  String get insightsTitle => 'Analiz';

  @override
  String get rangeWeek => '7 gün';

  @override
  String get rangeMonth => '30 gün';

  @override
  String get rangeQuarter => '90 gün';

  @override
  String get statAverage => 'Ortalama uyku';

  @override
  String get statQuality => 'Ortalama kalite';

  @override
  String get statConsistency => 'Yatış düzeni';

  @override
  String get statDebt => 'Uyku borcu';

  @override
  String get statStreak => 'Üst üste kayıt';

  @override
  String get statGoalMet => 'Hedefteki geceler';

  @override
  String plusMinusMinutes(int minutes) {
    return '± $minutes dk';
  }

  @override
  String get durationTitle => 'Gece başına uyku';

  @override
  String get windowTitle => 'Yatış ve kalkış';

  @override
  String usuallyBedWake(String bedtime, String wake) {
    return 'Genelde $bedtime → $wake';
  }

  @override
  String get affectsTitle => 'Uykunu ne etkiliyor?';

  @override
  String affectsSubtitle(int days) {
    return 'Her etiket varken ve yokken gecelerin (son $days gün)';
  }

  @override
  String get affectsEmpty =>
      'Örüntüleri görmek için birkaç geceye daha etiket ekle.';

  @override
  String get affectsWorse => 'Şunlarla daha kötü geceler';

  @override
  String get affectsBetter => 'Şunlarla daha iyi geceler';

  @override
  String get affectsLockedTitle => 'Uykunu neyin etkilediğini gör';

  @override
  String get affectsLockedBody =>
      'Hangi alışkanlıkların en iyi ve en kötü gecelerine eşlik ettiğini öğren.';

  @override
  String qualityWithWithout(String withValue, String withoutValue) {
    return 'Kalite: varken $withValue · yokken $withoutValue';
  }

  @override
  String durationWithWithout(String withValue, String withoutValue) {
    return 'Varken $withValue · yokken $withoutValue';
  }

  @override
  String get unlock => 'Kilidi aç';

  @override
  String get emptyInsightsTitle => 'Henüz gece yok';

  @override
  String get emptyInsightsBody =>
      'Birkaç gece kaydet, örüntülerin burada görünsün.';

  @override
  String get disclaimer =>
      'Uyku bir uyku günlüğüdür, tıbbi bir cihaz değildir; teşhis veya tedavi sunmaz. Uykun seni endişelendiriyorsa lütfen bir doktora danış.';

  @override
  String get sleepSection => 'Uyku';

  @override
  String get sleepGoal => 'Uyku hedefi';

  @override
  String get sleepGoalSub => 'Her gece ne kadar uyumak istiyorsun';

  @override
  String get goalHint => 'Çoğu yetişkin 7–9 saatle kendini en iyi hisseder.';

  @override
  String get less => 'Azalt';

  @override
  String get more => 'Artır';

  @override
  String get bedtimeReminder => 'Yatma hatırlatıcısı';

  @override
  String bedtimeReminderSub(int minutes, String time) {
    return 'Yatmadan $minutes dk önce ($time)';
  }

  @override
  String bedtimeReminderAtSub(String time) {
    return 'Yatma saatinde ($time)';
  }

  @override
  String get reminderLead => 'Ne zaman hatırlatılsın';

  @override
  String leadMinutes(int minutes) {
    return '$minutes dk';
  }

  @override
  String get atBedtime => 'Yatma saatinde';

  @override
  String leadBefore(int minutes) {
    return '$minutes dk önce';
  }

  @override
  String get morningNudge => 'Sabah hatırlatması';

  @override
  String morningNudgeSub(String time) {
    return 'Saat $time, dün gece kaydedilmediyse';
  }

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
  String get notMedicalTitle => 'Tıbbi bir cihaz değildir';

  @override
  String get notMedicalBody =>
      'Uyku bir günlüktür. Uykun seni endişelendiriyorsa lütfen bir doktora danış.';

  @override
  String bedtimeTitle(int minutes) {
    return 'Yatma saatine $minutes dk 🌙';
  }

  @override
  String get bedtimeNowTitle => 'Yatma vakti 🌙';

  @override
  String bedtimeAt(String time) {
    return 'Yatma saati: $time.';
  }

  @override
  String get bedtimeBody1 => 'Gevşeme ve telefonu bırakma vakti.';

  @override
  String get bedtimeBody2 => 'Işıkları kıs, rahatına bak.';

  @override
  String get bedtimeBody3 => 'Sakin bir akşam, daha iyi bir gece demek.';

  @override
  String get morningTitle => 'Günaydın ☀️';

  @override
  String get morningBody1 => 'Nasıl uyudun? Dün geceyi birkaç saniyede kaydet.';

  @override
  String get morningBody2 => 'Dün geceyi uyku günlüğüne eklemek için dokun.';

  @override
  String get onboarding1Title => 'Uykunu iki dokunuşla takip et';

  @override
  String get onboarding1Body =>
      'Gece “Yatıyorum”, sabah “Uyandım”. Geceni puanla ve etkisi olanları ekle.';

  @override
  String get onboarding2Title => 'Örüntülerini gör';

  @override
  String get onboarding2Body =>
      'Haftalık grafikler, hedefin, yatış düzenin, uyku borcun ve gecelerini ne etkiliyor.';

  @override
  String get onboarding3Title => 'Nazik bir yatma hatırlatıcısı';

  @override
  String get onboarding3Body =>
      'Yatmadan önce gevşemen için bir hatırlatma. Uyku günlüğün cihazında kalır.';

  @override
  String get paywallF1 => 'Uykunu ne etkiliyor?';

  @override
  String get paywallF2 => '30 ve 90 günlük analiz';

  @override
  String get paywallF3 => 'Aylar boyunca yatış eğilimleri';

  @override
  String get paywallF4 => 'Reklamsız';
}
