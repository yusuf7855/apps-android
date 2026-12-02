// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Tasbih';

  @override
  String get navCounter => 'Tasbih';

  @override
  String get navDhikr => 'Dhikr';

  @override
  String get navStats => 'Stats';

  @override
  String get navSettings => 'Settings';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String todayOfGoal(String count, String goal) {
    return '$count / $goal';
  }

  @override
  String streakChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day streak',
      one: '1-day streak',
    );
    return '$_temp0';
  }

  @override
  String ramadanDay(int day) {
    return 'Ramadan · day $day';
  }

  @override
  String get changeDhikr => 'Change dhikr';

  @override
  String get chooseDhikr => 'Choose a dhikr';

  @override
  String get tapHint => 'Tap anywhere here to count';

  @override
  String get tapAreaLabel => 'Count';

  @override
  String roundLabel(int round) {
    return 'Round $round';
  }

  @override
  String get targetReached => 'Target reached · May Allah accept it';

  @override
  String get undoTooltip => 'Undo last count';

  @override
  String get reset => 'Reset';

  @override
  String resetTitle(String name) {
    return 'Start $name from zero?';
  }

  @override
  String get resetBody => 'What you counted today stays in your stats.';

  @override
  String targetChip(String target) {
    return 'Target $target';
  }

  @override
  String get targetTitle => 'Target';

  @override
  String get targetBody =>
      'A round ends at the target, and the count goes on into the next one.';

  @override
  String get endless => 'No target';

  @override
  String get endlessBody => 'Counts on and on, in rounds of 33.';

  @override
  String get customTarget => 'Custom';

  @override
  String get customTargetHint => '1 to 9999';

  @override
  String get numberTooLow => 'Must be at least 1';

  @override
  String numberTooHigh(String max) {
    return 'At most $max';
  }

  @override
  String get guidedShort => 'After prayer';

  @override
  String get guidedTitle => 'After-prayer tasbihat';

  @override
  String get guidedSubtitle =>
      'SubhanAllah, Alhamdulillah and Allahu Akbar, 33 each, then the closing words';

  @override
  String guidedStep(int step, int steps) {
    return '$step of $steps';
  }

  @override
  String get guidedClosing => 'To complete the hundred';

  @override
  String get guidedAccept => 'May Allah accept it';

  @override
  String get guidedAgain => 'Start again';

  @override
  String get dhikrTitle => 'Dhikr';

  @override
  String get presetsSection => 'Dhikr';

  @override
  String get customSection => 'Your own';

  @override
  String get counting => 'Counting';

  @override
  String countToday(String count) {
    return '$count today';
  }

  @override
  String get ramadanTitle => 'Dhikr for Ramadan';

  @override
  String get ramadanBody =>
      'A prayer for the nights of Ramadan, especially Laylat al-Qadr.';

  @override
  String get countThis => 'Count it';

  @override
  String get addCustom => 'Add your own dhikr';

  @override
  String customFreeLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count free custom dhikr left',
      one: '1 free custom dhikr left',
      zero: 'No free custom dhikr left',
    );
    return '$_temp0';
  }

  @override
  String get customEmptyBody =>
      'Add a dhikr of your own: a name, its Arabic if you like, and a target.';

  @override
  String get newDhikr => 'New dhikr';

  @override
  String get editDhikr => 'Edit dhikr';

  @override
  String get dhikrName => 'Name';

  @override
  String get dhikrNameHint => 'e.g. Ya Latif';

  @override
  String get dhikrArabic => 'Arabic (optional)';

  @override
  String get dhikrArabicHint => 'Arabic text';

  @override
  String get deleteDhikr => 'Delete dhikr';

  @override
  String deleteDhikrTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get deleteDhikrBody => 'What you counted stays in your stats.';

  @override
  String dhikrAdded(String name) {
    return '$name added';
  }

  @override
  String get dhikrDeleted => 'Dhikr deleted';

  @override
  String get undo => 'Undo';

  @override
  String get statsTitle => 'Stats';

  @override
  String goalLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more to your daily goal',
      one: '1 more to your daily goal',
    );
    return '$_temp0';
  }

  @override
  String get goalReached => 'Daily goal reached';

  @override
  String get goalReachedToast => 'Daily goal reached · May Allah accept it';

  @override
  String get streakTile => 'Day streak';

  @override
  String get bestStreakTile => 'Best streak';

  @override
  String get lifetimeTile => 'All time';

  @override
  String get rangeTotal => 'Total';

  @override
  String get dailyAverage => 'Daily average';

  @override
  String get activeDays => 'Days with dhikr';

  @override
  String get bestDay => 'Best day';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get rangeWeek => '7 days';

  @override
  String get rangeMonth => '30 days';

  @override
  String get chartLegend => 'Dashed line: your daily goal';

  @override
  String get byDhikr => 'By dhikr';

  @override
  String get otherDhikr => 'Deleted dhikr';

  @override
  String get history => 'History';

  @override
  String get historyLockedTitle => 'Your full history is in Premium';

  @override
  String historyLockedBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Free shows the last $days days.',
      one: 'Free shows today.',
    );
    return '$_temp0';
  }

  @override
  String get rangeLockedBody => '30-day stats come with Premium.';

  @override
  String get emptyStatsTitle => 'Nothing counted yet';

  @override
  String get emptyStatsBody =>
      'Your days, streak and totals show up here once you start counting.';

  @override
  String get themesTitle => 'Tasbih themes';

  @override
  String get themesBody => 'Light and dark follow your phone.';

  @override
  String get themesPremiumNote => 'The bead themes come with Premium.';

  @override
  String get themeInUse => 'In use';

  @override
  String get paletteClassic => 'Rose gold';

  @override
  String get paletteOlive => 'Olive wood';

  @override
  String get paletteNight => 'Night';

  @override
  String get paletteRose => 'Rose';

  @override
  String get paletteEmerald => 'Emerald';

  @override
  String get tesbihSection => 'Tasbih';

  @override
  String get dailyGoal => 'Daily goal';

  @override
  String get dailyGoalSub => 'The ring on the counter fills up toward it';

  @override
  String get goalBody => 'Every count adds up, whatever the dhikr.';

  @override
  String get themeSetting => 'Tasbih theme';

  @override
  String get clickSound => 'Click sound';

  @override
  String get clickSoundSub => 'A soft click with every count';

  @override
  String get reminder => 'Daily reminder';

  @override
  String reminderSub(String time) {
    return 'Every day at $time';
  }

  @override
  String get reminderTime => 'Reminder time';

  @override
  String get reminderBlocked => 'Notifications are blocked for this app';

  @override
  String get reminderNeedsPermission =>
      'The reminder needs notifications. Allow them when your phone asks.';

  @override
  String get notificationsOffTitle => 'Notifications are off';

  @override
  String notificationsOffAndroid(String app) {
    return 'Your phone won\'t ask again. To get the reminder, allow notifications in Settings › Apps › $app › Notifications.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Your phone won\'t ask again. To get the reminder, allow notifications in Settings › $app › Notifications.';
  }

  @override
  String get reminderTitle => 'Tasbih';

  @override
  String get reminderBody => 'Your dhikr for today is waiting';

  @override
  String get onboarding1Title => 'Count your dhikr in peace';

  @override
  String get onboarding1Body =>
      'Tap anywhere on the lower half: a light touch with every count, a firmer one at the end of each round.';

  @override
  String get onboarding2Title => 'After-prayer tasbihat';

  @override
  String get onboarding2Body =>
      '33 SubhanAllah, 33 Alhamdulillah, 33 Allahu Akbar: it moves on by itself.';

  @override
  String get onboarding3Title => 'A little every day';

  @override
  String get onboarding3Body =>
      'A daily goal, your streak and, if you like, a gentle reminder.';

  @override
  String get paywallF1 => 'Bead themes: olive wood, night, rose, emerald';

  @override
  String get paywallF2 => 'Unlimited dhikr of your own';

  @override
  String get paywallF3 => 'Your full history and 30-day stats';

  @override
  String get paywallF4 => 'No ads';

  @override
  String get dhikrSubhanallah => 'SubhanAllah';

  @override
  String get dhikrSubhanallahMeaning => 'Glory be to Allah';

  @override
  String get dhikrAlhamdulillah => 'Alhamdulillah';

  @override
  String get dhikrAlhamdulillahMeaning => 'All praise is due to Allah';

  @override
  String get dhikrAllahuakbar => 'Allahu Akbar';

  @override
  String get dhikrAllahuakbarMeaning => 'Allah is the Greatest';

  @override
  String get dhikrTahlil => 'La ilaha illallah';

  @override
  String get dhikrTahlilMeaning => 'There is no god but Allah';

  @override
  String get dhikrIstighfar => 'Astaghfirullah';

  @override
  String get dhikrIstighfarMeaning => 'I seek forgiveness from Allah';

  @override
  String get dhikrSalawat => 'Allahumma salli ala sayyidina Muhammad';

  @override
  String get dhikrSalawatMeaning =>
      'O Allah, send blessings upon our master Muhammad';

  @override
  String get dhikrHawqala => 'La hawla wa la quwwata illa billah';

  @override
  String get dhikrHawqalaMeaning =>
      'There is no power and no strength except with Allah';

  @override
  String get dhikrBihamdihi => 'SubhanAllahi wa bihamdihi';

  @override
  String get dhikrBihamdihiMeaning => 'Glory be to Allah, and praise be to Him';

  @override
  String get dhikrAzim => 'SubhanAllahil Azim';

  @override
  String get dhikrAzimMeaning => 'Glory be to Allah, the Magnificent';

  @override
  String get dhikrHasbunallah => 'Hasbunallahu wa ni\'mal wakil';

  @override
  String get dhikrHasbunallahMeaning =>
      'Allah is sufficient for us, and He is the best Disposer of affairs';

  @override
  String get dhikrRahman => 'Ya Rahman, ya Rahim';

  @override
  String get dhikrRahmanMeaning => 'O Most Gracious, O Most Merciful';

  @override
  String get dhikrAfw => 'Allahumma innaka afuwwun tuhibbul afwa fa\'fu anni';

  @override
  String get dhikrAfwMeaning =>
      'O Allah, You are Pardoning and love to pardon, so pardon me';

  @override
  String get closingTehlil =>
      'La ilaha illallahu wahdahu la sharika lah, lahul mulku wa lahul hamdu wa huwa ala kulli shay\'in qadir';

  @override
  String get closingTehlilMeaning =>
      'There is no god but Allah, alone, without partner. His is the dominion and His is the praise, and He has power over all things.';
}
