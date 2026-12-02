// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Drop';

  @override
  String get navToday => 'Today';

  @override
  String get navHistory => 'History';

  @override
  String get navSettings => 'Settings';

  @override
  String get headline => 'Stay hydrated';

  @override
  String ofGoal(String goal) {
    return 'of $goal';
  }

  @override
  String remaining(String amount) {
    return '$amount to go';
  }

  @override
  String get goalReached => 'Goal reached! 🎉';

  @override
  String get goalReachedToast => 'Daily goal reached! Your body thanks you 💧';

  @override
  String get quickAdd => 'Quick add';

  @override
  String get custom => 'Custom';

  @override
  String get todayLog => 'Today\'s log';

  @override
  String get emptyLog =>
      'Nothing logged yet today. Start with a glass of water!';

  @override
  String get entryDeleted => 'Entry deleted';

  @override
  String get undo => 'Undo';

  @override
  String addAmount(String amount) {
    return 'Add $amount';
  }

  @override
  String get drink => 'Drink';

  @override
  String get drinkWater => 'Water';

  @override
  String get drinkTea => 'Tea';

  @override
  String get drinkCoffee => 'Coffee';

  @override
  String get drinkJuice => 'Juice';

  @override
  String get drinkMilk => 'Milk';

  @override
  String get drinkSparkling => 'Sparkling';

  @override
  String get lockedDrink => 'Premium drink';

  @override
  String get unlockDrinks => 'Watch an ad: all drinks for 24 h';

  @override
  String get drinksUnlocked => 'All drinks unlocked for 24 hours!';

  @override
  String get cupSizeTitle => 'Cup size';

  @override
  String get cupSizeHint => 'Choose how much this quick-add button logs.';

  @override
  String get cupSizesReset => 'Reset to default sizes';

  @override
  String get editEntry => 'Edit entry';

  @override
  String get entryTime => 'Time';

  @override
  String get entryUpdated => 'Entry updated';

  @override
  String get historyTitle => 'History';

  @override
  String get lastSevenDays => 'Last 7 days';

  @override
  String get average => 'Daily average';

  @override
  String get goalDays => 'Goal days (30 d)';

  @override
  String get streak => 'Goal streak';

  @override
  String get bestDay => 'Best day';

  @override
  String get trendTitle => '30-day trend';

  @override
  String get unlockStats => 'Unlock the full history with Premium';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get hydrationSection => 'Hydration';

  @override
  String get dailyGoal => 'Daily goal';

  @override
  String get unit => 'Unit';

  @override
  String get reminders => 'Reminders';

  @override
  String remindersSub(int hours, String start, String end) {
    return 'Every $hours h, $start–$end';
  }

  @override
  String get interval => 'Interval';

  @override
  String everyHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count hours',
      one: 'Every hour',
    );
    return '$_temp0';
  }

  @override
  String get startTime => 'From';

  @override
  String get endTime => 'Until';

  @override
  String get goalCalcTitle => 'Personalize your goal';

  @override
  String get goalCalcBody =>
      'Tell us your weight and we\'ll suggest a healthy daily goal.';

  @override
  String get weight => 'Weight';

  @override
  String get active => 'I exercise regularly';

  @override
  String suggested(String amount) {
    return 'Suggested: $amount';
  }

  @override
  String get useGoal => 'Use this goal';

  @override
  String get setGoal => 'Set goal';

  @override
  String get reminderTitle => 'Drop 💧';

  @override
  String get reminder1 => 'Time for a glass of water.';

  @override
  String get reminder2 => 'Your body will thank you. Take a few sips!';

  @override
  String get reminder3 => 'Stay sharp: water helps you focus.';

  @override
  String reminderRemaining(String amount) {
    return '$amount left to reach today\'s goal.';
  }

  @override
  String get onboarding1Title => 'Drink more, feel better';

  @override
  String get onboarding1Body =>
      'Hydration boosts energy, focus and mood. Drop makes it effortless.';

  @override
  String get onboarding2Title => 'Log in one tap';

  @override
  String get onboarding2Body =>
      'Quick-add your usual glass or bottle and watch the wave rise.';

  @override
  String get onboarding3Title => 'Gentle reminders';

  @override
  String get onboarding3Body =>
      'Get a friendly nudge during the day — never after you hit your goal.';

  @override
  String get paywallF1 => 'All drink types';

  @override
  String get paywallF2 => 'No ads';

  @override
  String get paywallF3 => 'Full history & trends';

  @override
  String get paywallF4 => 'Support an independent developer';

  @override
  String get quickAddHint => 'Long-press a cup to change its size';

  @override
  String get paywallF5 => 'Your own cup sizes';

  @override
  String get reminderBlocked => 'Notifications are blocked for this app';

  @override
  String get reminderNeedsPermission =>
      'Reminders need notifications. Allow them when your phone asks.';

  @override
  String get notificationsOffTitle => 'Notifications are off';

  @override
  String notificationsOffAndroid(String app) {
    return 'Your phone won\'t ask again. To get reminders, allow notifications in Settings › Apps › $app › Notifications.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Your phone won\'t ask again. To get reminders, allow notifications in Settings › $app › Notifications.';
  }

  @override
  String get reminderWindowInvalid => 'The start must be before the end.';

  @override
  String get entryTimeFuture => 'That time hasn\'t come yet.';
}
