// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Window';

  @override
  String get navTimer => 'Timer';

  @override
  String get navHistory => 'History';

  @override
  String get navSettings => 'Settings';

  @override
  String get titleFasting => 'You\'re fasting';

  @override
  String get titleEating => 'Eating window';

  @override
  String get titleReady => 'Ready to fast?';

  @override
  String get changePlan => 'Change plan';

  @override
  String get elapsed => 'Elapsed';

  @override
  String get eatingWindow => 'Eating window';

  @override
  String get yourPlan => 'Your plan';

  @override
  String get timeToFast => 'Time to fast';

  @override
  String get readyWhenYouAre => 'Start whenever you\'re ready';

  @override
  String nextFastAt(String time) {
    return 'Next fast at $time';
  }

  @override
  String percentOfGoal(String percent) {
    return '$percent of goal';
  }

  @override
  String get goalReached => 'Goal reached! 🎉';

  @override
  String get started => 'Started';

  @override
  String get goal => 'Goal';

  @override
  String get left => 'Left';

  @override
  String get extra => 'Extra';

  @override
  String get plan => 'Plan';

  @override
  String get eating => 'Eating';

  @override
  String get streak => 'Streak';

  @override
  String get startFast => 'Start fasting';

  @override
  String get endFast => 'End fast';

  @override
  String get editStart => 'Edit start time';

  @override
  String fastStartedToast(String time) {
    return 'Fast started. Goal at $time';
  }

  @override
  String fastCompleteToast(String duration) {
    return 'Fast complete: $duration. Well done! 🎉';
  }

  @override
  String fastEndedToast(String duration) {
    return 'Fast ended after $duration';
  }

  @override
  String goalReachedToast(String goal) {
    return 'You reached your $goal goal! 🎉';
  }

  @override
  String get endEarlyTitle => 'End your fast early?';

  @override
  String endEarlyBody(String elapsed, String goal) {
    return 'You\'ve fasted $elapsed of your $goal goal. It will be saved as not completed.';
  }

  @override
  String get stagesTitle => 'Fasting stages';

  @override
  String stageRange(int from, int to) {
    return '$from–$to h';
  }

  @override
  String stageFrom(int from) {
    return '$from h+';
  }

  @override
  String get stageNow => 'Now';

  @override
  String get stageDigestingTitle => 'Digesting';

  @override
  String get stageDigestingBody =>
      'Your body is still busy with your last meal.';

  @override
  String get stageSettlingTitle => 'Settling in';

  @override
  String get stageSettlingBody =>
      'Digestion winds down. Hunger can come in waves; water, tea or black coffee may help.';

  @override
  String get stageFastingTitle => 'Fasting';

  @override
  String get stageFastingBody =>
      'Many people find hunger eases around now. Keep drinking water.';

  @override
  String get stageDeepTitle => 'Deep fast';

  @override
  String get stageDeepBody =>
      'You\'re past the classic 16-hour mark. Listen to your body.';

  @override
  String get stageExtendedTitle => 'Extended fast';

  @override
  String get stageExtendedBody =>
      'Long fasts aren\'t for everyone. Stop if you feel unwell.';

  @override
  String get disclaimer =>
      'For information only, not medical advice. Talk to a doctor before fasting if you are pregnant or breastfeeding, have diabetes or another medical condition, take medication, or have a history of eating disorders.';

  @override
  String get choosePlan => 'Choose your plan';

  @override
  String get planGentle => 'Gentle start';

  @override
  String get planEasy => 'Easy';

  @override
  String get planPopular => 'Most popular';

  @override
  String get planIntermediate => 'Intermediate';

  @override
  String get planAdvanced => 'Advanced';

  @override
  String get planOmad => 'One meal a day';

  @override
  String get planCustom => 'Custom';

  @override
  String get planCustomDesc => 'Your own hours';

  @override
  String get customPlanTitle => 'Custom plan';

  @override
  String get usePlan => 'Use this plan';

  @override
  String planChangedToast(String plan) {
    return 'Plan changed to $plan';
  }

  @override
  String fastHoursLabel(int hours) {
    return '$hours h fast';
  }

  @override
  String eatHoursLabel(int hours) {
    return '$hours h eating';
  }

  @override
  String get editStartTitle => 'Edit start time';

  @override
  String get editFastTitle => 'Edit fast';

  @override
  String get start => 'Start';

  @override
  String get end => 'End';

  @override
  String durationOfGoal(String duration, String goal) {
    return '$duration of $goal';
  }

  @override
  String get completed => 'Completed';

  @override
  String get notCompleted => 'Not completed';

  @override
  String get errorEndBeforeStart => 'The end must be after the start.';

  @override
  String get errorFuture => 'Times can\'t be in the future.';

  @override
  String get errorOverlap => 'This overlaps another fast.';

  @override
  String get deleteFast => 'Delete fast';

  @override
  String get discardFast => 'Discard this fast';

  @override
  String get deleteFastTitle => 'Delete this fast?';

  @override
  String get deleteFastBody => 'It will be removed from your history.';

  @override
  String get discardFastBody => 'The timer stops and this fast is not saved.';

  @override
  String get fastDeleted => 'Fast deleted';

  @override
  String get fastUpdated => 'Fast updated';

  @override
  String get undo => 'Undo';

  @override
  String get historyTitle => 'History';

  @override
  String get rangeWeek => '7 days';

  @override
  String get rangeMonth => '30 days';

  @override
  String get rangeQuarter => '90 days';

  @override
  String get rangeAll => 'All time';

  @override
  String get statStreak => 'Current streak';

  @override
  String get statLongest => 'Longest fast';

  @override
  String get statAverage => 'Average fast';

  @override
  String get statSuccess => 'Goals reached';

  @override
  String get lastSevenDays => 'Last 7 days';

  @override
  String get lastThirtyDays => 'Last 30 days';

  @override
  String get fastsTitle => 'Your fasts';

  @override
  String get emptyHistoryTitle => 'No fasts yet';

  @override
  String get emptyHistoryBody =>
      'Finish your first fast and it will show up here.';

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
  String hoursValue(String hours) {
    return '$hours h';
  }

  @override
  String get fastingSection => 'Fasting';

  @override
  String get notifyComplete => 'Fast complete alert';

  @override
  String get notifyCompleteSub => 'When you reach your goal';

  @override
  String get notifyHalfway => 'Halfway nudge';

  @override
  String get notifyHalfwaySub => 'A little boost in the middle of a fast';

  @override
  String get notifyStart => 'Time-to-fast reminder';

  @override
  String get notifyStartSub => 'When your eating window ends';

  @override
  String get notifCompleteTitle => 'Fast complete 🎉';

  @override
  String notifCompleteBody(String goal) {
    return 'You reached your $goal goal. End your fast whenever you\'re ready.';
  }

  @override
  String get notifHalfwayTitle => 'Halfway there 💪';

  @override
  String notifHalfwayBody(String done, String left) {
    return '$done done, $left to go. You\'ve got this.';
  }

  @override
  String get notifStartTitle => 'Time to start your fast';

  @override
  String notifStartBody(String plan) {
    return 'Your $plan eating window has closed. Tap to start the timer.';
  }

  @override
  String get onboarding1Title => 'Fasting, made simple';

  @override
  String get onboarding1Body =>
      'Start a fast with one tap and watch your progress ring fill up.';

  @override
  String get onboarding2Title => 'Find your window';

  @override
  String get onboarding2Body =>
      '13:11, 16:8, 18:6 or one meal a day. Switch plans anytime.';

  @override
  String get onboarding3Title => 'Gentle reminders';

  @override
  String get onboarding3Body =>
      'We\'ll let you know when your fast is complete. Your data stays on your device.';

  @override
  String get paywallF1 => 'All plans: 18:6, 20:4 and OMAD';

  @override
  String get paywallF2 => 'Custom fasting hours';

  @override
  String get paywallF3 => 'Full history and stats';

  @override
  String get paywallF4 => 'No ads';

  @override
  String get reminderBlocked => 'Notifications are blocked for this app';

  @override
  String get reminderNeedsPermission =>
      'Fasting alerts need notifications. Allow them when your phone asks.';

  @override
  String get notificationsOffTitle => 'Notifications are off';

  @override
  String notificationsOffAndroid(String app) {
    return 'Your phone won\'t ask again. To get fasting alerts, allow notifications in Settings › Apps › $app › Notifications.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Your phone won\'t ask again. To get fasting alerts, allow notifications in Settings › $app › Notifications.';
  }

  @override
  String fastStartedNoAlerts(String time) {
    return 'Fast started. Notifications are off, so no alert at $time.';
  }
}
