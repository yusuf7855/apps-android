// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Drift';

  @override
  String get navTonight => 'Tonight';

  @override
  String get navHistory => 'History';

  @override
  String get navInsights => 'Insights';

  @override
  String get navSettings => 'Settings';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get greetingNight => 'Hello, night owl';

  @override
  String get titleAsleep => 'Sleep well';

  @override
  String hoursShort(int hours) {
    return '$hours h';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String durationHm(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String hoursValue(String value) {
    return '$value h';
  }

  @override
  String nights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nights',
      one: '1 night',
    );
    return '$_temp0';
  }

  @override
  String get qualityTerrible => 'Terrible';

  @override
  String get qualityPoor => 'Poor';

  @override
  String get qualityOkay => 'Okay';

  @override
  String get qualityGood => 'Good';

  @override
  String get qualityGreat => 'Great';

  @override
  String get tagCaffeine => 'Late caffeine';

  @override
  String get tagScreen => 'Screen in bed';

  @override
  String get tagExercise => 'Exercise';

  @override
  String get tagAlcohol => 'Alcohol';

  @override
  String get tagStress => 'Stress';

  @override
  String get tagNap => 'Daytime nap';

  @override
  String get tagNoise => 'Noise';

  @override
  String get targetBedtime => 'Target bedtime';

  @override
  String get targetWake => 'Target wake-up';

  @override
  String bedtimeIn(String duration) {
    return 'Bedtime in $duration';
  }

  @override
  String get bedtimeNow => 'It\'s bedtime 🌙';

  @override
  String get pastBedtime => 'Past your bedtime. Time to wind down 🌙';

  @override
  String get goingToBed => 'Going to bed';

  @override
  String get logPastNight => 'Log a past night';

  @override
  String get sleepWellToast => 'Sleep well 🌙 Tap “Woke up” in the morning.';

  @override
  String asleepSince(String time) {
    return 'Asleep since $time';
  }

  @override
  String percentOfGoal(String percent) {
    return '$percent of your goal';
  }

  @override
  String get wentToBed => 'Went to bed';

  @override
  String get goalWakeUp => 'Goal reached at';

  @override
  String get wokeUp => 'Woke up';

  @override
  String get tooShortTitle => 'That was quick';

  @override
  String tooShortBody(int minutes) {
    return 'Less than $minutes minutes since you went to bed. Discard this night?';
  }

  @override
  String get forgotWakeTitle => 'When did you wake up?';

  @override
  String get goodMorning => 'Good morning! You slept';

  @override
  String get goalReached => 'Goal reached';

  @override
  String underGoal(String duration) {
    return '$duration under your goal';
  }

  @override
  String get howDidYouSleep => 'How did you sleep?';

  @override
  String get tagsQuestion => 'Anything that might have played a part?';

  @override
  String get tagsTitle => 'Tags';

  @override
  String get noteHint => 'Add a note…';

  @override
  String get notePrivate => 'Private: your sleep diary stays on this device';

  @override
  String get done => 'Done';

  @override
  String goalStreakToast(int nights) {
    return '$nights nights in a row on goal! 🎉';
  }

  @override
  String get lastNight => 'Last night';

  @override
  String get thisWeek => 'This week';

  @override
  String goalLine(String duration) {
    return 'Your goal: $duration a night';
  }

  @override
  String get logLastNight => 'Log last night';

  @override
  String get logLastNightBody => 'Forgot to tap? Add it in a few seconds.';

  @override
  String get streakTooltip => 'Nights logged in a row';

  @override
  String get newNightTitle => 'Log a night';

  @override
  String get editNightTitle => 'Edit night';

  @override
  String get editBedtimeTitle => 'When did you go to bed?';

  @override
  String get wokeUpOn => 'Woke up on';

  @override
  String get previousDay => 'Previous day';

  @override
  String get nextDay => 'Next day';

  @override
  String get bedtime => 'Bed';

  @override
  String get wakeUp => 'Up';

  @override
  String asleepFor(String duration) {
    return 'Asleep for $duration';
  }

  @override
  String get errorFuture => 'Nights can\'t be in the future.';

  @override
  String errorTooShort(int minutes) {
    return 'A night needs at least $minutes minutes.';
  }

  @override
  String errorTooLong(int hours) {
    return 'That\'s more than $hours hours. Check the times.';
  }

  @override
  String get errorOverlap => 'This overlaps another night.';

  @override
  String get deleteNight => 'Delete night';

  @override
  String get discardChangesTitle => 'Discard your changes?';

  @override
  String get discardBody => 'What you entered won\'t be saved.';

  @override
  String get discard => 'Discard';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get discardNewNightTitle => 'Discard this night?';

  @override
  String get deleteNightTitle => 'Delete this night?';

  @override
  String get deleteNightBody =>
      'Its times, rating, tags and note will be removed.';

  @override
  String get discardNight => 'Discard night';

  @override
  String get nightSaved => 'Night saved';

  @override
  String get nightUpdated => 'Night updated';

  @override
  String get nightDeleted => 'Night deleted';

  @override
  String get nightDiscarded => 'Night discarded';

  @override
  String get undo => 'Undo';

  @override
  String get historyTitle => 'History';

  @override
  String get logNight => 'Log a night';

  @override
  String get nightsTitle => 'Nights';

  @override
  String weekSummary(String average, int met, int days) {
    return 'Average $average · goal met $met of $days';
  }

  @override
  String get emptyHistoryTitle => 'No nights yet';

  @override
  String get emptyHistoryBody =>
      'Tap “Going to bed” tonight, or log a past night.';

  @override
  String get insightsTitle => 'Insights';

  @override
  String get rangeWeek => '7 days';

  @override
  String get rangeMonth => '30 days';

  @override
  String get rangeQuarter => '90 days';

  @override
  String get statAverage => 'Average sleep';

  @override
  String get statQuality => 'Average quality';

  @override
  String get statConsistency => 'Bedtime consistency';

  @override
  String get statDebt => 'Sleep debt';

  @override
  String get statStreak => 'Logged in a row';

  @override
  String get statGoalMet => 'Nights on goal';

  @override
  String plusMinusMinutes(int minutes) {
    return '± $minutes min';
  }

  @override
  String get durationTitle => 'Sleep per night';

  @override
  String get windowTitle => 'Bedtime & wake-up';

  @override
  String usuallyBedWake(String bedtime, String wake) {
    return 'Usually $bedtime → $wake';
  }

  @override
  String get affectsTitle => 'What affects your sleep';

  @override
  String affectsSubtitle(int days) {
    return 'Your nights with and without each tag (last $days days)';
  }

  @override
  String get affectsEmpty =>
      'Add tags to a few more nights to see patterns here.';

  @override
  String get affectsWorse => 'Worse nights with';

  @override
  String get affectsBetter => 'Better nights with';

  @override
  String get affectsLockedTitle => 'See what affects your sleep';

  @override
  String get affectsLockedBody =>
      'Find out which habits go with your best and worst nights.';

  @override
  String qualityWithWithout(String withValue, String withoutValue) {
    return 'Quality $withValue with · $withoutValue without';
  }

  @override
  String durationWithWithout(String withValue, String withoutValue) {
    return '$withValue with · $withoutValue without';
  }

  @override
  String get unlock => 'Unlock';

  @override
  String get emptyInsightsTitle => 'No nights yet';

  @override
  String get emptyInsightsBody =>
      'Log a few nights and your patterns will show up here.';

  @override
  String get disclaimer =>
      'Drift is a sleep diary, not a medical device. It doesn\'t diagnose or treat anything. If you\'re worried about your sleep, please talk to a doctor.';

  @override
  String get sleepSection => 'Sleep';

  @override
  String get sleepGoal => 'Sleep goal';

  @override
  String get sleepGoalSub => 'How long you\'d like to sleep each night';

  @override
  String get goalHint => 'Most adults feel best with 7–9 hours.';

  @override
  String get less => 'Less';

  @override
  String get more => 'More';

  @override
  String get bedtimeReminder => 'Bedtime reminder';

  @override
  String bedtimeReminderSub(int minutes, String time) {
    return '$minutes min before bedtime ($time)';
  }

  @override
  String bedtimeReminderAtSub(String time) {
    return 'At bedtime ($time)';
  }

  @override
  String get reminderLead => 'Remind me';

  @override
  String leadMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get atBedtime => 'At bedtime';

  @override
  String leadBefore(int minutes) {
    return '$minutes min before';
  }

  @override
  String get morningNudge => 'Morning nudge';

  @override
  String morningNudgeSub(String time) {
    return 'At $time if last night isn\'t logged';
  }

  @override
  String get reminderBlocked => 'Notifications are off for this app';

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
  String get notMedicalTitle => 'Not a medical device';

  @override
  String get notMedicalBody =>
      'Drift is a diary. If you\'re worried about your sleep, please talk to a doctor.';

  @override
  String bedtimeTitle(int minutes) {
    return 'Bedtime in $minutes min 🌙';
  }

  @override
  String get bedtimeNowTitle => 'It\'s bedtime 🌙';

  @override
  String bedtimeAt(String time) {
    return 'Lights out at $time.';
  }

  @override
  String get bedtimeBody1 => 'Time to wind down and put the phone away.';

  @override
  String get bedtimeBody2 => 'Dim the lights and get comfy.';

  @override
  String get bedtimeBody3 => 'A calm evening makes for a better night.';

  @override
  String get morningTitle => 'Good morning ☀️';

  @override
  String get morningBody1 =>
      'How did you sleep? Log last night in a few seconds.';

  @override
  String get morningBody2 => 'Tap to add last night to your sleep diary.';

  @override
  String get onboarding1Title => 'Track your sleep in two taps';

  @override
  String get onboarding1Body =>
      '“Going to bed” at night, “Woke up” in the morning. Rate the night and add what played a part.';

  @override
  String get onboarding2Title => 'See your patterns';

  @override
  String get onboarding2Body =>
      'Weekly charts, your goal, bedtime consistency, sleep debt and what affects your nights.';

  @override
  String get onboarding3Title => 'A gentle bedtime reminder';

  @override
  String get onboarding3Body =>
      'A nudge to wind down before bed. Your sleep diary stays on your device.';

  @override
  String get paywallF1 => 'What affects your sleep';

  @override
  String get paywallF2 => '30- and 90-day insights';

  @override
  String get paywallF3 => 'Bedtime trends over months';

  @override
  String get paywallF4 => 'No ads';
}
