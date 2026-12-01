// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Odak';

  @override
  String get navTimer => 'Sayaç';

  @override
  String get navHistory => 'Geçmiş';

  @override
  String get navStats => 'İstatistik';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get phaseFocus => 'Odak';

  @override
  String get phaseShortBreak => 'Kısa mola';

  @override
  String get phaseLongBreak => 'Uzun mola';

  @override
  String get titleReady => 'Odaklanmaya hazır mısın?';

  @override
  String get titleFocusing => 'Tam odaktasın';

  @override
  String get titleOnBreak => 'Mola zamanı';

  @override
  String get titleBreakNext => 'Biraz mola ver';

  @override
  String get titlePaused => 'Duraklatıldı';

  @override
  String get startFocus => 'Odaklanmaya başla';

  @override
  String get startBreak => 'Molayı başlat';

  @override
  String get pause => 'Duraklat';

  @override
  String get resume => 'Devam et';

  @override
  String get skip => 'Atla';

  @override
  String get stop => 'Bitir';

  @override
  String get skipBreak => 'Molayı atla';

  @override
  String get pausedLabel => 'Duraklatıldı';

  @override
  String endsAt(String time) {
    return 'Bitiş $time';
  }

  @override
  String sessionOfSet(int number, int total) {
    return '$total oturumdan $number.';
  }

  @override
  String setProgress(int done, int total) {
    return '$total oturumdan $done tamam';
  }

  @override
  String get setDone => 'Set tamam 🎉';

  @override
  String get shortBreakHint => 'Kalk, esne, pencereden dışarı bak.';

  @override
  String get longBreakHint => 'Set tamam. Güzelce dinlen, hak ettin.';

  @override
  String get stopTitle => 'Oturum bitirilsin mi?';

  @override
  String get skipTitle => 'Molaya geçilsin mi?';

  @override
  String endEarlyBody(String time) {
    return 'Odaklandığın $time erken bitirilmiş olarak kaydedilecek.';
  }

  @override
  String get endEarlyNothingBody =>
      'Henüz bir dakika olmadı, bir şey kaydedilmeyecek.';

  @override
  String savedPartial(String time) {
    return '$time odak kaydedildi';
  }

  @override
  String get focusDoneToast => 'Oturum tamam ✓ Mola zamanı.';

  @override
  String focusDoneBreakToast(int minutes) {
    return 'Oturum tamam ✓ $minutes dakikalık molan başladı.';
  }

  @override
  String get breakOverToast => 'Mola bitti. Sıradakine hazır mısın?';

  @override
  String get backToFocusToast => 'Yeniden odağa 💪';

  @override
  String get goalReachedToast => 'Günlük hedefe ulaştın! 🎉';

  @override
  String get awayTitle => 'Sen yokken';

  @override
  String awayFocusDone(String time, String length) {
    return 'Odak oturumu bitti · $time ($length)';
  }

  @override
  String awayBreakDone(String phase, String time) {
    return '$phase bitti · $time';
  }

  @override
  String get today => 'Bugün';

  @override
  String get yesterday => 'Dün';

  @override
  String goalProgress(int done, int goal) {
    return '$goal oturumdan $done';
  }

  @override
  String toGoal(int count) {
    return 'Hedefe $count oturum kaldı';
  }

  @override
  String get goalReachedLine => 'Günlük hedef tamam 🎉';

  @override
  String get focused => 'odak';

  @override
  String focusedTime(String time) {
    return '$time odak';
  }

  @override
  String get streakTooltip => 'Hedefe ulaşılan art arda günler';

  @override
  String days(int count) {
    return '$count gün';
  }

  @override
  String sessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oturum',
      zero: 'Oturum yok',
    );
    return '$_temp0';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes dk';
  }

  @override
  String hoursShort(int hours) {
    return '$hours sa';
  }

  @override
  String durationHm(int hours, int minutes) {
    return '$hours sa $minutes dk';
  }

  @override
  String get whatAreYouWorkingOn => 'Ne üzerinde çalışıyorsun?';

  @override
  String get noLabel => 'Etiketsiz';

  @override
  String get addLabel => 'Etiket ekle';

  @override
  String get labelWork => 'İş';

  @override
  String get labelStudy => 'Ders';

  @override
  String get labelReading => 'Okuma';

  @override
  String get labelWriting => 'Yazı';

  @override
  String get labelCode => 'Kod';

  @override
  String get labelCreative => 'Yaratıcı iş';

  @override
  String get newLabel => 'Yeni';

  @override
  String get newLabelTitle => 'Yeni etiket';

  @override
  String get labelNameHint => 'ör. Tez, İngilizce, Gitar';

  @override
  String get createLabel => 'Etiketi oluştur';

  @override
  String labelCreated(String name) {
    return '“$name” etiketi eklendi';
  }

  @override
  String get manageLabels => 'Etiketler';

  @override
  String labelsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hazır etiketler + $count tane senin',
      zero: 'Hazır etiketler, kendininkini ekle',
    );
    return '$_temp0';
  }

  @override
  String get yourLabels => 'Senin etiketlerin';

  @override
  String get builtInLabels => 'Hazır';

  @override
  String get noCustomLabels => 'Henüz bir şey eklemedin.';

  @override
  String freeLabelsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count özel etiket daha ücretsiz',
      zero: 'Ücretsiz özel etiket hakkın bitti. Premium ile sınırsız.',
    );
    return '$_temp0';
  }

  @override
  String deleteLabelTitle(String name) {
    return '“$name” silinsin mi?';
  }

  @override
  String get deleteLabelBody =>
      'Oturumları süresini korur ve etiketsiz görünür.';

  @override
  String get labelDeleted => 'Etiket silindi';

  @override
  String get undo => 'Geri al';

  @override
  String get historyTitle => 'Geçmiş';

  @override
  String get addSession => 'Oturum ekle';

  @override
  String get emptyHistoryTitle => 'Henüz oturum yok';

  @override
  String get emptyHistoryBody =>
      'Bitirdiğin odak oturumları burada görünür. Telefondan uzakta mı odaklandın? Elle ekleyebilirsin.';

  @override
  String get partial => 'Erken bitti';

  @override
  String get manualTag => 'Eklendi';

  @override
  String get editSessionTitle => 'Oturumu düzenle';

  @override
  String get newSessionTitle => 'Oturum ekle';

  @override
  String get newSessionHint => 'Telefondan uzakta mı odaklandın? Buraya ekle.';

  @override
  String get startedAt => 'Başlangıç';

  @override
  String get lengthLabel => 'Süre';

  @override
  String get less => 'Azalt';

  @override
  String get more => 'Artır';

  @override
  String get previousDay => 'Önceki gün';

  @override
  String get nextDay => 'Sonraki gün';

  @override
  String get sessionUpdated => 'Oturum güncellendi';

  @override
  String get sessionAdded => 'Oturum eklendi';

  @override
  String get sessionDeleted => 'Oturum silindi';

  @override
  String get deleteSession => 'Oturumu sil';

  @override
  String get deleteSessionTitle => 'Bu oturum silinsin mi?';

  @override
  String get deleteSessionBody => 'Odak süresi istatistiklerinden çıkarılacak.';

  @override
  String get errorFuture => 'Bu zaman henüz gelmedi.';

  @override
  String errorTooShort(int minutes) {
    return 'Bir oturum en az $minutes dakika olmalı.';
  }

  @override
  String errorTooLong(int hours) {
    return 'Bir oturum en fazla $hours saat olabilir.';
  }

  @override
  String get errorOverlap => 'Başka bir oturumla çakışıyor.';

  @override
  String get statsTitle => 'İstatistik';

  @override
  String get rangeWeek => '7 gün';

  @override
  String get rangeMonth => '30 gün';

  @override
  String get rangeQuarter => '90 gün';

  @override
  String get statToday => 'Bugünkü odak';

  @override
  String get statTodaySessions => 'Bugünkü oturumlar';

  @override
  String get statStreak => 'Hedef serisi';

  @override
  String get statGoalDays => 'Hedefe ulaşılan gün';

  @override
  String get statTotal => 'Toplam odak';

  @override
  String get statAverage => 'Günlük ortalama';

  @override
  String get chartSessions => 'Günlük oturumlar';

  @override
  String chartLegend(int goal) {
    return 'Kesikli çizgi: günde $goal oturum hedefin';
  }

  @override
  String chartLegendWeekly(int goal) {
    return 'Haftalık ortalama · kesikli çizgi: günde $goal oturum hedefin';
  }

  @override
  String get byLabelTitle => 'Etikete göre odak';

  @override
  String get byLabelEmpty => 'Bu aralıkta henüz odak yok.';

  @override
  String get bestHoursTitle => 'En verimli saatlerin';

  @override
  String bestHoursLine(String from, String to) {
    return 'En çok $from ile $to arasında odaklanıyorsun.';
  }

  @override
  String get bestHoursEmpty =>
      'En verimli saatlerini görmek için birkaç oturum bitir.';

  @override
  String get bestHoursLockedTitle => 'En verimli saatlerini keşfet';

  @override
  String get bestHoursLockedBody =>
      'Son 90 günde günün hangi saatlerinde en çok odaklandığını gör.';

  @override
  String get unlock => 'Kilidi aç';

  @override
  String get emptyStatsTitle => 'Henüz istatistik yok';

  @override
  String get emptyStatsBody => 'Haftanı görmek için ilk odak oturumunu bitir.';

  @override
  String get timerSection => 'Sayaç';

  @override
  String get durations => 'Oturum süreleri';

  @override
  String get durationsSub => 'Odak · kısa mola · uzun mola (dk)';

  @override
  String longBreakNote(int count) {
    return 'Her $count odak oturumundan sonra uzun mola gelir.';
  }

  @override
  String get resetDurations => '25 / 5 / 15\'e dön';

  @override
  String get dailyGoal => 'Günlük hedef';

  @override
  String get dailyGoalSub => 'Günde kaç odak oturumu';

  @override
  String get goalHint =>
      'Dört oturum, derin çalışmayla dolu sağlam bir sabah demek.';

  @override
  String goalAbout(String time) {
    return 'Yaklaşık $time odak';
  }

  @override
  String get autoStartBreaks => 'Molaları otomatik başlat';

  @override
  String get autoStartBreaksSub => 'Oturum biter bitmez mola başlar.';

  @override
  String get autoStartFocus => 'Odağı otomatik başlat';

  @override
  String get autoStartFocusSub =>
      'Mola bitince, uygulama açıksa yeni oturum başlar.';

  @override
  String get alerts => 'Oturum bildirimleri';

  @override
  String get alertsSub =>
      'Oturum ya da mola bitince bildirim, uygulama kapalıyken bile.';

  @override
  String get alertsBlocked => 'Bu uygulamanın bildirimleri kapalı';

  @override
  String get alertsNeedPermission =>
      'Oturum bildirimleri için bildirim izni gerekiyor. Telefon sorduğunda izin ver.';

  @override
  String get notificationsOffTitle => 'Bildirimler kapalı';

  @override
  String notificationsOffAndroid(String app) {
    return 'Telefonun artık sormayacak. Oturum bildirimleri için Ayarlar › Uygulamalar › $app › Bildirimler\'den bildirimlere izin ver.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Telefonun artık sormayacak. Oturum bildirimleri için Ayarlar › $app › Bildirimler\'den bildirimlere izin ver.';
  }

  @override
  String get silentSessionHint =>
      'Bildirimler kapalı: süre bitince bildirim gelmeyecek.';

  @override
  String get allowNotifications => 'İzin ver';

  @override
  String get alertFocusDoneTitle => 'Odak oturumu tamam ✓';

  @override
  String get alertGoalTitle => 'Günlük hedefe ulaştın! 🎉';

  @override
  String alertProgress(int done, int goal) {
    return 'Bugün $goal oturumdan $done tamam.';
  }

  @override
  String alertSessionsToday(int count) {
    return 'Bugün $count oturum.';
  }

  @override
  String alertBreakStarted(int minutes) {
    return '$minutes dakikalık molan başladı.';
  }

  @override
  String alertBreakNext(int minutes) {
    return '$minutes dakikalık mola zamanı.';
  }

  @override
  String alertLongBreakStarted(int minutes) {
    return 'Set tamam: $minutes dakikalık molanın tadını çıkar.';
  }

  @override
  String alertLongBreakNext(int minutes) {
    return 'Set tamam: $minutes dakikalık mola zamanı.';
  }

  @override
  String get alertBreakDoneTitle => 'Mola bitti';

  @override
  String get alertBreakDoneBody => 'Sıradaki odak oturumuna hazır mısın?';

  @override
  String get onboarding1Title => 'Kısa koşularla odaklan';

  @override
  String get onboarding1Body =>
      '25 dakika odak, ardından kısa bir mola. Basit ve işe yarıyor.';

  @override
  String get onboarding2Title => 'Zamanın nereye gidiyor, gör';

  @override
  String get onboarding2Body =>
      'Oturumlarını etiketle, günlük hedef koy ve serini sürdür.';

  @override
  String get onboarding3Title => 'Zamanı gelince haber veririz';

  @override
  String get onboarding3Body =>
      'Oturum ya da mola bitince nazik bir bildirim, uygulama kapalıyken bile.';

  @override
  String get paywallF1 => 'Kendi odak ve mola sürelerin';

  @override
  String get paywallF2 => 'Sınırsız özel etiket';

  @override
  String get paywallF3 => '30 ve 90 günlük istatistik + en verimli saatlerin';

  @override
  String get paywallF4 => 'Reklamsız';
}
