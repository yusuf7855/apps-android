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
  /// **'Window'**
  String get appTitle;

  /// No description provided for @navTimer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get navTimer;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @titleFasting.
  ///
  /// In en, this message translates to:
  /// **'You\'re fasting'**
  String get titleFasting;

  /// No description provided for @titleEating.
  ///
  /// In en, this message translates to:
  /// **'Eating window'**
  String get titleEating;

  /// No description provided for @titleReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to fast?'**
  String get titleReady;

  /// No description provided for @changePlan.
  ///
  /// In en, this message translates to:
  /// **'Change plan'**
  String get changePlan;

  /// No description provided for @elapsed.
  ///
  /// In en, this message translates to:
  /// **'Elapsed'**
  String get elapsed;

  /// No description provided for @eatingWindow.
  ///
  /// In en, this message translates to:
  /// **'Eating window'**
  String get eatingWindow;

  /// No description provided for @yourPlan.
  ///
  /// In en, this message translates to:
  /// **'Your plan'**
  String get yourPlan;

  /// No description provided for @timeToFast.
  ///
  /// In en, this message translates to:
  /// **'Time to fast'**
  String get timeToFast;

  /// No description provided for @readyWhenYouAre.
  ///
  /// In en, this message translates to:
  /// **'Start whenever you\'re ready'**
  String get readyWhenYouAre;

  /// No description provided for @nextFastAt.
  ///
  /// In en, this message translates to:
  /// **'Next fast at {time}'**
  String nextFastAt(String time);

  /// No description provided for @percentOfGoal.
  ///
  /// In en, this message translates to:
  /// **'{percent} of goal'**
  String percentOfGoal(String percent);

  /// No description provided for @goalReached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached! 🎉'**
  String get goalReached;

  /// No description provided for @started.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get started;

  /// No description provided for @goal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goal;

  /// No description provided for @left.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get left;

  /// No description provided for @extra.
  ///
  /// In en, this message translates to:
  /// **'Extra'**
  String get extra;

  /// No description provided for @plan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get plan;

  /// No description provided for @eating.
  ///
  /// In en, this message translates to:
  /// **'Eating'**
  String get eating;

  /// No description provided for @streak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get streak;

  /// No description provided for @startFast.
  ///
  /// In en, this message translates to:
  /// **'Start fasting'**
  String get startFast;

  /// No description provided for @endFast.
  ///
  /// In en, this message translates to:
  /// **'End fast'**
  String get endFast;

  /// No description provided for @editStart.
  ///
  /// In en, this message translates to:
  /// **'Edit start time'**
  String get editStart;

  /// No description provided for @fastStartedToast.
  ///
  /// In en, this message translates to:
  /// **'Fast started. Goal at {time}'**
  String fastStartedToast(String time);

  /// No description provided for @fastCompleteToast.
  ///
  /// In en, this message translates to:
  /// **'Fast complete: {duration}. Well done! 🎉'**
  String fastCompleteToast(String duration);

  /// No description provided for @fastEndedToast.
  ///
  /// In en, this message translates to:
  /// **'Fast ended after {duration}'**
  String fastEndedToast(String duration);

  /// No description provided for @goalReachedToast.
  ///
  /// In en, this message translates to:
  /// **'You reached your {goal} goal! 🎉'**
  String goalReachedToast(String goal);

  /// No description provided for @endEarlyTitle.
  ///
  /// In en, this message translates to:
  /// **'End your fast early?'**
  String get endEarlyTitle;

  /// No description provided for @endEarlyBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ve fasted {elapsed} of your {goal} goal. It will be saved as not completed.'**
  String endEarlyBody(String elapsed, String goal);

  /// No description provided for @stagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Fasting stages'**
  String get stagesTitle;

  /// No description provided for @stageRange.
  ///
  /// In en, this message translates to:
  /// **'{from}–{to} h'**
  String stageRange(int from, int to);

  /// No description provided for @stageFrom.
  ///
  /// In en, this message translates to:
  /// **'{from} h+'**
  String stageFrom(int from);

  /// No description provided for @stageNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get stageNow;

  /// No description provided for @stageDigestingTitle.
  ///
  /// In en, this message translates to:
  /// **'Digesting'**
  String get stageDigestingTitle;

  /// No description provided for @stageDigestingBody.
  ///
  /// In en, this message translates to:
  /// **'Your body is still busy with your last meal.'**
  String get stageDigestingBody;

  /// No description provided for @stageSettlingTitle.
  ///
  /// In en, this message translates to:
  /// **'Settling in'**
  String get stageSettlingTitle;

  /// No description provided for @stageSettlingBody.
  ///
  /// In en, this message translates to:
  /// **'Digestion winds down. Hunger can come in waves; water, tea or black coffee may help.'**
  String get stageSettlingBody;

  /// No description provided for @stageFastingTitle.
  ///
  /// In en, this message translates to:
  /// **'Fasting'**
  String get stageFastingTitle;

  /// No description provided for @stageFastingBody.
  ///
  /// In en, this message translates to:
  /// **'Many people find hunger eases around now. Keep drinking water.'**
  String get stageFastingBody;

  /// No description provided for @stageDeepTitle.
  ///
  /// In en, this message translates to:
  /// **'Deep fast'**
  String get stageDeepTitle;

  /// No description provided for @stageDeepBody.
  ///
  /// In en, this message translates to:
  /// **'You\'re past the classic 16-hour mark. Listen to your body.'**
  String get stageDeepBody;

  /// No description provided for @stageExtendedTitle.
  ///
  /// In en, this message translates to:
  /// **'Extended fast'**
  String get stageExtendedTitle;

  /// No description provided for @stageExtendedBody.
  ///
  /// In en, this message translates to:
  /// **'Long fasts aren\'t for everyone. Stop if you feel unwell.'**
  String get stageExtendedBody;

  /// No description provided for @disclaimer.
  ///
  /// In en, this message translates to:
  /// **'For information only, not medical advice. Talk to a doctor before fasting if you are pregnant or breastfeeding, have diabetes or another medical condition, take medication, or have a history of eating disorders.'**
  String get disclaimer;

  /// No description provided for @choosePlan.
  ///
  /// In en, this message translates to:
  /// **'Choose your plan'**
  String get choosePlan;

  /// No description provided for @planGentle.
  ///
  /// In en, this message translates to:
  /// **'Gentle start'**
  String get planGentle;

  /// No description provided for @planEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get planEasy;

  /// No description provided for @planPopular.
  ///
  /// In en, this message translates to:
  /// **'Most popular'**
  String get planPopular;

  /// No description provided for @planIntermediate.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get planIntermediate;

  /// No description provided for @planAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get planAdvanced;

  /// No description provided for @planOmad.
  ///
  /// In en, this message translates to:
  /// **'One meal a day'**
  String get planOmad;

  /// No description provided for @planCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get planCustom;

  /// No description provided for @planCustomDesc.
  ///
  /// In en, this message translates to:
  /// **'Your own hours'**
  String get planCustomDesc;

  /// No description provided for @customPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom plan'**
  String get customPlanTitle;

  /// No description provided for @usePlan.
  ///
  /// In en, this message translates to:
  /// **'Use this plan'**
  String get usePlan;

  /// No description provided for @planChangedToast.
  ///
  /// In en, this message translates to:
  /// **'Plan changed to {plan}'**
  String planChangedToast(String plan);

  /// No description provided for @fastHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'{hours} h fast'**
  String fastHoursLabel(int hours);

  /// No description provided for @eatHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'{hours} h eating'**
  String eatHoursLabel(int hours);

  /// No description provided for @editStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit start time'**
  String get editStartTitle;

  /// No description provided for @editFastTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit fast'**
  String get editFastTitle;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @end.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get end;

  /// No description provided for @durationOfGoal.
  ///
  /// In en, this message translates to:
  /// **'{duration} of {goal}'**
  String durationOfGoal(String duration, String goal);

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @notCompleted.
  ///
  /// In en, this message translates to:
  /// **'Not completed'**
  String get notCompleted;

  /// No description provided for @errorEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The end must be after the start.'**
  String get errorEndBeforeStart;

  /// No description provided for @errorFuture.
  ///
  /// In en, this message translates to:
  /// **'Times can\'t be in the future.'**
  String get errorFuture;

  /// No description provided for @errorOverlap.
  ///
  /// In en, this message translates to:
  /// **'This overlaps another fast.'**
  String get errorOverlap;

  /// No description provided for @deleteFast.
  ///
  /// In en, this message translates to:
  /// **'Delete fast'**
  String get deleteFast;

  /// No description provided for @discardFast.
  ///
  /// In en, this message translates to:
  /// **'Discard this fast'**
  String get discardFast;

  /// No description provided for @deleteFastTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this fast?'**
  String get deleteFastTitle;

  /// No description provided for @deleteFastBody.
  ///
  /// In en, this message translates to:
  /// **'It will be removed from your history.'**
  String get deleteFastBody;

  /// No description provided for @discardFastBody.
  ///
  /// In en, this message translates to:
  /// **'The timer stops and this fast is not saved.'**
  String get discardFastBody;

  /// No description provided for @fastDeleted.
  ///
  /// In en, this message translates to:
  /// **'Fast deleted'**
  String get fastDeleted;

  /// No description provided for @fastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Fast updated'**
  String get fastUpdated;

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

  /// No description provided for @rangeAll.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get rangeAll;

  /// No description provided for @statStreak.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get statStreak;

  /// No description provided for @statLongest.
  ///
  /// In en, this message translates to:
  /// **'Longest fast'**
  String get statLongest;

  /// No description provided for @statAverage.
  ///
  /// In en, this message translates to:
  /// **'Average fast'**
  String get statAverage;

  /// No description provided for @statSuccess.
  ///
  /// In en, this message translates to:
  /// **'Goals reached'**
  String get statSuccess;

  /// No description provided for @lastSevenDays.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get lastSevenDays;

  /// No description provided for @lastThirtyDays.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get lastThirtyDays;

  /// No description provided for @fastsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your fasts'**
  String get fastsTitle;

  /// No description provided for @emptyHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'No fasts yet'**
  String get emptyHistoryTitle;

  /// No description provided for @emptyHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'Finish your first fast and it will show up here.'**
  String get emptyHistoryBody;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String days(int count);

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
  /// **'{hours} h'**
  String hoursValue(String hours);

  /// No description provided for @fastingSection.
  ///
  /// In en, this message translates to:
  /// **'Fasting'**
  String get fastingSection;

  /// No description provided for @notifyComplete.
  ///
  /// In en, this message translates to:
  /// **'Fast complete alert'**
  String get notifyComplete;

  /// No description provided for @notifyCompleteSub.
  ///
  /// In en, this message translates to:
  /// **'When you reach your goal'**
  String get notifyCompleteSub;

  /// No description provided for @notifyHalfway.
  ///
  /// In en, this message translates to:
  /// **'Halfway nudge'**
  String get notifyHalfway;

  /// No description provided for @notifyHalfwaySub.
  ///
  /// In en, this message translates to:
  /// **'A little boost in the middle of a fast'**
  String get notifyHalfwaySub;

  /// No description provided for @notifyStart.
  ///
  /// In en, this message translates to:
  /// **'Time-to-fast reminder'**
  String get notifyStart;

  /// No description provided for @notifyStartSub.
  ///
  /// In en, this message translates to:
  /// **'When your eating window ends'**
  String get notifyStartSub;

  /// No description provided for @notifCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Fast complete 🎉'**
  String get notifCompleteTitle;

  /// No description provided for @notifCompleteBody.
  ///
  /// In en, this message translates to:
  /// **'You reached your {goal} goal. End your fast whenever you\'re ready.'**
  String notifCompleteBody(String goal);

  /// No description provided for @notifHalfwayTitle.
  ///
  /// In en, this message translates to:
  /// **'Halfway there 💪'**
  String get notifHalfwayTitle;

  /// No description provided for @notifHalfwayBody.
  ///
  /// In en, this message translates to:
  /// **'{done} done, {left} to go. You\'ve got this.'**
  String notifHalfwayBody(String done, String left);

  /// No description provided for @notifStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to start your fast'**
  String get notifStartTitle;

  /// No description provided for @notifStartBody.
  ///
  /// In en, this message translates to:
  /// **'Your {plan} eating window has closed. Tap to start the timer.'**
  String notifStartBody(String plan);

  /// No description provided for @onboarding1Title.
  ///
  /// In en, this message translates to:
  /// **'Fasting, made simple'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Body.
  ///
  /// In en, this message translates to:
  /// **'Start a fast with one tap and watch your progress ring fill up.'**
  String get onboarding1Body;

  /// No description provided for @onboarding2Title.
  ///
  /// In en, this message translates to:
  /// **'Find your window'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Body.
  ///
  /// In en, this message translates to:
  /// **'13:11, 16:8, 18:6 or one meal a day. Switch plans anytime.'**
  String get onboarding2Body;

  /// No description provided for @onboarding3Title.
  ///
  /// In en, this message translates to:
  /// **'Gentle reminders'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Body.
  ///
  /// In en, this message translates to:
  /// **'We\'ll let you know when your fast is complete. Your data stays on your device.'**
  String get onboarding3Body;

  /// No description provided for @paywallF1.
  ///
  /// In en, this message translates to:
  /// **'All plans: 18:6, 20:4 and OMAD'**
  String get paywallF1;

  /// No description provided for @paywallF2.
  ///
  /// In en, this message translates to:
  /// **'Custom fasting hours'**
  String get paywallF2;

  /// No description provided for @paywallF3.
  ///
  /// In en, this message translates to:
  /// **'Full history and stats'**
  String get paywallF3;

  /// No description provided for @paywallF4.
  ///
  /// In en, this message translates to:
  /// **'No ads'**
  String get paywallF4;

  /// No description provided for @reminderBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked for this app'**
  String get reminderBlocked;

  /// No description provided for @reminderNeedsPermission.
  ///
  /// In en, this message translates to:
  /// **'Fasting alerts need notifications. Allow them when your phone asks.'**
  String get reminderNeedsPermission;

  /// No description provided for @notificationsOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off'**
  String get notificationsOffTitle;

  /// No description provided for @notificationsOffAndroid.
  ///
  /// In en, this message translates to:
  /// **'Your phone won\'t ask again. To get fasting alerts, allow notifications in Settings › Apps › {app} › Notifications.'**
  String notificationsOffAndroid(String app);

  /// No description provided for @notificationsOffIos.
  ///
  /// In en, this message translates to:
  /// **'Your phone won\'t ask again. To get fasting alerts, allow notifications in Settings › {app} › Notifications.'**
  String notificationsOffIos(String app);

  /// No description provided for @fastStartedNoAlerts.
  ///
  /// In en, this message translates to:
  /// **'Fast started. Notifications are off, so no alert at {time}.'**
  String fastStartedNoAlerts(String time);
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
