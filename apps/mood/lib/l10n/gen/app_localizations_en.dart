// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hue';

  @override
  String get navToday => 'Today';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navInsights => 'Insights';

  @override
  String get navSettings => 'Settings';

  @override
  String get moodAwful => 'Awful';

  @override
  String get moodBad => 'Bad';

  @override
  String get moodOkay => 'Okay';

  @override
  String get moodGood => 'Good';

  @override
  String get moodGreat => 'Great';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get greetingNight => 'Hello, night owl';

  @override
  String get howAreYou => 'How are you feeling?';

  @override
  String get tapToCheckIn => 'Tap a face to check in';

  @override
  String get reactionGreat => 'Love that! ✨';

  @override
  String get reactionGood => 'Nice, glad to hear it 🙂';

  @override
  String get reactionOkay => 'Thanks for checking in';

  @override
  String get reactionLow => 'Thanks for sharing. Be gentle with yourself 💛';

  @override
  String savedAt(String time) {
    return 'Saved at $time';
  }

  @override
  String get whatsUp => 'What have you been up to?';

  @override
  String get noteHint => 'Add a note…';

  @override
  String get notePrivate => 'Private: your journal stays on this device';

  @override
  String get done => 'Done';

  @override
  String get thisWeek => 'This week';

  @override
  String get todayTitle => 'Today';

  @override
  String averageValue(String value) {
    return 'avg $value';
  }

  @override
  String get noEntriesToday => 'Your check-ins for today will show up here.';

  @override
  String get streakTooltip => 'Check-in streak';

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
  String milestoneToast(int days) {
    return '$days-day check-in streak! 🎉';
  }

  @override
  String milestoneGentle(int days) {
    return '$days days of checking in. Be kind to yourself today 💛';
  }

  @override
  String get entrySaved => 'Check-in saved';

  @override
  String get entryUpdated => 'Check-in updated';

  @override
  String get entryDeleted => 'Check-in deleted';

  @override
  String get undo => 'Undo';

  @override
  String get newEntryTitle => 'New check-in';

  @override
  String get editEntryTitle => 'Edit check-in';

  @override
  String get time => 'Time';

  @override
  String get errorFuture => 'Check-ins can\'t be in the future.';

  @override
  String get tagsTitle => 'Activities';

  @override
  String get deleteEntry => 'Delete check-in';

  @override
  String get discardEntryTitle => 'Discard this check-in?';

  @override
  String get discardChangesTitle => 'Discard your changes?';

  @override
  String get discardBody => 'What you entered won\'t be saved.';

  @override
  String get discard => 'Discard';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get tagSleep => 'Slept well';

  @override
  String get tagExercise => 'Exercise';

  @override
  String get tagNature => 'Nature';

  @override
  String get tagFriends => 'Friends';

  @override
  String get tagFamily => 'Family';

  @override
  String get tagLove => 'Love';

  @override
  String get tagWork => 'Work';

  @override
  String get tagReading => 'Reading';

  @override
  String get tagRest => 'Rest';

  @override
  String get tagFood => 'Good food';

  @override
  String get tagMusic => 'Music';

  @override
  String get tagCreative => 'Creative';

  @override
  String get tagSelfcare => 'Self-care';

  @override
  String get tagUnwell => 'Unwell';

  @override
  String get newTag => 'New';

  @override
  String get newTagTitle => 'New activity';

  @override
  String get tagNameHint => 'Name, e.g. Yoga';

  @override
  String get createTag => 'Add activity';

  @override
  String tagCreated(String name) {
    return '$name added';
  }

  @override
  String get manageTags => 'Activities';

  @override
  String get manageTagsSub => 'Hide built-in ones, add or remove your own';

  @override
  String get yourTags => 'Your activities';

  @override
  String get noCustomTags => 'You haven\'t added any yet.';

  @override
  String get builtInTags => 'Built-in';

  @override
  String freeTagsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more custom activities for free',
      one: '1 more custom activity for free',
      zero: 'No free custom activities left. Premium has unlimited.',
    );
    return '$_temp0';
  }

  @override
  String deleteTagTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get deleteTagBody =>
      'It disappears from your check-ins. Your moods and notes stay.';

  @override
  String get tagDeleted => 'Activity deleted';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get viewMonth => 'Month';

  @override
  String get viewYear => 'Year';

  @override
  String get previousMonth => 'Previous';

  @override
  String get nextMonth => 'Next';

  @override
  String get monthEntriesTitle => 'Check-ins this month';

  @override
  String get noEntriesMonth => 'No check-ins this month.';

  @override
  String get monthAverage => 'Month average';

  @override
  String get daysLogged => 'Days logged';

  @override
  String daysLoggedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days logged',
      one: '1 day logged',
    );
    return '$_temp0';
  }

  @override
  String get lockedMonthTitle => 'See every month in color';

  @override
  String get lockedMonthBody =>
      'Your check-ins are safe and listed below. Premium shows them all on the calendar.';

  @override
  String get lockedYearBody => 'Premium shows your whole year in pixels.';

  @override
  String get unlock => 'Unlock';

  @override
  String get dayEmpty => 'Nothing logged on this day.';

  @override
  String checkIns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-ins',
      one: '1 check-in',
    );
    return '$_temp0';
  }

  @override
  String get addForDay => 'Add a check-in';

  @override
  String get insightsTitle => 'Insights';

  @override
  String get rangeMonth => '30 days';

  @override
  String get rangeQuarter => '90 days';

  @override
  String get rangeYear => 'Year';

  @override
  String get statStreak => 'Current streak';

  @override
  String get statBestStreak => 'Best streak';

  @override
  String get statCheckIns => 'Check-ins';

  @override
  String get statAverage => 'Average mood';

  @override
  String get trendTitle => 'Mood over time';

  @override
  String get weekdayTitle => 'By weekday';

  @override
  String get distributionTitle => 'Mood mix';

  @override
  String get liftsTitle => 'What lifts your mood';

  @override
  String get liftsSubtitle =>
      'Your average mood with and without each activity';

  @override
  String get liftsEmpty =>
      'Add activities to a few more check-ins to see patterns here.';

  @override
  String get lowsTitle => 'Often on harder days';

  @override
  String get liftsLockedTitle => 'Find what lifts your mood';

  @override
  String get liftsLockedBody =>
      'See which activities go with your better days.';

  @override
  String withVsWithout(String withValue, String withoutValue) {
    return '$withValue with · $withoutValue without';
  }

  @override
  String get emptyInsightsTitle => 'No check-ins yet';

  @override
  String get emptyInsightsBody =>
      'Check in for a few days and your patterns will show up here.';

  @override
  String get disclaimer =>
      'Hue is a personal journal, not a medical or mental-health tool. If you\'re struggling, please reach out to someone you trust or a health professional.';

  @override
  String get journalSection => 'Journal';

  @override
  String get reminder => 'Daily reminder';

  @override
  String reminderSub(String time) {
    return 'A gentle nudge at $time';
  }

  @override
  String get reminderTime => 'Reminder time';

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
  String get notMedicalTitle => 'Not a medical tool';

  @override
  String get notMedicalBody =>
      'If you\'re struggling, please reach out to someone you trust or a professional.';

  @override
  String get reminderTitle => 'How are you feeling? 🌤️';

  @override
  String get reminderBody1 => 'Take ten seconds to check in with yourself.';

  @override
  String get reminderBody2 => 'A quick check-in keeps your streak going.';

  @override
  String get reminderBody3 => 'How was your day? Add it to your journal.';

  @override
  String get onboarding1Title => 'Notice how you feel';

  @override
  String get onboarding1Body =>
      'Check in with one tap. Add what you did and a note if you like.';

  @override
  String get onboarding2Title => 'See your patterns';

  @override
  String get onboarding2Body =>
      'Your days in color, weekly charts and what lifts your mood.';

  @override
  String get onboarding3Title => 'Private by design';

  @override
  String get onboarding3Body =>
      'Your journal stays on your device. A gentle daily reminder helps you keep it up.';

  @override
  String get paywallF1 => 'Your full history in color + year in pixels';

  @override
  String get paywallF2 => 'What lifts your mood';

  @override
  String get paywallF3 => '90-day and yearly trends';

  @override
  String get paywallF4 => 'Unlimited custom activities';

  @override
  String get paywallF5 => 'No ads';
}
