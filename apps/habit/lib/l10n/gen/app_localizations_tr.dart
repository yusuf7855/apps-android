// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Seri';

  @override
  String get navToday => 'Bugün';

  @override
  String get navStats => 'İstatistik';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get greetingMorning => 'Günaydın';

  @override
  String get greetingAfternoon => 'İyi günler';

  @override
  String get greetingEvening => 'İyi akşamlar';

  @override
  String get greetingNight => 'İyi geceler';

  @override
  String todayProgress(int done, int total) {
    return '$total alışkanlıktan $done tanesi tamam';
  }

  @override
  String get todayAllDone => 'Mükemmel bir gün! 🎉';

  @override
  String get todayKeepGoing => 'Devam et, harika gidiyorsun.';

  @override
  String get todayStart => 'Her seri tek bir işaretle başlar.';

  @override
  String get todayNothingScheduled => 'Bu gün için planlanmış alışkanlık yok.';

  @override
  String get restDay => 'Dinlenme günü';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count günlük seri',
      zero: 'Henüz seri yok',
    );
    return '$_temp0';
  }

  @override
  String goalProgress(int count, int goal) {
    return 'Bugün $count/$goal';
  }

  @override
  String markDone(String name) {
    return '$name tamamlandı olarak işaretle';
  }

  @override
  String get emptyTitle => 'İlk alışkanlığını ek';

  @override
  String get emptyBody =>
      'Küçük günlük adımlar büyük sonuçlar doğurur. Sadece bir tane ile başla.';

  @override
  String get addHabit => 'Alışkanlık ekle';

  @override
  String get newHabit => 'Yeni alışkanlık';

  @override
  String get editHabit => 'Alışkanlığı düzenle';

  @override
  String get habitName => 'İsim';

  @override
  String get habitNameHint => 'örn. 10 sayfa kitap oku';

  @override
  String get nameRequired => 'Alışkanlığına bir isim ver';

  @override
  String get templates => 'Hızlı başlangıç';

  @override
  String get icon => 'Simge';

  @override
  String get color => 'Renk';

  @override
  String get lockedColor => 'Premium renk';

  @override
  String get frequency => 'Sıklık';

  @override
  String get everyDay => 'Her gün';

  @override
  String get specificDays => 'Belirli günler';

  @override
  String get pickAtLeastOneDay => 'En az bir gün seç';

  @override
  String get dailyGoal => 'Günlük hedef';

  @override
  String timesPerDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Günde $count kez',
      one: 'Günde 1 kez',
    );
    return '$_temp0';
  }

  @override
  String get reminder => 'Hatırlatıcı';

  @override
  String get reminderOff => 'Kapalı';

  @override
  String get deleteHabit => 'Alışkanlığı sil';

  @override
  String get deleteConfirm =>
      'Bu işlem alışkanlığı ve tüm geçmişini siler. Geri alınamaz.';

  @override
  String get archive => 'Arşivle';

  @override
  String get unarchive => 'Geri al';

  @override
  String get archived => 'Arşivlenen alışkanlıklar';

  @override
  String get archivedEmpty => 'Arşivlenmiş alışkanlık yok.';

  @override
  String get details => 'Detaylar';

  @override
  String get habitsSection => 'Alışkanlıklar';

  @override
  String get reorderHabits => 'Alışkanlıkları sırala';

  @override
  String get reorderHint =>
      'Bugün ekranındaki sırayı değiştirmek için sürükle.';

  @override
  String get limitTitle => 'Ücretsiz sınıra ulaştın';

  @override
  String limitBody(int limit) {
    return 'Ücretsiz planda $limit aktif alışkanlık hakkın var. Sınırsız alışkanlık için Premium\'a geç ya da kısa bir reklam izleyerek bir slot daha aç.';
  }

  @override
  String get limitPremium => 'Sınırsız ol';

  @override
  String get limitWatchAd => 'Reklam izle: +1 slot';

  @override
  String get slotUnlocked => 'Yeni slot açıldı!';

  @override
  String get currentStreak => 'Mevcut seri';

  @override
  String get bestStreak => 'En iyi seri';

  @override
  String get successRate => '30 günlük başarı';

  @override
  String get totalDone => 'Toplam tamamlanan';

  @override
  String days(int count) {
    return '$count gün';
  }

  @override
  String get history => 'Geçmiş';

  @override
  String get bestDays => 'En güçlü günlerin';

  @override
  String get less => 'Az';

  @override
  String get more => 'Çok';

  @override
  String get statsTitle => 'İstatistikler';

  @override
  String get lastSevenDays => 'Son 7 gün';

  @override
  String get consistency => 'En tutarlılar';

  @override
  String get statToday => 'Bugün';

  @override
  String get statWeek => 'Bu hafta';

  @override
  String get statLongest => 'En uzun seri';

  @override
  String get statTotal => 'Tamamlanan';

  @override
  String get trendTitle => '30 günlük trend';

  @override
  String get unlockStats => 'Detaylı istatistikleri Premium ile aç';

  @override
  String milestone(int count) {
    return '🔥 $count günlük seri! Böyle devam!';
  }

  @override
  String get dayComplete => 'Bugünlük hepsi tamam! 🎉';

  @override
  String get undo => 'Geri al';

  @override
  String get progressReset => 'İlerleme sıfırlandı';

  @override
  String get reminderBody => 'Alışkanlık zamanı! Serini canlı tut.';

  @override
  String get eveningTitle => 'Serini bozma 🔥';

  @override
  String eveningBodyToday(int count) {
    return 'Bugün seni bekleyen $count alışkanlık var.';
  }

  @override
  String get eveningBodyGeneric => 'Bugünkü alışkanlıklarına bir dakika ayır.';

  @override
  String get eveningReminder => 'Akşam hatırlatıcısı';

  @override
  String get eveningReminderSub => 'Tamamlanmamış alışkanlık varsa hatırlatır';

  @override
  String get onboarding1Title => 'Kalıcı alışkanlıklar edin';

  @override
  String get onboarding1Body =>
      'Günlük alışkanlıklarını saniyeler içinde işaretle, serilerinin büyümesini izle.';

  @override
  String get onboarding2Title => 'Hiçbir günü kaçırma';

  @override
  String get onboarding2Body =>
      'Akıllı hatırlatıcılar seni doğru zamanda ve sadece gerektiğinde dürter.';

  @override
  String get onboarding3Title => 'Ne kadar yol aldığını gör';

  @override
  String get onboarding3Body =>
      'Şık istatistikler ve ısı haritaları ilerlemeni motivasyona dönüştürür.';

  @override
  String get paywallF1 => 'Sınırsız alışkanlık';

  @override
  String get paywallF2 => 'Hiç reklam yok';

  @override
  String get paywallF3 => 'Detaylı istatistik ve trendler';

  @override
  String get paywallF4 => 'Tüm renklerin kilidi açık';

  @override
  String get tplWater => 'Su iç';

  @override
  String get tplRead => '10 sayfa kitap oku';

  @override
  String get tplWalk => '30 dakika yürü';

  @override
  String get tplMeditate => 'Meditasyon yap';

  @override
  String get tplWakeUp => 'Erken kalk';

  @override
  String get tplStretch => 'Esneme yap';

  @override
  String get tplJournal => 'Günlük yaz';

  @override
  String get tplNoPhone => 'Yatmadan önce telefon yok';

  @override
  String get tplVitamins => 'Vitamin al';

  @override
  String get tplLanguage => 'Dil pratiği yap';
}
