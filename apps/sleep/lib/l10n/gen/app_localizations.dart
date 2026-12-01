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
  /// **'Drift'**
  String get appTitle;

  /// No description provided for @navTonight.
  ///
  /// In en, this message translates to:
  /// **'Tonight'**
  String get navTonight;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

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

  /// No description provided for @titleAsleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep well'**
  String get titleAsleep;

  /// No description provided for @hoursShort.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String hoursShort(int hours);

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(int minutes);

  /// No description provided for @durationHm.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationHm(int hours, int minutes);

  /// No description provided for @hoursValue.
  ///
  /// In en, this message translates to:
  /// **'{value} h'**
  String hoursValue(String value);

  /// No description provided for @nights.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 night} other{{count} nights}}'**
  String nights(int count);

  /// No description provided for @qualityTerrible.
  ///
  /// In en, this message translates to:
  /// **'Terrible'**
  String get qualityTerrible;

  /// No description provided for @qualityPoor.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get qualityPoor;

  /// No description provided for @qualityOkay.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get qualityOkay;

  /// No description provided for @qualityGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get qualityGood;

  /// No description provided for @qualityGreat.
  ///
  /// In en, this message translates to:
  /// **'Great'**
  String get qualityGreat;

  /// No description provided for @tagCaffeine.
  ///
  /// In en, this message translates to:
  /// **'Late caffeine'**
  String get tagCaffeine;

  /// No description provided for @tagScreen.
  ///
  /// In en, this message translates to:
  /// **'Screen in bed'**
  String get tagScreen;

  /// No description provided for @tagExercise.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get tagExercise;

  /// No description provided for @tagAlcohol.
  ///
  /// In en, this message translates to:
  /// **'Alcohol'**
  String get tagAlcohol;

  /// No description provided for @tagStress.
  ///
  /// In en, this message translates to:
  /// **'Stress'**
  String get tagStress;

  /// No description provided for @tagNap.
  ///
  /// In en, this message translates to:
  /// **'Daytime nap'**
  String get tagNap;

  /// No description provided for @tagNoise.
  ///
  /// In en, this message translates to:
  /// **'Noise'**
  String get tagNoise;

  /// No description provided for @targetBedtime.
  ///
  /// In en, this message translates to:
  /// **'Target bedtime'**
  String get targetBedtime;

  /// No description provided for @targetWake.
  ///
  /// In en, this message translates to:
  /// **'Target wake-up'**
  String get targetWake;

  /// No description provided for @bedtimeIn.
  ///
  /// In en, this message translates to:
  /// **'Bedtime in {duration}'**
  String bedtimeIn(String duration);

  /// No description provided for @bedtimeNow.
  ///
  /// In en, this message translates to:
  /// **'It\'s bedtime 🌙'**
  String get bedtimeNow;

  /// No description provided for @pastBedtime.
  ///
  /// In en, this message translates to:
  /// **'Past your bedtime. Time to wind down 🌙'**
  String get pastBedtime;

  /// No description provided for @goingToBed.
  ///
  /// In en, this message translates to:
  /// **'Going to bed'**
  String get goingToBed;

  /// No description provided for @logPastNight.
  ///
  /// In en, this message translates to:
  /// **'Log a past night'**
  String get logPastNight;

  /// No description provided for @sleepWellToast.
  ///
  /// In en, this message translates to:
  /// **'Sleep well 🌙 Tap “Woke up” in the morning.'**
  String get sleepWellToast;

  /// No description provided for @asleepSince.
  ///
  /// In en, this message translates to:
  /// **'Asleep since {time}'**
  String asleepSince(String time);

  /// No description provided for @percentOfGoal.
  ///
  /// In en, this message translates to:
  /// **'{percent} of your goal'**
  String percentOfGoal(String percent);

  /// No description provided for @wentToBed.
  ///
  /// In en, this message translates to:
  /// **'Went to bed'**
  String get wentToBed;

  /// No description provided for @goalWakeUp.
  ///
  /// In en, this message translates to:
  /// **'Goal reached at'**
  String get goalWakeUp;

  /// No description provided for @wokeUp.
  ///
  /// In en, this message translates to:
  /// **'Woke up'**
  String get wokeUp;

  /// No description provided for @tooShortTitle.
  ///
  /// In en, this message translates to:
  /// **'That was quick'**
  String get tooShortTitle;

  /// No description provided for @tooShortBody.
  ///
  /// In en, this message translates to:
  /// **'Less than {minutes} minutes since you went to bed. Discard this night?'**
  String tooShortBody(int minutes);

  /// No description provided for @forgotWakeTitle.
  ///
  /// In en, this message translates to:
  /// **'When did you wake up?'**
  String get forgotWakeTitle;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning! You slept'**
  String get goodMorning;

  /// No description provided for @goalReached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached'**
  String get goalReached;

  /// No description provided for @underGoal.
  ///
  /// In en, this message translates to:
  /// **'{duration} under your goal'**
  String underGoal(String duration);

  /// No description provided for @howDidYouSleep.
  ///
  /// In en, this message translates to:
  /// **'How did you sleep?'**
  String get howDidYouSleep;

  /// No description provided for @tagsQuestion.
  ///
  /// In en, this message translates to:
  /// **'Anything that might have played a part?'**
  String get tagsQuestion;

  /// No description provided for @tagsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tagsTitle;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'Add a note…'**
  String get noteHint;

  /// No description provided for @notePrivate.
  ///
  /// In en, this message translates to:
  /// **'Private: your sleep diary stays on this device'**
  String get notePrivate;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @goalStreakToast.
  ///
  /// In en, this message translates to:
  /// **'{nights} nights in a row on goal! 🎉'**
  String goalStreakToast(int nights);

  /// No description provided for @lastNight.
  ///
  /// In en, this message translates to:
  /// **'Last night'**
  String get lastNight;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @goalLine.
  ///
  /// In en, this message translates to:
  /// **'Your goal: {duration} a night'**
  String goalLine(String duration);

  /// No description provided for @logLastNight.
  ///
  /// In en, this message translates to:
  /// **'Log last night'**
  String get logLastNight;

  /// No description provided for @logLastNightBody.
  ///
  /// In en, this message translates to:
  /// **'Forgot to tap? Add it in a few seconds.'**
  String get logLastNightBody;

  /// No description provided for @streakTooltip.
  ///
  /// In en, this message translates to:
  /// **'Nights logged in a row'**
  String get streakTooltip;

  /// No description provided for @newNightTitle.
  ///
  /// In en, this message translates to:
  /// **'Log a night'**
  String get newNightTitle;

  /// No description provided for @editNightTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit night'**
  String get editNightTitle;

  /// No description provided for @editBedtimeTitle.
  ///
  /// In en, this message translates to:
  /// **'When did you go to bed?'**
  String get editBedtimeTitle;

  /// No description provided for @wokeUpOn.
  ///
  /// In en, this message translates to:
  /// **'Woke up on'**
  String get wokeUpOn;

  /// No description provided for @previousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get nextDay;

  /// No description provided for @bedtime.
  ///
  /// In en, this message translates to:
  /// **'Bed'**
  String get bedtime;

  /// No description provided for @wakeUp.
  ///
  /// In en, this message translates to:
  /// **'Up'**
  String get wakeUp;

  /// No description provided for @asleepFor.
  ///
  /// In en, this message translates to:
  /// **'Asleep for {duration}'**
  String asleepFor(String duration);

  /// No description provided for @errorFuture.
  ///
  /// In en, this message translates to:
  /// **'Nights can\'t be in the future.'**
  String get errorFuture;

  /// No description provided for @errorTooShort.
  ///
  /// In en, this message translates to:
  /// **'A night needs at least {minutes} minutes.'**
  String errorTooShort(int minutes);

  /// No description provided for @errorTooLong.
  ///
  /// In en, this message translates to:
  /// **'That\'s more than {hours} hours. Check the times.'**
  String errorTooLong(int hours);

  /// No description provided for @errorOverlap.
  ///
  /// In en, this message translates to:
  /// **'This overlaps another night.'**
  String get errorOverlap;

  /// No description provided for @deleteNight.
  ///
  /// In en, this message translates to:
  /// **'Delete night'**
  String get deleteNight;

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

  /// No description provided for @discardNewNightTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this night?'**
  String get discardNewNightTitle;

  /// No description provided for @deleteNightTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this night?'**
  String get deleteNightTitle;

  /// No description provided for @deleteNightBody.
  ///
  /// In en, this message translates to:
  /// **'Its times, rating, tags and note will be removed.'**
  String get deleteNightBody;

  /// No description provided for @discardNight.
  ///
  /// In en, this message translates to:
  /// **'Discard night'**
  String get discardNight;

  /// No description provided for @nightSaved.
  ///
  /// In en, this message translates to:
  /// **'Night saved'**
  String get nightSaved;

  /// No description provided for @nightUpdated.
  ///
  /// In en, this message translates to:
  /// **'Night updated'**
  String get nightUpdated;

  /// No description provided for @nightDeleted.
  ///
  /// In en, this message translates to:
  /// **'Night deleted'**
  String get nightDeleted;

  /// No description provided for @nightDiscarded.
  ///
  /// In en, this message translates to:
  /// **'Night discarded'**
  String get nightDiscarded;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @logNight.
  ///
  /// In en, this message translates to:
  /// **'Log a night'**
  String get logNight;

  /// No description provided for @nightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Nights'**
  String get nightsTitle;

  /// No description provided for @weekSummary.
  ///
  /// In en, this message translates to:
  /// **'Average {average} · goal met {met} of {days}'**
  String weekSummary(String average, int met, int days);

  /// No description provided for @emptyHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'No nights yet'**
  String get emptyHistoryTitle;

  /// No description provided for @emptyHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'Tap “Going to bed” tonight, or log a past night.'**
  String get emptyHistoryBody;

  /// No description provided for @insightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insightsTitle;

  /// No description provided for @rangeWeek.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get rangeWeek;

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

  /// No description provided for @statAverage.
  ///
  /// In en, this message translates to:
  /// **'Average sleep'**
  String get statAverage;

  /// No description provided for @statQuality.
  ///
  /// In en, this message translates to:
  /// **'Average quality'**
  String get statQuality;

  /// No description provided for @statConsistency.
  ///
  /// In en, this message translates to:
  /// **'Bedtime consistency'**
  String get statConsistency;

  /// No description provided for @statDebt.
  ///
  /// In en, this message translates to:
  /// **'Sleep debt'**
  String get statDebt;

  /// No description provided for @statStreak.
  ///
  /// In en, this message translates to:
  /// **'Logged in a row'**
  String get statStreak;

  /// No description provided for @statGoalMet.
  ///
  /// In en, this message translates to:
  /// **'Nights on goal'**
  String get statGoalMet;

  /// No description provided for @plusMinusMinutes.
  ///
  /// In en, this message translates to:
  /// **'± {minutes} min'**
  String plusMinusMinutes(int minutes);

  /// No description provided for @durationTitle.
  ///
  /// In en, this message translates to:
  /// **'Sleep per night'**
  String get durationTitle;

  /// No description provided for @windowTitle.
  ///
  /// In en, this message translates to:
  /// **'Bedtime & wake-up'**
  String get windowTitle;

  /// No description provided for @usuallyBedWake.
  ///
  /// In en, this message translates to:
  /// **'Usually {bedtime} → {wake}'**
  String usuallyBedWake(String bedtime, String wake);

  /// No description provided for @affectsTitle.
  ///
  /// In en, this message translates to:
  /// **'What affects your sleep'**
  String get affectsTitle;

  /// No description provided for @affectsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your nights with and without each tag (last {days} days)'**
  String affectsSubtitle(int days);

  /// No description provided for @affectsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add tags to a few more nights to see patterns here.'**
  String get affectsEmpty;

  /// No description provided for @affectsWorse.
  ///
  /// In en, this message translates to:
  /// **'Worse nights with'**
  String get affectsWorse;

  /// No description provided for @affectsBetter.
  ///
  /// In en, this message translates to:
  /// **'Better nights with'**
  String get affectsBetter;

  /// No description provided for @affectsLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'See what affects your sleep'**
  String get affectsLockedTitle;

  /// No description provided for @affectsLockedBody.
  ///
  /// In en, this message translates to:
  /// **'Find out which habits go with your best and worst nights.'**
  String get affectsLockedBody;

  /// No description provided for @qualityWithWithout.
  ///
  /// In en, this message translates to:
  /// **'Quality {withValue} with · {withoutValue} without'**
  String qualityWithWithout(String withValue, String withoutValue);

  /// No description provided for @durationWithWithout.
  ///
  /// In en, this message translates to:
  /// **'{withValue} with · {withoutValue} without'**
  String durationWithWithout(String withValue, String withoutValue);

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @emptyInsightsTitle.
  ///
  /// In en, this message translates to:
  /// **'No nights yet'**
  String get emptyInsightsTitle;

  /// No description provided for @emptyInsightsBody.
  ///
  /// In en, this message translates to:
  /// **'Log a few nights and your patterns will show up here.'**
  String get emptyInsightsBody;

  /// No description provided for @disclaimer.
  ///
  /// In en, this message translates to:
  /// **'Drift is a sleep diary, not a medical device. It doesn\'t diagnose or treat anything. If you\'re worried about your sleep, please talk to a doctor.'**
  String get disclaimer;

  /// No description provided for @sleepSection.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get sleepSection;

  /// No description provided for @sleepGoal.
  ///
  /// In en, this message translates to:
  /// **'Sleep goal'**
  String get sleepGoal;

  /// No description provided for @sleepGoalSub.
  ///
  /// In en, this message translates to:
  /// **'How long you\'d like to sleep each night'**
  String get sleepGoalSub;

  /// No description provided for @goalHint.
  ///
  /// In en, this message translates to:
  /// **'Most adults feel best with 7–9 hours.'**
  String get goalHint;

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

  /// No description provided for @bedtimeReminder.
  ///
  /// In en, this message translates to:
  /// **'Bedtime reminder'**
  String get bedtimeReminder;

  /// No description provided for @bedtimeReminderSub.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min before bedtime ({time})'**
  String bedtimeReminderSub(int minutes, String time);

  /// No description provided for @bedtimeReminderAtSub.
  ///
  /// In en, this message translates to:
  /// **'At bedtime ({time})'**
  String bedtimeReminderAtSub(String time);

  /// No description provided for @reminderLead.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get reminderLead;

  /// No description provided for @leadMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String leadMinutes(int minutes);

  /// No description provided for @atBedtime.
  ///
  /// In en, this message translates to:
  /// **'At bedtime'**
  String get atBedtime;

  /// No description provided for @leadBefore.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min before'**
  String leadBefore(int minutes);

  /// No description provided for @morningNudge.
  ///
  /// In en, this message translates to:
  /// **'Morning nudge'**
  String get morningNudge;

  /// No description provided for @morningNudgeSub.
  ///
  /// In en, this message translates to:
  /// **'At {time} if last night isn\'t logged'**
  String morningNudgeSub(String time);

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
  /// **'Not a medical device'**
  String get notMedicalTitle;

  /// No description provided for @notMedicalBody.
  ///
  /// In en, this message translates to:
  /// **'Drift is a diary. If you\'re worried about your sleep, please talk to a doctor.'**
  String get notMedicalBody;

  /// No description provided for @bedtimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Bedtime in {minutes} min 🌙'**
  String bedtimeTitle(int minutes);

  /// No description provided for @bedtimeNowTitle.
  ///
  /// In en, this message translates to:
  /// **'It\'s bedtime 🌙'**
  String get bedtimeNowTitle;

  /// No description provided for @bedtimeAt.
  ///
  /// In en, this message translates to:
  /// **'Lights out at {time}.'**
  String bedtimeAt(String time);

  /// No description provided for @bedtimeBody1.
  ///
  /// In en, this message translates to:
  /// **'Time to wind down and put the phone away.'**
  String get bedtimeBody1;

  /// No description provided for @bedtimeBody2.
  ///
  /// In en, this message translates to:
  /// **'Dim the lights and get comfy.'**
  String get bedtimeBody2;

  /// No description provided for @bedtimeBody3.
  ///
  /// In en, this message translates to:
  /// **'A calm evening makes for a better night.'**
  String get bedtimeBody3;

  /// No description provided for @morningTitle.
  ///
  /// In en, this message translates to:
  /// **'Good morning ☀️'**
  String get morningTitle;

  /// No description provided for @morningBody1.
  ///
  /// In en, this message translates to:
  /// **'How did you sleep? Log last night in a few seconds.'**
  String get morningBody1;

  /// No description provided for @morningBody2.
  ///
  /// In en, this message translates to:
  /// **'Tap to add last night to your sleep diary.'**
  String get morningBody2;

  /// No description provided for @onboarding1Title.
  ///
  /// In en, this message translates to:
  /// **'Track your sleep in two taps'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Body.
  ///
  /// In en, this message translates to:
  /// **'“Going to bed” at night, “Woke up” in the morning. Rate the night and add what played a part.'**
  String get onboarding1Body;

  /// No description provided for @onboarding2Title.
  ///
  /// In en, this message translates to:
  /// **'See your patterns'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Body.
  ///
  /// In en, this message translates to:
  /// **'Weekly charts, your goal, bedtime consistency, sleep debt and what affects your nights.'**
  String get onboarding2Body;

  /// No description provided for @onboarding3Title.
  ///
  /// In en, this message translates to:
  /// **'A gentle bedtime reminder'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Body.
  ///
  /// In en, this message translates to:
  /// **'A nudge to wind down before bed. Your sleep diary stays on your device.'**
  String get onboarding3Body;

  /// No description provided for @paywallF1.
  ///
  /// In en, this message translates to:
  /// **'What affects your sleep'**
  String get paywallF1;

  /// No description provided for @paywallF2.
  ///
  /// In en, this message translates to:
  /// **'30- and 90-day insights'**
  String get paywallF2;

  /// No description provided for @paywallF3.
  ///
  /// In en, this message translates to:
  /// **'Bedtime trends over months'**
  String get paywallF3;

  /// No description provided for @paywallF4.
  ///
  /// In en, this message translates to:
  /// **'No ads'**
  String get paywallF4;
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
