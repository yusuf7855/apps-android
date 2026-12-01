// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Tesbih';

  @override
  String get navCounter => 'Tesbih';

  @override
  String get navDhikr => 'Zikirler';

  @override
  String get navStats => 'İstatistik';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get today => 'Bugün';

  @override
  String get yesterday => 'Dün';

  @override
  String todayOfGoal(String count, String goal) {
    return '$count / $goal';
  }

  @override
  String streakChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count günlük seri',
    );
    return '$_temp0';
  }

  @override
  String ramadanDay(int day) {
    return 'Ramazan\'ın $day. günü';
  }

  @override
  String get changeDhikr => 'Zikri değiştir';

  @override
  String get chooseDhikr => 'Zikir seç';

  @override
  String get tapHint => 'Saymak için buraya dokun';

  @override
  String get tapAreaLabel => 'Say';

  @override
  String roundLabel(int round) {
    return '$round. tur';
  }

  @override
  String get targetReached => 'Hedefe ulaştın · Allah kabul etsin';

  @override
  String get undoTooltip => 'Son sayımı geri al';

  @override
  String get reset => 'Sıfırla';

  @override
  String resetTitle(String name) {
    return '$name sıfırlansın mı?';
  }

  @override
  String get resetBody => 'Bugün saydıkların istatistiklerinde kalır.';

  @override
  String targetChip(String target) {
    return 'Hedef $target';
  }

  @override
  String get targetTitle => 'Hedef';

  @override
  String get targetBody =>
      'Hedefe gelince tur tamamlanır, sayım bir sonraki turla sürer.';

  @override
  String get endless => 'Hedefsiz';

  @override
  String get endlessBody => '33\'lük turlarla durmadan sayar.';

  @override
  String get customTarget => 'Özel';

  @override
  String get customTargetHint => '1 ile 9999 arası';

  @override
  String get numberTooLow => 'Hedef en az 1 olmalı';

  @override
  String numberTooHigh(String max) {
    return 'En fazla $max olabilir';
  }

  @override
  String get guidedShort => 'Namaz tesbihatı';

  @override
  String get guidedTitle => 'Namaz sonrası tesbihat';

  @override
  String get guidedSubtitle =>
      '33\'er kez Sübhânallah, Elhamdülillah ve Allâhu ekber, ardından kapanış duası';

  @override
  String guidedStep(int step, int steps) {
    return '$step/$steps';
  }

  @override
  String get guidedClosing => 'Yüze tamamlamak için';

  @override
  String get guidedAccept => 'Allah kabul etsin';

  @override
  String get guidedAgain => 'Yeniden başla';

  @override
  String get dhikrTitle => 'Zikirler';

  @override
  String get presetsSection => 'Zikirler';

  @override
  String get customSection => 'Kendi zikirlerim';

  @override
  String get counting => 'Sayılıyor';

  @override
  String countToday(String count) {
    return 'Bugün $count';
  }

  @override
  String get ramadanTitle => 'Ramazan zikri';

  @override
  String get ramadanBody =>
      'Ramazan gecelerinde, özellikle Kadir Gecesi\'nde okunan dua.';

  @override
  String get countThis => 'Bunu say';

  @override
  String get addCustom => 'Kendi zikrini ekle';

  @override
  String customFreeLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ücretsiz hak kaldı',
      zero: 'Ücretsiz hakkın kalmadı',
    );
    return '$_temp0';
  }

  @override
  String get customEmptyBody =>
      'Kendi zikrini ekle: bir ad, istersen Arapçası ve bir hedef.';

  @override
  String get newDhikr => 'Yeni zikir';

  @override
  String get editDhikr => 'Zikri düzenle';

  @override
  String get dhikrName => 'Adı';

  @override
  String get dhikrNameHint => 'ör. Yâ Latîf';

  @override
  String get dhikrArabic => 'Arapçası (isteğe bağlı)';

  @override
  String get dhikrArabicHint => 'Arapça metin';

  @override
  String get deleteDhikr => 'Zikri sil';

  @override
  String deleteDhikrTitle(String name) {
    return '“$name” silinsin mi?';
  }

  @override
  String get deleteDhikrBody => 'Saydıkların istatistiklerinde kalır.';

  @override
  String dhikrAdded(String name) {
    return '$name eklendi';
  }

  @override
  String get dhikrDeleted => 'Zikir silindi';

  @override
  String get undo => 'Geri al';

  @override
  String get statsTitle => 'İstatistik';

  @override
  String goalLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Günlük hedefine $count kaldı',
    );
    return '$_temp0';
  }

  @override
  String get goalReached => 'Günlük hedefine ulaştın';

  @override
  String get goalReachedToast => 'Günlük hedefine ulaştın · Allah kabul etsin';

  @override
  String get streakTile => 'Günlük seri';

  @override
  String get bestStreakTile => 'En uzun seri';

  @override
  String get lifetimeTile => 'Toplam';

  @override
  String get rangeTotal => 'Toplam';

  @override
  String get dailyAverage => 'Günlük ortalama';

  @override
  String get activeDays => 'Zikir yapılan gün';

  @override
  String get bestDay => 'En iyi gün';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün',
    );
    return '$_temp0';
  }

  @override
  String get rangeWeek => '7 gün';

  @override
  String get rangeMonth => '30 gün';

  @override
  String get chartLegend => 'Kesikli çizgi: günlük hedefin';

  @override
  String get byDhikr => 'Zikre göre';

  @override
  String get otherDhikr => 'Silinmiş zikir';

  @override
  String get history => 'Geçmiş';

  @override
  String get historyLockedTitle => 'Tüm geçmiş Premium\'da';

  @override
  String historyLockedBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ücretsiz sürüm son $days günü gösterir.',
      one: 'Ücretsiz sürüm yalnızca bugünü gösterir.',
    );
    return '$_temp0';
  }

  @override
  String get rangeLockedBody => '30 günlük istatistik Premium ile gelir.';

  @override
  String get emptyStatsTitle => 'Henüz sayım yok';

  @override
  String get emptyStatsBody =>
      'Saymaya başlayınca günlerin, serin ve toplamların burada görünür.';

  @override
  String get themesTitle => 'Tesbih temaları';

  @override
  String get themesBody => 'Açık ve koyu tema telefonuna uyar.';

  @override
  String get themesPremiumNote => 'Tesbih temaları Premium ile gelir.';

  @override
  String get themeInUse => 'Kullanılıyor';

  @override
  String get paletteClassic => 'Gül kurusu';

  @override
  String get paletteOlive => 'Zeytin ağacı';

  @override
  String get paletteNight => 'Gece';

  @override
  String get paletteRose => 'Gül';

  @override
  String get paletteEmerald => 'Zümrüt';

  @override
  String get tesbihSection => 'Tesbih';

  @override
  String get dailyGoal => 'Günlük hedef';

  @override
  String get dailyGoalSub => 'Sayaçtaki halka bu hedefe doğru dolar';

  @override
  String get goalBody => 'Hangi zikir olursa olsun her sayım hedefe eklenir.';

  @override
  String get themeSetting => 'Tesbih teması';

  @override
  String get clickSound => 'Tık sesi';

  @override
  String get clickSoundSub => 'Her sayımda yumuşak bir tık';

  @override
  String get reminder => 'Günlük hatırlatıcı';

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
  String get reminderTitle => 'Tesbih';

  @override
  String get reminderBody => 'Bugünkü zikrin seni bekliyor';

  @override
  String get onboarding1Title => 'Zikrini huzurla say';

  @override
  String get onboarding1Body =>
      'Ekranın alt yarısında istediğin yere dokun: her sayımda hafif, her tur sonunda belirgin bir titreşim.';

  @override
  String get onboarding2Title => 'Namaz sonrası tesbihat';

  @override
  String get onboarding2Body =>
      '33 Sübhânallah, 33 Elhamdülillah, 33 Allâhu ekber: kendiliğinden ilerler.';

  @override
  String get onboarding3Title => 'Her gün biraz';

  @override
  String get onboarding3Body =>
      'Günlük hedef, serin ve istersen nazik bir hatırlatıcı.';

  @override
  String get paywallF1 => 'Tesbih temaları: zeytin ağacı, gece, gül, zümrüt';

  @override
  String get paywallF2 => 'Sınırsız kendi zikrin';

  @override
  String get paywallF3 => 'Tüm geçmiş ve 30 günlük istatistik';

  @override
  String get paywallF4 => 'Reklamsız';

  @override
  String get dhikrSubhanallah => 'Sübhânallah';

  @override
  String get dhikrSubhanallahMeaning =>
      'Allah\'ı her türlü noksanlıktan tenzih ederim';

  @override
  String get dhikrAlhamdulillah => 'Elhamdülillah';

  @override
  String get dhikrAlhamdulillahMeaning => 'Hamd Allah\'a mahsustur';

  @override
  String get dhikrAllahuakbar => 'Allâhu ekber';

  @override
  String get dhikrAllahuakbarMeaning => 'Allah en büyüktür';

  @override
  String get dhikrTahlil => 'Lâ ilâhe illallah';

  @override
  String get dhikrTahlilMeaning => 'Allah\'tan başka ilah yoktur';

  @override
  String get dhikrIstighfar => 'Estağfirullah';

  @override
  String get dhikrIstighfarMeaning => 'Allah\'tan bağışlanma dilerim';

  @override
  String get dhikrSalawat => 'Allâhümme salli alâ seyyidinâ Muhammed';

  @override
  String get dhikrSalawatMeaning =>
      'Allah\'ım, efendimiz Muhammed\'e salât eyle';

  @override
  String get dhikrHawqala => 'Lâ havle velâ kuvvete illâ billâh';

  @override
  String get dhikrHawqalaMeaning =>
      'Güç ve kuvvet ancak Allah\'ın yardımıyladır';

  @override
  String get dhikrBihamdihi => 'Sübhânallâhi ve bihamdihî';

  @override
  String get dhikrBihamdihiMeaning => 'Allah\'ı hamd ile tesbih ederim';

  @override
  String get dhikrAzim => 'Sübhânallâhil azîm';

  @override
  String get dhikrAzimMeaning => 'Yüce Allah\'ı tesbih ederim';

  @override
  String get dhikrHasbunallah => 'Hasbünallâhu ve ni\'mel vekîl';

  @override
  String get dhikrHasbunallahMeaning => 'Allah bize yeter, O ne güzel vekildir';

  @override
  String get dhikrRahman => 'Yâ Rahmân, yâ Rahîm';

  @override
  String get dhikrRahmanMeaning =>
      'Ey merhameti sonsuz olan, ey çok merhametli olan';

  @override
  String get dhikrAfw => 'Allâhümme inneke afüvvün tühibbü\'l-afve fa\'fu annî';

  @override
  String get dhikrAfwMeaning =>
      'Allah\'ım, sen affedicisin, affetmeyi seversin; beni affet';

  @override
  String get closingTehlil =>
      'Lâ ilâhe illallâhu vahdehû lâ şerîke leh, lehü\'l-mülkü ve lehü\'l-hamdü ve hüve alâ külli şey\'in kadîr';

  @override
  String get closingTehlilMeaning =>
      'Allah\'tan başka ilah yoktur; O tektir, ortağı yoktur. Mülk O\'nundur, hamd O\'na mahsustur ve O her şeye kadirdir.';
}
