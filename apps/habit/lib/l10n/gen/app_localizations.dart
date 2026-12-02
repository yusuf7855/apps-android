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
  /// **'Streak'**
  String get appTitle;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get navStats;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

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
  /// **'Good night'**
  String get greetingNight;

  /// No description provided for @todayProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String todayProgress(int done, int total);

  /// No description provided for @todayAllDone.
  ///
  /// In en, this message translates to:
  /// **'Perfect day! 🎉'**
  String get todayAllDone;

  /// No description provided for @todayKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going, you\'re doing great.'**
  String get todayKeepGoing;

  /// No description provided for @todayStart.
  ///
  /// In en, this message translates to:
  /// **'Every streak starts with one check.'**
  String get todayStart;

  /// No description provided for @todayNothingScheduled.
  ///
  /// In en, this message translates to:
  /// **'Nothing scheduled for this day.'**
  String get todayNothingScheduled;

  /// No description provided for @restDay.
  ///
  /// In en, this message translates to:
  /// **'Rest day'**
  String get restDay;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No streak yet} =1{1-day streak} other{{count}-day streak}}'**
  String streakDays(int count);

  /// No description provided for @goalProgress.
  ///
  /// In en, this message translates to:
  /// **'{count}/{goal} today'**
  String goalProgress(int count, int goal);

  /// No description provided for @markDone.
  ///
  /// In en, this message translates to:
  /// **'Mark {name} as done'**
  String markDone(String name);

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Plant your first habit'**
  String get emptyTitle;

  /// No description provided for @emptyBody.
  ///
  /// In en, this message translates to:
  /// **'Small daily actions build big results. Start with just one.'**
  String get emptyBody;

  /// No description provided for @addHabit.
  ///
  /// In en, this message translates to:
  /// **'Add habit'**
  String get addHabit;

  /// No description provided for @newHabit.
  ///
  /// In en, this message translates to:
  /// **'New habit'**
  String get newHabit;

  /// No description provided for @editHabit.
  ///
  /// In en, this message translates to:
  /// **'Edit habit'**
  String get editHabit;

  /// No description provided for @habitName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get habitName;

  /// No description provided for @habitNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Read 10 pages'**
  String get habitNameHint;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give your habit a name'**
  String get nameRequired;

  /// No description provided for @templates.
  ///
  /// In en, this message translates to:
  /// **'Quick start'**
  String get templates;

  /// No description provided for @icon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get icon;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @lockedColor.
  ///
  /// In en, this message translates to:
  /// **'Premium color'**
  String get lockedColor;

  /// No description provided for @frequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get frequency;

  /// No description provided for @everyDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get everyDay;

  /// No description provided for @specificDays.
  ///
  /// In en, this message translates to:
  /// **'Specific days'**
  String get specificDays;

  /// No description provided for @pickAtLeastOneDay.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one day'**
  String get pickAtLeastOneDay;

  /// No description provided for @dailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get dailyGoal;

  /// No description provided for @timesPerDay.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Once a day} other{{count} times a day}}'**
  String timesPerDay(int count);

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminder;

  /// No description provided for @reminderOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get reminderOff;

  /// No description provided for @deleteHabit.
  ///
  /// In en, this message translates to:
  /// **'Delete habit'**
  String get deleteHabit;

  /// No description provided for @deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'This deletes the habit and its whole history.'**
  String get deleteConfirm;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @unarchive.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get unarchive;

  /// No description provided for @archived.
  ///
  /// In en, this message translates to:
  /// **'Archived habits'**
  String get archived;

  /// No description provided for @archivedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No archived habits.'**
  String get archivedEmpty;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @habitsSection.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get habitsSection;

  /// No description provided for @reorderHabits.
  ///
  /// In en, this message translates to:
  /// **'Reorder habits'**
  String get reorderHabits;

  /// No description provided for @reorderHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to change the order on your Today screen.'**
  String get reorderHint;

  /// No description provided for @limitTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the free limit'**
  String get limitTitle;

  /// No description provided for @limitBody.
  ///
  /// In en, this message translates to:
  /// **'The free plan includes {limit} active habits. Go Premium for unlimited habits, or watch a short ad to unlock one more slot.'**
  String limitBody(int limit);

  /// No description provided for @limitPremium.
  ///
  /// In en, this message translates to:
  /// **'Go unlimited'**
  String get limitPremium;

  /// No description provided for @limitWatchAd.
  ///
  /// In en, this message translates to:
  /// **'Watch an ad: +1 slot'**
  String get limitWatchAd;

  /// No description provided for @slotUnlocked.
  ///
  /// In en, this message translates to:
  /// **'New slot unlocked!'**
  String get slotUnlocked;

  /// No description provided for @currentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get currentStreak;

  /// No description provided for @bestStreak.
  ///
  /// In en, this message translates to:
  /// **'Best streak'**
  String get bestStreak;

  /// No description provided for @successRate.
  ///
  /// In en, this message translates to:
  /// **'30-day success'**
  String get successRate;

  /// No description provided for @totalDone.
  ///
  /// In en, this message translates to:
  /// **'Total check-ins'**
  String get totalDone;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String days(int count);

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @bestDays.
  ///
  /// In en, this message translates to:
  /// **'Your strongest days'**
  String get bestDays;

  /// No description provided for @less.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get less;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @statsTitle.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statsTitle;

  /// No description provided for @lastSevenDays.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get lastSevenDays;

  /// No description provided for @consistency.
  ///
  /// In en, this message translates to:
  /// **'Most consistent'**
  String get consistency;

  /// No description provided for @statToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get statToday;

  /// No description provided for @statWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get statWeek;

  /// No description provided for @statLongest.
  ///
  /// In en, this message translates to:
  /// **'Longest streak'**
  String get statLongest;

  /// No description provided for @statTotal.
  ///
  /// In en, this message translates to:
  /// **'Check-ins'**
  String get statTotal;

  /// No description provided for @trendTitle.
  ///
  /// In en, this message translates to:
  /// **'30-day trend'**
  String get trendTitle;

  /// No description provided for @unlockStats.
  ///
  /// In en, this message translates to:
  /// **'Unlock detailed stats with Premium'**
  String get unlockStats;

  /// No description provided for @milestone.
  ///
  /// In en, this message translates to:
  /// **'🔥 {count}-day streak! Keep it up!'**
  String milestone(int count);

  /// No description provided for @dayComplete.
  ///
  /// In en, this message translates to:
  /// **'All done for today! 🎉'**
  String get dayComplete;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @progressReset.
  ///
  /// In en, this message translates to:
  /// **'Progress reset'**
  String get progressReset;

  /// No description provided for @reminderBody.
  ///
  /// In en, this message translates to:
  /// **'Time for your habit. Keep the streak alive!'**
  String get reminderBody;

  /// No description provided for @eveningTitle.
  ///
  /// In en, this message translates to:
  /// **'Don\'t break your streak 🔥'**
  String get eveningTitle;

  /// No description provided for @eveningBodyToday.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 habit is still waiting for you today.} other{{count} habits are still waiting for you today.}}'**
  String eveningBodyToday(int count);

  /// No description provided for @eveningBodyGeneric.
  ///
  /// In en, this message translates to:
  /// **'Take a minute to check in on today\'s habits.'**
  String get eveningBodyGeneric;

  /// No description provided for @eveningReminder.
  ///
  /// In en, this message translates to:
  /// **'Evening reminder'**
  String get eveningReminder;

  /// No description provided for @eveningReminderSub.
  ///
  /// In en, this message translates to:
  /// **'A nudge if habits are still open'**
  String get eveningReminderSub;

  /// No description provided for @onboarding1Title.
  ///
  /// In en, this message translates to:
  /// **'Build habits that stick'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Body.
  ///
  /// In en, this message translates to:
  /// **'Check off daily habits in seconds and watch your streaks grow.'**
  String get onboarding1Body;

  /// No description provided for @onboarding2Title.
  ///
  /// In en, this message translates to:
  /// **'Never miss a day'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Body.
  ///
  /// In en, this message translates to:
  /// **'Smart reminders nudge you at the right time, and only when it matters.'**
  String get onboarding2Body;

  /// No description provided for @onboarding3Title.
  ///
  /// In en, this message translates to:
  /// **'See how far you\'ve come'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Body.
  ///
  /// In en, this message translates to:
  /// **'Beautiful stats and heatmaps turn your progress into motivation.'**
  String get onboarding3Body;

  /// No description provided for @paywallF1.
  ///
  /// In en, this message translates to:
  /// **'Unlimited habits'**
  String get paywallF1;

  /// No description provided for @paywallF2.
  ///
  /// In en, this message translates to:
  /// **'No ads, ever'**
  String get paywallF2;

  /// No description provided for @paywallF3.
  ///
  /// In en, this message translates to:
  /// **'Detailed statistics & trends'**
  String get paywallF3;

  /// No description provided for @paywallF4.
  ///
  /// In en, this message translates to:
  /// **'All colors unlocked'**
  String get paywallF4;

  /// No description provided for @tplWater.
  ///
  /// In en, this message translates to:
  /// **'Drink water'**
  String get tplWater;

  /// No description provided for @tplRead.
  ///
  /// In en, this message translates to:
  /// **'Read 10 pages'**
  String get tplRead;

  /// No description provided for @tplWalk.
  ///
  /// In en, this message translates to:
  /// **'Walk 30 minutes'**
  String get tplWalk;

  /// No description provided for @tplMeditate.
  ///
  /// In en, this message translates to:
  /// **'Meditate'**
  String get tplMeditate;

  /// No description provided for @tplWakeUp.
  ///
  /// In en, this message translates to:
  /// **'Wake up early'**
  String get tplWakeUp;

  /// No description provided for @tplStretch.
  ///
  /// In en, this message translates to:
  /// **'Stretch'**
  String get tplStretch;

  /// No description provided for @tplJournal.
  ///
  /// In en, this message translates to:
  /// **'Write a journal'**
  String get tplJournal;

  /// No description provided for @tplNoPhone.
  ///
  /// In en, this message translates to:
  /// **'No phone before bed'**
  String get tplNoPhone;

  /// No description provided for @tplVitamins.
  ///
  /// In en, this message translates to:
  /// **'Take vitamins'**
  String get tplVitamins;

  /// No description provided for @tplLanguage.
  ///
  /// In en, this message translates to:
  /// **'Practice a language'**
  String get tplLanguage;

  /// No description provided for @reminderBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked for this app'**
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

  /// No description provided for @discardHabitTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this habit?'**
  String get discardHabitTitle;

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

  /// No description provided for @habitDeleted.
  ///
  /// In en, this message translates to:
  /// **'Habit deleted'**
  String get habitDeleted;

  /// No description provided for @habitArchived.
  ///
  /// In en, this message translates to:
  /// **'Habit archived'**
  String get habitArchived;

  /// No description provided for @backToToday.
  ///
  /// In en, this message translates to:
  /// **'Back to today'**
  String get backToToday;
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
