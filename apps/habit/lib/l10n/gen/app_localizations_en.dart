// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Streak';

  @override
  String get navToday => 'Today';

  @override
  String get navStats => 'Stats';

  @override
  String get navSettings => 'Settings';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get greetingNight => 'Good night';

  @override
  String todayProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get todayAllDone => 'Perfect day! 🎉';

  @override
  String get todayKeepGoing => 'Keep going, you\'re doing great.';

  @override
  String get todayStart => 'Every streak starts with one check.';

  @override
  String get todayNothingScheduled => 'Nothing scheduled for this day.';

  @override
  String get restDay => 'Rest day';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day streak',
      one: '1-day streak',
      zero: 'No streak yet',
    );
    return '$_temp0';
  }

  @override
  String goalProgress(int count, int goal) {
    return '$count/$goal today';
  }

  @override
  String markDone(String name) {
    return 'Mark $name as done';
  }

  @override
  String get emptyTitle => 'Plant your first habit';

  @override
  String get emptyBody =>
      'Small daily actions build big results. Start with just one.';

  @override
  String get addHabit => 'Add habit';

  @override
  String get newHabit => 'New habit';

  @override
  String get editHabit => 'Edit habit';

  @override
  String get habitName => 'Name';

  @override
  String get habitNameHint => 'e.g. Read 10 pages';

  @override
  String get nameRequired => 'Give your habit a name';

  @override
  String get templates => 'Quick start';

  @override
  String get icon => 'Icon';

  @override
  String get color => 'Color';

  @override
  String get lockedColor => 'Premium color';

  @override
  String get frequency => 'Frequency';

  @override
  String get everyDay => 'Every day';

  @override
  String get specificDays => 'Specific days';

  @override
  String get pickAtLeastOneDay => 'Pick at least one day';

  @override
  String get dailyGoal => 'Daily goal';

  @override
  String timesPerDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times a day',
      one: 'Once a day',
    );
    return '$_temp0';
  }

  @override
  String get reminder => 'Reminder';

  @override
  String get reminderOff => 'Off';

  @override
  String get deleteHabit => 'Delete habit';

  @override
  String get deleteConfirm => 'This deletes the habit and its whole history.';

  @override
  String get archive => 'Archive';

  @override
  String get unarchive => 'Restore';

  @override
  String get archived => 'Archived habits';

  @override
  String get archivedEmpty => 'No archived habits.';

  @override
  String get details => 'Details';

  @override
  String get habitsSection => 'Habits';

  @override
  String get reorderHabits => 'Reorder habits';

  @override
  String get reorderHint => 'Drag to change the order on your Today screen.';

  @override
  String get limitTitle => 'You\'ve reached the free limit';

  @override
  String limitBody(int limit) {
    return 'The free plan includes $limit active habits. Go Premium for unlimited habits, or watch a short ad to unlock one more slot.';
  }

  @override
  String get limitPremium => 'Go unlimited';

  @override
  String get limitWatchAd => 'Watch an ad: +1 slot';

  @override
  String get slotUnlocked => 'New slot unlocked!';

  @override
  String get currentStreak => 'Current streak';

  @override
  String get bestStreak => 'Best streak';

  @override
  String get successRate => '30-day success';

  @override
  String get totalDone => 'Total check-ins';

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
  String get history => 'History';

  @override
  String get bestDays => 'Your strongest days';

  @override
  String get less => 'Less';

  @override
  String get more => 'More';

  @override
  String get statsTitle => 'Statistics';

  @override
  String get lastSevenDays => 'Last 7 days';

  @override
  String get consistency => 'Most consistent';

  @override
  String get statToday => 'Today';

  @override
  String get statWeek => 'This week';

  @override
  String get statLongest => 'Longest streak';

  @override
  String get statTotal => 'Check-ins';

  @override
  String get trendTitle => '30-day trend';

  @override
  String get unlockStats => 'Unlock detailed stats with Premium';

  @override
  String milestone(int count) {
    return '🔥 $count-day streak! Keep it up!';
  }

  @override
  String get dayComplete => 'All done for today! 🎉';

  @override
  String get undo => 'Undo';

  @override
  String get progressReset => 'Progress reset';

  @override
  String get reminderBody => 'Time for your habit. Keep the streak alive!';

  @override
  String get eveningTitle => 'Don\'t break your streak 🔥';

  @override
  String eveningBodyToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count habits are still waiting for you today.',
      one: '1 habit is still waiting for you today.',
    );
    return '$_temp0';
  }

  @override
  String get eveningBodyGeneric =>
      'Take a minute to check in on today\'s habits.';

  @override
  String get eveningReminder => 'Evening reminder';

  @override
  String get eveningReminderSub => 'A nudge if habits are still open';

  @override
  String get onboarding1Title => 'Build habits that stick';

  @override
  String get onboarding1Body =>
      'Check off daily habits in seconds and watch your streaks grow.';

  @override
  String get onboarding2Title => 'Never miss a day';

  @override
  String get onboarding2Body =>
      'Smart reminders nudge you at the right time, and only when it matters.';

  @override
  String get onboarding3Title => 'See how far you\'ve come';

  @override
  String get onboarding3Body =>
      'Beautiful stats and heatmaps turn your progress into motivation.';

  @override
  String get paywallF1 => 'Unlimited habits';

  @override
  String get paywallF2 => 'No ads, ever';

  @override
  String get paywallF3 => 'Detailed statistics & trends';

  @override
  String get paywallF4 => 'All colors unlocked';

  @override
  String get tplWater => 'Drink water';

  @override
  String get tplRead => 'Read 10 pages';

  @override
  String get tplWalk => 'Walk 30 minutes';

  @override
  String get tplMeditate => 'Meditate';

  @override
  String get tplWakeUp => 'Wake up early';

  @override
  String get tplStretch => 'Stretch';

  @override
  String get tplJournal => 'Write a journal';

  @override
  String get tplNoPhone => 'No phone before bed';

  @override
  String get tplVitamins => 'Take vitamins';

  @override
  String get tplLanguage => 'Practice a language';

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
  String get discardHabitTitle => 'Discard this habit?';

  @override
  String get discardChangesTitle => 'Discard your changes?';

  @override
  String get discardBody => 'What you entered won\'t be saved.';

  @override
  String get discard => 'Discard';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get habitDeleted => 'Habit deleted';

  @override
  String get habitArchived => 'Habit archived';

  @override
  String get backToToday => 'Back to today';
}
