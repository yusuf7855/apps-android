// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Pencere';

  @override
  String get navTimer => 'Sayaç';

  @override
  String get navHistory => 'Geçmiş';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get titleFasting => 'Oruçtasın';

  @override
  String get titleEating => 'Yeme penceresi';

  @override
  String get titleReady => 'Oruca hazır mısın?';

  @override
  String get changePlan => 'Planı değiştir';

  @override
  String get elapsed => 'Geçen süre';

  @override
  String get eatingWindow => 'Yeme penceresi';

  @override
  String get yourPlan => 'Planın';

  @override
  String get timeToFast => 'Oruç zamanı';

  @override
  String get readyWhenYouAre => 'Hazır olduğunda başla';

  @override
  String nextFastAt(String time) {
    return 'Sonraki oruç: $time';
  }

  @override
  String percentOfGoal(String percent) {
    return '$percent tamamlandı';
  }

  @override
  String get goalReached => 'Hedefe ulaştın! 🎉';

  @override
  String get started => 'Başladı';

  @override
  String get goal => 'Hedef';

  @override
  String get left => 'Kalan';

  @override
  String get extra => 'Fazladan';

  @override
  String get plan => 'Plan';

  @override
  String get eating => 'Yeme';

  @override
  String get streak => 'Seri';

  @override
  String get startFast => 'Oruca başla';

  @override
  String get endFast => 'Orucu bitir';

  @override
  String get editStart => 'Başlangıç saatini düzenle';

  @override
  String fastStartedToast(String time) {
    return 'Oruç başladı. Hedef: $time';
  }

  @override
  String fastCompleteToast(String duration) {
    return 'Oruç tamamlandı: $duration. Harikasın! 🎉';
  }

  @override
  String fastEndedToast(String duration) {
    return 'Oruç bitti: $duration';
  }

  @override
  String goalReachedToast(String goal) {
    return '$goal hedefine ulaştın! 🎉';
  }

  @override
  String get endEarlyTitle => 'Orucu erken mi bitireceksin?';

  @override
  String endEarlyBody(String elapsed, String goal) {
    return 'Hedefin $goal, şu ana kadar $elapsed oruç tuttun. Tamamlanmamış olarak kaydedilecek.';
  }

  @override
  String get stagesTitle => 'Oruç evreleri';

  @override
  String stageRange(int from, int to) {
    return '$from–$to sa';
  }

  @override
  String stageFrom(int from) {
    return '$from+ sa';
  }

  @override
  String get stageNow => 'Şimdi';

  @override
  String get stageDigestingTitle => 'Sindirim';

  @override
  String get stageDigestingBody => 'Vücudun hâlâ son öğününle meşgul.';

  @override
  String get stageSettlingTitle => 'Alışma';

  @override
  String get stageSettlingBody =>
      'Sindirim yavaşlar. Açlık dalga dalga gelebilir; su, çay ya da sade kahve yardımcı olabilir.';

  @override
  String get stageFastingTitle => 'Oruç';

  @override
  String get stageFastingBody =>
      'Birçok kişi bu saatlerde açlığın hafiflediğini fark eder. Su içmeyi unutma.';

  @override
  String get stageDeepTitle => 'Derin oruç';

  @override
  String get stageDeepBody => 'Klasik 16 saatlik eşiği geçtin. Vücudunu dinle.';

  @override
  String get stageExtendedTitle => 'Uzun oruç';

  @override
  String get stageExtendedBody =>
      'Uzun oruçlar herkese uygun değildir. Kendini iyi hissetmezsen bırak.';

  @override
  String get disclaimer =>
      'Yalnızca bilgilendirme amaçlıdır, tıbbi tavsiye değildir. Hamileysen veya emziriyorsan, diyabet ya da başka bir sağlık sorunun varsa, ilaç kullanıyorsan veya yeme bozukluğu geçmişin varsa oruç tutmadan önce doktoruna danış.';

  @override
  String get choosePlan => 'Planını seç';

  @override
  String get planGentle => 'Yumuşak başlangıç';

  @override
  String get planEasy => 'Kolay';

  @override
  String get planPopular => 'En popüler';

  @override
  String get planIntermediate => 'Orta seviye';

  @override
  String get planAdvanced => 'İleri seviye';

  @override
  String get planOmad => 'Günde tek öğün';

  @override
  String get planCustom => 'Özel';

  @override
  String get planCustomDesc => 'Kendi saatlerin';

  @override
  String get customPlanTitle => 'Özel plan';

  @override
  String get usePlan => 'Bu planı kullan';

  @override
  String planChangedToast(String plan) {
    return 'Plan $plan olarak değiştirildi';
  }

  @override
  String fastHoursLabel(int hours) {
    return '$hours sa oruç';
  }

  @override
  String eatHoursLabel(int hours) {
    return '$hours sa yeme';
  }

  @override
  String get editStartTitle => 'Başlangıç saatini düzenle';

  @override
  String get editFastTitle => 'Orucu düzenle';

  @override
  String get start => 'Başlangıç';

  @override
  String get end => 'Bitiş';

  @override
  String durationOfGoal(String duration, String goal) {
    return '$duration / $goal';
  }

  @override
  String get completed => 'Tamamlandı';

  @override
  String get notCompleted => 'Tamamlanmadı';

  @override
  String get errorEndBeforeStart => 'Bitiş, başlangıçtan sonra olmalı.';

  @override
  String get errorFuture => 'Gelecekte bir saat seçilemez.';

  @override
  String get errorOverlap => 'Başka bir oruçla çakışıyor.';

  @override
  String get deleteFast => 'Orucu sil';

  @override
  String get discardFast => 'Bu orucu iptal et';

  @override
  String get deleteFastTitle => 'Bu oruç silinsin mi?';

  @override
  String get deleteFastBody => 'Geçmişinden kaldırılacak.';

  @override
  String get discardFastBody => 'Sayaç durur ve bu oruç kaydedilmez.';

  @override
  String get fastDeleted => 'Oruç silindi';

  @override
  String get fastUpdated => 'Oruç güncellendi';

  @override
  String get undo => 'Geri al';

  @override
  String get historyTitle => 'Geçmiş';

  @override
  String get rangeWeek => '7 gün';

  @override
  String get rangeMonth => '30 gün';

  @override
  String get rangeQuarter => '90 gün';

  @override
  String get rangeAll => 'Tümü';

  @override
  String get statStreak => 'Güncel seri';

  @override
  String get statLongest => 'En uzun oruç';

  @override
  String get statAverage => 'Ortalama oruç';

  @override
  String get statSuccess => 'Ulaşılan hedef';

  @override
  String get lastSevenDays => 'Son 7 gün';

  @override
  String get lastThirtyDays => 'Son 30 gün';

  @override
  String get fastsTitle => 'Oruçların';

  @override
  String get emptyHistoryTitle => 'Henüz oruç yok';

  @override
  String get emptyHistoryBody => 'İlk orucunu bitirdiğinde burada görünecek.';

  @override
  String days(int count) {
    return '$count gün';
  }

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
  String hoursValue(String hours) {
    return '$hours sa';
  }

  @override
  String get fastingSection => 'Oruç';

  @override
  String get notifyComplete => 'Hedef bildirimi';

  @override
  String get notifyCompleteSub => 'Hedefine ulaştığında';

  @override
  String get notifyHalfway => 'Yarı yol hatırlatması';

  @override
  String get notifyHalfwaySub => 'Orucun ortasında küçük bir motivasyon';

  @override
  String get notifyStart => 'Oruç zamanı hatırlatıcısı';

  @override
  String get notifyStartSub => 'Yeme pencerin kapandığında';

  @override
  String get notifCompleteTitle => 'Oruç tamamlandı 🎉';

  @override
  String notifCompleteBody(String goal) {
    return '$goal hedefine ulaştın. Hazır olduğunda orucunu bitirebilirsin.';
  }

  @override
  String get notifHalfwayTitle => 'Yarı yoldasın 💪';

  @override
  String notifHalfwayBody(String done, String left) {
    return '$done geride kaldı, $left kaldı. Başaracaksın.';
  }

  @override
  String get notifStartTitle => 'Oruca başlama zamanı';

  @override
  String notifStartBody(String plan) {
    return '$plan planındaki yeme pencerin kapandı. Sayacı başlatmak için dokun.';
  }

  @override
  String get onboarding1Title => 'Oruç artık çok kolay';

  @override
  String get onboarding1Body =>
      'Tek dokunuşla orucunu başlat, ilerleme halkasının dolmasını izle.';

  @override
  String get onboarding2Title => 'Pencereni bul';

  @override
  String get onboarding2Body =>
      '13:11, 16:8, 18:6 ya da günde tek öğün. Planını istediğin zaman değiştir.';

  @override
  String get onboarding3Title => 'Nazik hatırlatıcılar';

  @override
  String get onboarding3Body =>
      'Orucun tamamlandığında haber veririz. Verilerin cihazında kalır.';

  @override
  String get paywallF1 => 'Tüm planlar: 18:6, 20:4 ve tek öğün';

  @override
  String get paywallF2 => 'Özel oruç süreleri';

  @override
  String get paywallF3 => 'Tüm geçmiş ve istatistikler';

  @override
  String get paywallF4 => 'Reklamsız';

  @override
  String get reminderBlocked => 'Bu uygulamanın bildirimleri engelli';

  @override
  String get reminderNeedsPermission =>
      'Oruç bildirimleri için bildirim izni gerekiyor. Telefon sorduğunda izin ver.';

  @override
  String get notificationsOffTitle => 'Bildirimler kapalı';

  @override
  String notificationsOffAndroid(String app) {
    return 'Telefonun artık sormayacak. Oruç bildirimleri için Ayarlar › Uygulamalar › $app › Bildirimler\'den bildirimlere izin ver.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Telefonun artık sormayacak. Oruç bildirimleri için Ayarlar › $app › Bildirimler\'den bildirimlere izin ver.';
  }

  @override
  String fastStartedNoAlerts(String time) {
    return 'Oruç başladı. Bildirimler kapalı, hedef saatinde ($time) uyarı gelmeyecek.';
  }
}
