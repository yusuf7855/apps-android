// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Tempo';

  @override
  String get navTimer => 'Timer';

  @override
  String get navHistory => 'History';

  @override
  String get navStats => 'Stats';

  @override
  String get navSettings => 'Settings';

  @override
  String get phaseFocus => 'Focus';

  @override
  String get phaseShortBreak => 'Short break';

  @override
  String get phaseLongBreak => 'Long break';

  @override
  String get titleReady => 'Ready to focus?';

  @override
  String get titleFocusing => 'In the zone';

  @override
  String get titleOnBreak => 'Break time';

  @override
  String get titleBreakNext => 'Time for a break';

  @override
  String get titlePaused => 'Paused';

  @override
  String get startFocus => 'Start focus';

  @override
  String get startBreak => 'Start break';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get skip => 'Skip';

  @override
  String get stop => 'Stop';

  @override
  String get skipBreak => 'Skip break';

  @override
  String get pausedLabel => 'Paused';

  @override
  String endsAt(String time) {
    return 'Ends at $time';
  }

  @override
  String sessionOfSet(int number, int total) {
    return 'Session $number of $total';
  }

  @override
  String setProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get setDone => 'Set complete 🎉';

  @override
  String get shortBreakHint => 'Stand up, stretch, look out of the window.';

  @override
  String get longBreakHint =>
      'Set complete. Take a proper rest, you\'ve earned it.';

  @override
  String get stopTitle => 'Stop this session?';

  @override
  String get skipTitle => 'Skip to the break?';

  @override
  String endEarlyBody(String time) {
    return 'The $time you focused will be saved as stopped early.';
  }

  @override
  String get endEarlyNothingBody =>
      'Less than a minute in, so nothing will be saved.';

  @override
  String savedPartial(String time) {
    return 'Saved $time of focus';
  }

  @override
  String get focusDoneToast => 'Session done ✓ Time for a break.';

  @override
  String focusDoneBreakToast(int minutes) {
    return 'Session done ✓ Your $minutes-minute break has started.';
  }

  @override
  String get breakOverToast => 'Break\'s over. Ready for the next one?';

  @override
  String get backToFocusToast => 'Back to focus 💪';

  @override
  String get goalReachedToast => 'Daily goal reached! 🎉';

  @override
  String get awayTitle => 'While you were away';

  @override
  String awayFocusDone(String time, String length) {
    return 'Focus session done at $time ($length)';
  }

  @override
  String awayBreakDone(String phase, String time) {
    return '$phase over at $time';
  }

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String goalProgress(int done, int goal) {
    String _temp0 = intl.Intl.pluralLogic(
      goal,
      locale: localeName,
      other: '$done of $goal sessions',
      one: '$done of 1 session',
    );
    return '$_temp0';
  }

  @override
  String toGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more to reach your goal',
      one: '1 more to reach your goal',
    );
    return '$_temp0';
  }

  @override
  String get goalReachedLine => 'Daily goal reached 🎉';

  @override
  String get focused => 'focused';

  @override
  String focusedTime(String time) {
    return '$time focused';
  }

  @override
  String get streakTooltip => 'Days in a row on goal';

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
  String sessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '1 session',
      zero: 'No sessions',
    );
    return '$_temp0';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String hoursShort(int hours) {
    return '$hours h';
  }

  @override
  String durationHm(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get whatAreYouWorkingOn => 'What are you working on?';

  @override
  String get noLabel => 'No label';

  @override
  String get addLabel => 'Add a label';

  @override
  String get labelWork => 'Work';

  @override
  String get labelStudy => 'Study';

  @override
  String get labelReading => 'Reading';

  @override
  String get labelWriting => 'Writing';

  @override
  String get labelCode => 'Code';

  @override
  String get labelCreative => 'Creative';

  @override
  String get newLabel => 'New';

  @override
  String get newLabelTitle => 'New label';

  @override
  String get labelNameHint => 'e.g. Thesis, Spanish, Guitar';

  @override
  String get createLabel => 'Create label';

  @override
  String labelCreated(String name) {
    return 'Label “$name” added';
  }

  @override
  String get manageLabels => 'Labels';

  @override
  String labelsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Built-in + $count of your own',
      one: 'Built-in + 1 of your own',
      zero: 'Built-in labels, add your own',
    );
    return '$_temp0';
  }

  @override
  String get yourLabels => 'Your labels';

  @override
  String get builtInLabels => 'Built-in';

  @override
  String get noCustomLabels => 'You haven\'t added any yet.';

  @override
  String freeLabelsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more custom labels for free',
      one: '1 more custom label for free',
      zero: 'No free custom labels left. Unlimited with Premium.',
    );
    return '$_temp0';
  }

  @override
  String deleteLabelTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get deleteLabelBody =>
      'Its sessions keep their time and show as no label.';

  @override
  String get labelDeleted => 'Label deleted';

  @override
  String get undo => 'Undo';

  @override
  String get historyTitle => 'History';

  @override
  String get addSession => 'Add session';

  @override
  String get emptyHistoryTitle => 'No sessions yet';

  @override
  String get emptyHistoryBody =>
      'Finished focus sessions show up here. Focused away from your phone? Add it by hand.';

  @override
  String get partial => 'Stopped early';

  @override
  String get manualTag => 'Added';

  @override
  String get editSessionTitle => 'Edit session';

  @override
  String get newSessionTitle => 'Add session';

  @override
  String get newSessionHint => 'Focused away from your phone? Log it here.';

  @override
  String get startedAt => 'Started at';

  @override
  String get lengthLabel => 'Length';

  @override
  String get less => 'Less';

  @override
  String get more => 'More';

  @override
  String get previousDay => 'Previous day';

  @override
  String get nextDay => 'Next day';

  @override
  String get sessionUpdated => 'Session updated';

  @override
  String get sessionAdded => 'Session added';

  @override
  String get sessionDeleted => 'Session deleted';

  @override
  String get deleteSession => 'Delete session';

  @override
  String get deleteSessionTitle => 'Delete this session?';

  @override
  String get deleteSessionBody =>
      'Its focus time will be removed from your stats.';

  @override
  String get errorFuture => 'That\'s in the future.';

  @override
  String errorTooShort(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'A session needs at least $minutes minutes.',
      one: 'A session needs at least 1 minute.',
    );
    return '$_temp0';
  }

  @override
  String errorTooLong(int hours) {
    return 'A session can be at most $hours hours.';
  }

  @override
  String get errorOverlap => 'This overlaps another session.';

  @override
  String get statsTitle => 'Stats';

  @override
  String get rangeWeek => '7 days';

  @override
  String get rangeMonth => '30 days';

  @override
  String get rangeQuarter => '90 days';

  @override
  String get statToday => 'Focused today';

  @override
  String get statTodaySessions => 'Sessions today';

  @override
  String get statStreak => 'Goal streak';

  @override
  String get statGoalDays => 'Days on goal';

  @override
  String get statTotal => 'Total focus';

  @override
  String get statAverage => 'Daily average';

  @override
  String get chartSessions => 'Sessions per day';

  @override
  String chartLegend(int goal) {
    return 'Dashed line: your goal of $goal a day';
  }

  @override
  String chartLegendWeekly(int goal) {
    return 'Weekly averages · dashed line: your goal of $goal a day';
  }

  @override
  String get byLabelTitle => 'Focus by label';

  @override
  String get byLabelEmpty => 'No focus in this range yet.';

  @override
  String get bestHoursTitle => 'Your best hours';

  @override
  String bestHoursLine(String from, String to) {
    return 'You focus most between $from and $to.';
  }

  @override
  String get bestHoursEmpty => 'Finish a few sessions to see your best hours.';

  @override
  String get bestHoursLockedTitle => 'Find your best hours';

  @override
  String get bestHoursLockedBody =>
      'See when in the day you focus most, over the last 90 days.';

  @override
  String get unlock => 'Unlock';

  @override
  String get emptyStatsTitle => 'No stats yet';

  @override
  String get emptyStatsBody =>
      'Finish your first focus session to see your week.';

  @override
  String get timerSection => 'Timer';

  @override
  String get durations => 'Session lengths';

  @override
  String get durationsSub => 'Focus · short break · long break (min)';

  @override
  String longBreakNote(int count) {
    return 'A long break comes after every $count focus sessions.';
  }

  @override
  String get resetDurations => 'Back to 25 / 5 / 15';

  @override
  String get dailyGoal => 'Daily goal';

  @override
  String get dailyGoalSub => 'Focus sessions a day';

  @override
  String get goalHint => 'Four sessions is a solid morning of deep work.';

  @override
  String goalAbout(String time) {
    return 'About $time of focus';
  }

  @override
  String get autoStartBreaks => 'Start breaks automatically';

  @override
  String get autoStartBreaksSub => 'A break begins as soon as a session ends.';

  @override
  String get autoStartFocus => 'Start focus automatically';

  @override
  String get autoStartFocusSub =>
      'The next session begins when a break ends, while the app is open.';

  @override
  String get alerts => 'Session alerts';

  @override
  String get alertsSub =>
      'A notification when a session or break ends, even with the app closed.';

  @override
  String get alertsBlocked => 'Notifications are off for this app';

  @override
  String get alertsNeedPermission =>
      'Session alerts need notifications. Allow them when your phone asks.';

  @override
  String get notificationsOffTitle => 'Notifications are off';

  @override
  String notificationsOffAndroid(String app) {
    return 'Your phone won\'t ask again. To get session alerts, allow notifications in Settings › Apps › $app › Notifications.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Your phone won\'t ask again. To get session alerts, allow notifications in Settings › $app › Notifications.';
  }

  @override
  String get silentSessionHint =>
      'Notifications are off, so no alert when time is up.';

  @override
  String get allowNotifications => 'Allow';

  @override
  String get alertFocusDoneTitle => 'Focus session done ✓';

  @override
  String get alertGoalTitle => 'Daily goal reached! 🎉';

  @override
  String alertProgress(int done, int goal) {
    return '$done of $goal today.';
  }

  @override
  String alertSessionsToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions today.',
      one: '1 session today.',
    );
    return '$_temp0';
  }

  @override
  String alertBreakStarted(int minutes) {
    return 'Your $minutes-minute break has started.';
  }

  @override
  String alertBreakNext(int minutes) {
    return 'Time for a $minutes-minute break.';
  }

  @override
  String alertLongBreakStarted(int minutes) {
    return 'Set complete: enjoy a $minutes-minute break.';
  }

  @override
  String alertLongBreakNext(int minutes) {
    return 'Set complete: time for a $minutes-minute break.';
  }

  @override
  String get alertBreakDoneTitle => 'Break\'s over';

  @override
  String get alertBreakDoneBody => 'Ready for the next focus session?';

  @override
  String get onboarding1Title => 'Focus in short sprints';

  @override
  String get onboarding1Body =>
      '25 minutes of focus, then a short break. Simple, and it works.';

  @override
  String get onboarding2Title => 'See where your time goes';

  @override
  String get onboarding2Body =>
      'Label your sessions, set a daily goal and keep your streak going.';

  @override
  String get onboarding3Title => 'We\'ll tell you when';

  @override
  String get onboarding3Body =>
      'A gentle alert when a session or a break ends, even with the app closed.';

  @override
  String get paywallF1 => 'Your own focus and break lengths';

  @override
  String get paywallF2 => 'Unlimited custom labels';

  @override
  String get paywallF3 => '30 and 90-day stats + your best hours';

  @override
  String get paywallF4 => 'No ads';
}
