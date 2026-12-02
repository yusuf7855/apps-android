import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_id.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('id'),
    Locale('pt'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Hue'**
  String get appTitle;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// No description provided for @navInsights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get navInsights;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @moodAwful.
  ///
  /// In en, this message translates to:
  /// **'Awful'**
  String get moodAwful;

  /// No description provided for @moodBad.
  ///
  /// In en, this message translates to:
  /// **'Bad'**
  String get moodBad;

  /// No description provided for @moodOkay.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get moodOkay;

  /// No description provided for @moodGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get moodGood;

  /// No description provided for @moodGreat.
  ///
  /// In en, this message translates to:
  /// **'Great'**
  String get moodGreat;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @greetingNight.
  ///
  /// In en, this message translates to:
  /// **'Hello, night owl'**
  String get greetingNight;

  /// No description provided for @howAreYou.
  ///
  /// In en, this message translates to:
  /// **'How are you feeling?'**
  String get howAreYou;

  /// No description provided for @tapToCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Tap a face to check in'**
  String get tapToCheckIn;

  /// No description provided for @reactionGreat.
  ///
  /// In en, this message translates to:
  /// **'Love that! ✨'**
  String get reactionGreat;

  /// No description provided for @reactionGood.
  ///
  /// In en, this message translates to:
  /// **'Nice, glad to hear it 🙂'**
  String get reactionGood;

  /// No description provided for @reactionOkay.
  ///
  /// In en, this message translates to:
  /// **'Thanks for checking in'**
  String get reactionOkay;

  /// No description provided for @reactionLow.
  ///
  /// In en, this message translates to:
  /// **'Thanks for sharing. Be gentle with yourself 💛'**
  String get reactionLow;

  /// No description provided for @savedAt.
  ///
  /// In en, this message translates to:
  /// **'Saved at {time}'**
  String savedAt(String time);

  /// No description provided for @whatsUp.
  ///
  /// In en, this message translates to:
  /// **'What have you been up to?'**
  String get whatsUp;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'Add a note…'**
  String get noteHint;

  /// No description provided for @notePrivate.
  ///
  /// In en, this message translates to:
  /// **'Private: your journal stays on this device'**
  String get notePrivate;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @todayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayTitle;

  /// No description provided for @averageValue.
  ///
  /// In en, this message translates to:
  /// **'avg {value}'**
  String averageValue(String value);

  /// No description provided for @noEntriesToday.
  ///
  /// In en, this message translates to:
  /// **'Your check-ins for today will show up here.'**
  String get noEntriesToday;

  /// No description provided for @streakTooltip.
  ///
  /// In en, this message translates to:
  /// **'Check-in streak'**
  String get streakTooltip;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String days(int count);

  /// No description provided for @milestoneToast.
  ///
  /// In en, this message translates to:
  /// **'{days}-day check-in streak! 🎉'**
  String milestoneToast(int days);

  /// No description provided for @milestoneGentle.
  ///
  /// In en, this message translates to:
  /// **'{days} days of checking in. Be kind to yourself today 💛'**
  String milestoneGentle(int days);

  /// No description provided for @entrySaved.
  ///
  /// In en, this message translates to:
  /// **'Check-in saved'**
  String get entrySaved;

  /// No description provided for @entryUpdated.
  ///
  /// In en, this message translates to:
  /// **'Check-in updated'**
  String get entryUpdated;

  /// No description provided for @entryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Check-in deleted'**
  String get entryDeleted;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @newEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'New check-in'**
  String get newEntryTitle;

  /// No description provided for @editEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit check-in'**
  String get editEntryTitle;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @errorFuture.
  ///
  /// In en, this message translates to:
  /// **'Check-ins can\'t be in the future.'**
  String get errorFuture;

  /// No description provided for @tagsTitle.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get tagsTitle;

  /// No description provided for @deleteEntry.
  ///
  /// In en, this message translates to:
  /// **'Delete check-in'**
  String get deleteEntry;

  /// No description provided for @discardEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this check-in?'**
  String get discardEntryTitle;

  /// No description provided for @discardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard your changes?'**
  String get discardChangesTitle;

  /// No description provided for @discardBody.
  ///
  /// In en, this message translates to:
  /// **'What you entered won\'t be saved.'**
  String get discardBody;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @tagSleep.
  ///
  /// In en, this message translates to:
  /// **'Slept well'**
  String get tagSleep;

  /// No description provided for @tagExercise.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get tagExercise;

  /// No description provided for @tagNature.
  ///
  /// In en, this message translates to:
  /// **'Nature'**
  String get tagNature;

  /// No description provided for @tagFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get tagFriends;

  /// No description provided for @tagFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get tagFamily;

  /// No description provided for @tagLove.
  ///
  /// In en, this message translates to:
  /// **'Love'**
  String get tagLove;

  /// No description provided for @tagWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get tagWork;

  /// No description provided for @tagReading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get tagReading;

  /// No description provided for @tagRest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get tagRest;

  /// No description provided for @tagFood.
  ///
  /// In en, this message translates to:
  /// **'Good food'**
  String get tagFood;

  /// No description provided for @tagMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get tagMusic;

  /// No description provided for @tagCreative.
  ///
  /// In en, this message translates to:
  /// **'Creative'**
  String get tagCreative;

  /// No description provided for @tagSelfcare.
  ///
  /// In en, this message translates to:
  /// **'Self-care'**
  String get tagSelfcare;

  /// No description provided for @tagUnwell.
  ///
  /// In en, this message translates to:
  /// **'Unwell'**
  String get tagUnwell;

  /// No description provided for @newTag.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newTag;

  /// No description provided for @newTagTitle.
  ///
  /// In en, this message translates to:
  /// **'New activity'**
  String get newTagTitle;

  /// No description provided for @tagNameHint.
  ///
  /// In en, this message translates to:
  /// **'Name, e.g. Yoga'**
  String get tagNameHint;

  /// No description provided for @createTag.
  ///
  /// In en, this message translates to:
  /// **'Add activity'**
  String get createTag;

  /// No description provided for @tagCreated.
  ///
  /// In en, this message translates to:
  /// **'{name} added'**
  String tagCreated(String name);

  /// No description provided for @manageTags.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get manageTags;

  /// No description provided for @manageTagsSub.
  ///
  /// In en, this message translates to:
  /// **'Hide built-in ones, add or remove your own'**
  String get manageTagsSub;

  /// No description provided for @yourTags.
  ///
  /// In en, this message translates to:
  /// **'Your activities'**
  String get yourTags;

  /// No description provided for @noCustomTags.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t added any yet.'**
  String get noCustomTags;

  /// No description provided for @builtInTags.
  ///
  /// In en, this message translates to:
  /// **'Built-in'**
  String get builtInTags;

  /// No description provided for @freeTagsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No free custom activities left. Premium has unlimited.} =1{1 more custom activity for free} other{{count} more custom activities for free}}'**
  String freeTagsLeft(int count);

  /// No description provided for @deleteTagTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String deleteTagTitle(String name);

  /// No description provided for @deleteTagBody.
  ///
  /// In en, this message translates to:
  /// **'It disappears from your check-ins. Your moods and notes stay.'**
  String get deleteTagBody;

  /// No description provided for @tagDeleted.
  ///
  /// In en, this message translates to:
  /// **'Activity deleted'**
  String get tagDeleted;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarTitle;

  /// No description provided for @viewMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get viewMonth;

  /// No description provided for @viewYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get viewYear;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextMonth;

  /// No description provided for @monthEntriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Check-ins this month'**
  String get monthEntriesTitle;

  /// No description provided for @noEntriesMonth.
  ///
  /// In en, this message translates to:
  /// **'No check-ins this month.'**
  String get noEntriesMonth;

  /// No description provided for @monthAverage.
  ///
  /// In en, this message translates to:
  /// **'Month average'**
  String get monthAverage;

  /// No description provided for @daysLogged.
  ///
  /// In en, this message translates to:
  /// **'Days logged'**
  String get daysLogged;

  /// No description provided for @daysLoggedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day logged} other{{count} days logged}}'**
  String daysLoggedCount(int count);

  /// No description provided for @lockedMonthTitle.
  ///
  /// In en, this message translates to:
  /// **'See every month in color'**
  String get lockedMonthTitle;

  /// No description provided for @lockedMonthBody.
  ///
  /// In en, this message translates to:
  /// **'Your check-ins are safe and listed below. Premium shows them all on the calendar.'**
  String get lockedMonthBody;

  /// No description provided for @lockedYearBody.
  ///
  /// In en, this message translates to:
  /// **'Premium shows your whole year in pixels.'**
  String get lockedYearBody;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @dayEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged on this day.'**
  String get dayEmpty;

  /// No description provided for @checkIns.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 check-in} other{{count} check-ins}}'**
  String checkIns(int count);

  /// No description provided for @addForDay.
  ///
  /// In en, this message translates to:
  /// **'Add a check-in'**
  String get addForDay;

  /// No description provided for @insightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insightsTitle;

  /// No description provided for @rangeMonth.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get rangeMonth;

  /// No description provided for @rangeQuarter.
  ///
  /// In en, this message translates to:
  /// **'90 days'**
  String get rangeQuarter;

  /// No description provided for @rangeYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get rangeYear;

  /// No description provided for @statStreak.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get statStreak;

  /// No description provided for @statBestStreak.
  ///
  /// In en, this message translates to:
  /// **'Best streak'**
  String get statBestStreak;

  /// No description provided for @statCheckIns.
  ///
  /// In en, this message translates to:
  /// **'Check-ins'**
  String get statCheckIns;

  /// No description provided for @statAverage.
  ///
  /// In en, this message translates to:
  /// **'Average mood'**
  String get statAverage;

  /// No description provided for @trendTitle.
  ///
  /// In en, this message translates to:
  /// **'Mood over time'**
  String get trendTitle;

  /// No description provided for @weekdayTitle.
  ///
  /// In en, this message translates to:
  /// **'By weekday'**
  String get weekdayTitle;

  /// No description provided for @distributionTitle.
  ///
  /// In en, this message translates to:
  /// **'Mood mix'**
  String get distributionTitle;

  /// No description provided for @liftsTitle.
  ///
  /// In en, this message translates to:
  /// **'What lifts your mood'**
  String get liftsTitle;

  /// No description provided for @liftsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your average mood with and without each activity'**
  String get liftsSubtitle;

  /// No description provided for @liftsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add activities to a few more check-ins to see patterns here.'**
  String get liftsEmpty;

  /// No description provided for @lowsTitle.
  ///
  /// In en, this message translates to:
  /// **'Often on harder days'**
  String get lowsTitle;

  /// No description provided for @liftsLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Find what lifts your mood'**
  String get liftsLockedTitle;

  /// No description provided for @liftsLockedBody.
  ///
  /// In en, this message translates to:
  /// **'See which activities go with your better days.'**
  String get liftsLockedBody;

  /// No description provided for @withVsWithout.
  ///
  /// In en, this message translates to:
  /// **'{withValue} with · {withoutValue} without'**
  String withVsWithout(String withValue, String withoutValue);

  /// No description provided for @emptyInsightsTitle.
  ///
  /// In en, this message translates to:
  /// **'No check-ins yet'**
  String get emptyInsightsTitle;

  /// No description provided for @emptyInsightsBody.
  ///
  /// In en, this message translates to:
  /// **'Check in for a few days and your patterns will show up here.'**
  String get emptyInsightsBody;

  /// No description provided for @disclaimer.
  ///
  /// In en, this message translates to:
  /// **'Hue is a personal journal, not a medical or mental-health tool. If you\'re struggling, please reach out to someone you trust or a health professional.'**
  String get disclaimer;

  /// No description provided for @journalSection.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get journalSection;

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get reminder;

  /// No description provided for @reminderSub.
  ///
  /// In en, this message translates to:
  /// **'A gentle nudge at {time}'**
  String reminderSub(String time);

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get reminderTime;

  /// No description provided for @reminderBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for this app'**
  String get reminderBlocked;

  /// No description provided for @reminderNeedsPermission.
  ///
  /// In en, this message translates to:
  /// **'The reminder needs notifications. Allow them when your phone asks.'**
  String get reminderNeedsPermission;

  /// No description provided for @notificationsOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off'**
  String get notificationsOffTitle;

  /// No description provided for @notificationsOffAndroid.
  ///
  /// In en, this message translates to:
  /// **'Your phone won\'t ask again. To get the reminder, allow notifications in Settings › Apps › {app} › Notifications.'**
  String notificationsOffAndroid(String app);

  /// No description provided for @notificationsOffIos.
  ///
  /// In en, this message translates to:
  /// **'Your phone won\'t ask again. To get the reminder, allow notifications in Settings › {app} › Notifications.'**
  String notificationsOffIos(String app);

  /// No description provided for @notMedicalTitle.
  ///
  /// In en, this message translates to:
  /// **'Not a medical tool'**
  String get notMedicalTitle;

  /// No description provided for @notMedicalBody.
  ///
  /// In en, this message translates to:
  /// **'If you\'re struggling, please reach out to someone you trust or a professional.'**
  String get notMedicalBody;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'How are you feeling? 🌤️'**
  String get reminderTitle;

  /// No description provided for @reminderBody1.
  ///
  /// In en, this message translates to:
  /// **'Take ten seconds to check in with yourself.'**
  String get reminderBody1;

  /// No description provided for @reminderBody2.
  ///
  /// In en, this message translates to:
  /// **'A quick check-in keeps your streak going.'**
  String get reminderBody2;

  /// No description provided for @reminderBody3.
  ///
  /// In en, this message translates to:
  /// **'How was your day? Add it to your journal.'**
  String get reminderBody3;

  /// No description provided for @onboarding1Title.
  ///
  /// In en, this message translates to:
  /// **'Notice how you feel'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Body.
  ///
  /// In en, this message translates to:
  /// **'Check in with one tap. Add what you did and a note if you like.'**
  String get onboarding1Body;

  /// No description provided for @onboarding2Title.
  ///
  /// In en, this message translates to:
  /// **'See your patterns'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Body.
  ///
  /// In en, this message translates to:
  /// **'Your days in color, weekly charts and what lifts your mood.'**
  String get onboarding2Body;

  /// No description provided for @onboarding3Title.
  ///
  /// In en, this message translates to:
  /// **'Private by design'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Body.
  ///
  /// In en, this message translates to:
  /// **'Your journal stays on your device. A gentle daily reminder helps you keep it up.'**
  String get onboarding3Body;

  /// No description provided for @paywallF1.
  ///
  /// In en, this message translates to:
  /// **'Your full history in color + year in pixels'**
  String get paywallF1;

  /// No description provided for @paywallF2.
  ///
  /// In en, this message translates to:
  /// **'What lifts your mood'**
  String get paywallF2;

  /// No description provided for @paywallF3.
  ///
  /// In en, this message translates to:
  /// **'90-day and yearly trends'**
  String get paywallF3;

  /// No description provided for @paywallF4.
  ///
  /// In en, this message translates to:
  /// **'Unlimited custom activities'**
  String get paywallF4;

  /// No description provided for @paywallF5.
  ///
  /// In en, this message translates to:
  /// **'No ads'**
  String get paywallF5;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'id',
    'pt',
    'tr',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'id':
      return AppLocalizationsId();
    case 'pt':
      return AppLocalizationsPt();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
