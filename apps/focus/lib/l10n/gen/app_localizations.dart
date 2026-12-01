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
  /// **'Tempo'**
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

  /// No description provided for @phaseFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get phaseFocus;

  /// No description provided for @phaseShortBreak.
  ///
  /// In en, this message translates to:
  /// **'Short break'**
  String get phaseShortBreak;

  /// No description provided for @phaseLongBreak.
  ///
  /// In en, this message translates to:
  /// **'Long break'**
  String get phaseLongBreak;

  /// No description provided for @titleReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to focus?'**
  String get titleReady;

  /// No description provided for @titleFocusing.
  ///
  /// In en, this message translates to:
  /// **'In the zone'**
  String get titleFocusing;

  /// No description provided for @titleOnBreak.
  ///
  /// In en, this message translates to:
  /// **'Break time'**
  String get titleOnBreak;

  /// No description provided for @titleBreakNext.
  ///
  /// In en, this message translates to:
  /// **'Time for a break'**
  String get titleBreakNext;

  /// No description provided for @titlePaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get titlePaused;

  /// No description provided for @startFocus.
  ///
  /// In en, this message translates to:
  /// **'Start focus'**
  String get startFocus;

  /// No description provided for @startBreak.
  ///
  /// In en, this message translates to:
  /// **'Start break'**
  String get startBreak;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @skipBreak.
  ///
  /// In en, this message translates to:
  /// **'Skip break'**
  String get skipBreak;

  /// No description provided for @pausedLabel.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get pausedLabel;

  /// No description provided for @endsAt.
  ///
  /// In en, this message translates to:
  /// **'Ends at {time}'**
  String endsAt(String time);

  /// No description provided for @sessionOfSet.
  ///
  /// In en, this message translates to:
  /// **'Session {number} of {total}'**
  String sessionOfSet(int number, int total);

  /// No description provided for @setProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String setProgress(int done, int total);

  /// No description provided for @setDone.
  ///
  /// In en, this message translates to:
  /// **'Set complete 🎉'**
  String get setDone;

  /// No description provided for @shortBreakHint.
  ///
  /// In en, this message translates to:
  /// **'Stand up, stretch, look out of the window.'**
  String get shortBreakHint;

  /// No description provided for @longBreakHint.
  ///
  /// In en, this message translates to:
  /// **'Set complete. Take a proper rest, you\'ve earned it.'**
  String get longBreakHint;

  /// No description provided for @stopTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop this session?'**
  String get stopTitle;

  /// No description provided for @skipTitle.
  ///
  /// In en, this message translates to:
  /// **'Skip to the break?'**
  String get skipTitle;

  /// No description provided for @endEarlyBody.
  ///
  /// In en, this message translates to:
  /// **'The {time} you focused will be saved as stopped early.'**
  String endEarlyBody(String time);

  /// No description provided for @endEarlyNothingBody.
  ///
  /// In en, this message translates to:
  /// **'Less than a minute in, so nothing will be saved.'**
  String get endEarlyNothingBody;

  /// No description provided for @savedPartial.
  ///
  /// In en, this message translates to:
  /// **'Saved {time} of focus'**
  String savedPartial(String time);

  /// No description provided for @focusDoneToast.
  ///
  /// In en, this message translates to:
  /// **'Session done ✓ Time for a break.'**
  String get focusDoneToast;

  /// No description provided for @focusDoneBreakToast.
  ///
  /// In en, this message translates to:
  /// **'Session done ✓ Your {minutes}-minute break has started.'**
  String focusDoneBreakToast(int minutes);

  /// No description provided for @breakOverToast.
  ///
  /// In en, this message translates to:
  /// **'Break\'s over. Ready for the next one?'**
  String get breakOverToast;

  /// No description provided for @backToFocusToast.
  ///
  /// In en, this message translates to:
  /// **'Back to focus 💪'**
  String get backToFocusToast;

  /// No description provided for @goalReachedToast.
  ///
  /// In en, this message translates to:
  /// **'Daily goal reached! 🎉'**
  String get goalReachedToast;

  /// No description provided for @awayTitle.
  ///
  /// In en, this message translates to:
  /// **'While you were away'**
  String get awayTitle;

  /// No description provided for @awayFocusDone.
  ///
  /// In en, this message translates to:
  /// **'Focus session done at {time} ({length})'**
  String awayFocusDone(String time, String length);

  /// No description provided for @awayBreakDone.
  ///
  /// In en, this message translates to:
  /// **'{phase} over at {time}'**
  String awayBreakDone(String phase, String time);

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @goalProgress.
  ///
  /// In en, this message translates to:
  /// **'{goal, plural, =1{{done} of 1 session} other{{done} of {goal} sessions}}'**
  String goalProgress(int done, int goal);

  /// No description provided for @toGoal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more to reach your goal} other{{count} more to reach your goal}}'**
  String toGoal(int count);

  /// No description provided for @goalReachedLine.
  ///
  /// In en, this message translates to:
  /// **'Daily goal reached 🎉'**
  String get goalReachedLine;

  /// No description provided for @focused.
  ///
  /// In en, this message translates to:
  /// **'focused'**
  String get focused;

  /// No description provided for @focusedTime.
  ///
  /// In en, this message translates to:
  /// **'{time} focused'**
  String focusedTime(String time);

  /// No description provided for @streakTooltip.
  ///
  /// In en, this message translates to:
  /// **'Days in a row on goal'**
  String get streakTooltip;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String days(int count);

  /// No description provided for @sessions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No sessions} =1{1 session} other{{count} sessions}}'**
  String sessions(int count);

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(int minutes);

  /// No description provided for @hoursShort.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String hoursShort(int hours);

  /// No description provided for @durationHm.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationHm(int hours, int minutes);

  /// No description provided for @whatAreYouWorkingOn.
  ///
  /// In en, this message translates to:
  /// **'What are you working on?'**
  String get whatAreYouWorkingOn;

  /// No description provided for @noLabel.
  ///
  /// In en, this message translates to:
  /// **'No label'**
  String get noLabel;

  /// No description provided for @addLabel.
  ///
  /// In en, this message translates to:
  /// **'Add a label'**
  String get addLabel;

  /// No description provided for @labelWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get labelWork;

  /// No description provided for @labelStudy.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get labelStudy;

  /// No description provided for @labelReading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get labelReading;

  /// No description provided for @labelWriting.
  ///
  /// In en, this message translates to:
  /// **'Writing'**
  String get labelWriting;

  /// No description provided for @labelCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get labelCode;

  /// No description provided for @labelCreative.
  ///
  /// In en, this message translates to:
  /// **'Creative'**
  String get labelCreative;

  /// No description provided for @newLabel.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newLabel;

  /// No description provided for @newLabelTitle.
  ///
  /// In en, this message translates to:
  /// **'New label'**
  String get newLabelTitle;

  /// No description provided for @labelNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Thesis, Spanish, Guitar'**
  String get labelNameHint;

  /// No description provided for @createLabel.
  ///
  /// In en, this message translates to:
  /// **'Create label'**
  String get createLabel;

  /// No description provided for @labelCreated.
  ///
  /// In en, this message translates to:
  /// **'Label “{name}” added'**
  String labelCreated(String name);

  /// No description provided for @manageLabels.
  ///
  /// In en, this message translates to:
  /// **'Labels'**
  String get manageLabels;

  /// No description provided for @labelsSub.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Built-in labels, add your own} =1{Built-in + 1 of your own} other{Built-in + {count} of your own}}'**
  String labelsSub(int count);

  /// No description provided for @yourLabels.
  ///
  /// In en, this message translates to:
  /// **'Your labels'**
  String get yourLabels;

  /// No description provided for @builtInLabels.
  ///
  /// In en, this message translates to:
  /// **'Built-in'**
  String get builtInLabels;

  /// No description provided for @noCustomLabels.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t added any yet.'**
  String get noCustomLabels;

  /// No description provided for @freeLabelsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No free custom labels left. Unlimited with Premium.} =1{1 more custom label for free} other{{count} more custom labels for free}}'**
  String freeLabelsLeft(int count);

  /// No description provided for @deleteLabelTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String deleteLabelTitle(String name);

  /// No description provided for @deleteLabelBody.
  ///
  /// In en, this message translates to:
  /// **'Its sessions keep their time and show as no label.'**
  String get deleteLabelBody;

  /// No description provided for @labelDeleted.
  ///
  /// In en, this message translates to:
  /// **'Label deleted'**
  String get labelDeleted;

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

  /// No description provided for @addSession.
  ///
  /// In en, this message translates to:
  /// **'Add session'**
  String get addSession;

  /// No description provided for @emptyHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'No sessions yet'**
  String get emptyHistoryTitle;

  /// No description provided for @emptyHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'Finished focus sessions show up here. Focused away from your phone? Add it by hand.'**
  String get emptyHistoryBody;

  /// No description provided for @partial.
  ///
  /// In en, this message translates to:
  /// **'Stopped early'**
  String get partial;

  /// No description provided for @manualTag.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get manualTag;

  /// No description provided for @editSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit session'**
  String get editSessionTitle;

  /// No description provided for @newSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Add session'**
  String get newSessionTitle;

  /// No description provided for @newSessionHint.
  ///
  /// In en, this message translates to:
  /// **'Focused away from your phone? Log it here.'**
  String get newSessionHint;

  /// No description provided for @startedAt.
  ///
  /// In en, this message translates to:
  /// **'Started at'**
  String get startedAt;

  /// No description provided for @lengthLabel.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get lengthLabel;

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

  /// No description provided for @sessionUpdated.
  ///
  /// In en, this message translates to:
  /// **'Session updated'**
  String get sessionUpdated;

  /// No description provided for @sessionAdded.
  ///
  /// In en, this message translates to:
  /// **'Session added'**
  String get sessionAdded;

  /// No description provided for @sessionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Session deleted'**
  String get sessionDeleted;

  /// No description provided for @deleteSession.
  ///
  /// In en, this message translates to:
  /// **'Delete session'**
  String get deleteSession;

  /// No description provided for @deleteSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this session?'**
  String get deleteSessionTitle;

  /// No description provided for @deleteSessionBody.
  ///
  /// In en, this message translates to:
  /// **'Its focus time will be removed from your stats.'**
  String get deleteSessionBody;

  /// No description provided for @errorFuture.
  ///
  /// In en, this message translates to:
  /// **'That\'s in the future.'**
  String get errorFuture;

  /// No description provided for @errorTooShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{A session needs at least 1 minute.} other{A session needs at least {minutes} minutes.}}'**
  String errorTooShort(int minutes);

  /// No description provided for @errorTooLong.
  ///
  /// In en, this message translates to:
  /// **'A session can be at most {hours} hours.'**
  String errorTooLong(int hours);

  /// No description provided for @errorOverlap.
  ///
  /// In en, this message translates to:
  /// **'This overlaps another session.'**
  String get errorOverlap;

  /// No description provided for @statsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get statsTitle;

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

  /// No description provided for @statToday.
  ///
  /// In en, this message translates to:
  /// **'Focused today'**
  String get statToday;

  /// No description provided for @statTodaySessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions today'**
  String get statTodaySessions;

  /// No description provided for @statStreak.
  ///
  /// In en, this message translates to:
  /// **'Goal streak'**
  String get statStreak;

  /// No description provided for @statGoalDays.
  ///
  /// In en, this message translates to:
  /// **'Days on goal'**
  String get statGoalDays;

  /// No description provided for @statTotal.
  ///
  /// In en, this message translates to:
  /// **'Total focus'**
  String get statTotal;

  /// No description provided for @statAverage.
  ///
  /// In en, this message translates to:
  /// **'Daily average'**
  String get statAverage;

  /// No description provided for @chartSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions per day'**
  String get chartSessions;

  /// No description provided for @chartLegend.
  ///
  /// In en, this message translates to:
  /// **'Dashed line: your goal of {goal} a day'**
  String chartLegend(int goal);

  /// No description provided for @chartLegendWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly averages · dashed line: your goal of {goal} a day'**
  String chartLegendWeekly(int goal);

  /// No description provided for @byLabelTitle.
  ///
  /// In en, this message translates to:
  /// **'Focus by label'**
  String get byLabelTitle;

  /// No description provided for @byLabelEmpty.
  ///
  /// In en, this message translates to:
  /// **'No focus in this range yet.'**
  String get byLabelEmpty;

  /// No description provided for @bestHoursTitle.
  ///
  /// In en, this message translates to:
  /// **'Your best hours'**
  String get bestHoursTitle;

  /// No description provided for @bestHoursLine.
  ///
  /// In en, this message translates to:
  /// **'You focus most between {from} and {to}.'**
  String bestHoursLine(String from, String to);

  /// No description provided for @bestHoursEmpty.
  ///
  /// In en, this message translates to:
  /// **'Finish a few sessions to see your best hours.'**
  String get bestHoursEmpty;

  /// No description provided for @bestHoursLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Find your best hours'**
  String get bestHoursLockedTitle;

  /// No description provided for @bestHoursLockedBody.
  ///
  /// In en, this message translates to:
  /// **'See when in the day you focus most, over the last 90 days.'**
  String get bestHoursLockedBody;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @emptyStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'No stats yet'**
  String get emptyStatsTitle;

  /// No description provided for @emptyStatsBody.
  ///
  /// In en, this message translates to:
  /// **'Finish your first focus session to see your week.'**
  String get emptyStatsBody;

  /// No description provided for @timerSection.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get timerSection;

  /// No description provided for @durations.
  ///
  /// In en, this message translates to:
  /// **'Session lengths'**
  String get durations;

  /// No description provided for @durationsSub.
  ///
  /// In en, this message translates to:
  /// **'Focus · short break · long break (min)'**
  String get durationsSub;

  /// No description provided for @longBreakNote.
  ///
  /// In en, this message translates to:
  /// **'A long break comes after every {count} focus sessions.'**
  String longBreakNote(int count);

  /// No description provided for @resetDurations.
  ///
  /// In en, this message translates to:
  /// **'Back to 25 / 5 / 15'**
  String get resetDurations;

  /// No description provided for @dailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get dailyGoal;

  /// No description provided for @dailyGoalSub.
  ///
  /// In en, this message translates to:
  /// **'Focus sessions a day'**
  String get dailyGoalSub;

  /// No description provided for @goalHint.
  ///
  /// In en, this message translates to:
  /// **'Four sessions is a solid morning of deep work.'**
  String get goalHint;

  /// No description provided for @goalAbout.
  ///
  /// In en, this message translates to:
  /// **'About {time} of focus'**
  String goalAbout(String time);

  /// No description provided for @autoStartBreaks.
  ///
  /// In en, this message translates to:
  /// **'Start breaks automatically'**
  String get autoStartBreaks;

  /// No description provided for @autoStartBreaksSub.
  ///
  /// In en, this message translates to:
  /// **'A break begins as soon as a session ends.'**
  String get autoStartBreaksSub;

  /// No description provided for @autoStartFocus.
  ///
  /// In en, this message translates to:
  /// **'Start focus automatically'**
  String get autoStartFocus;

  /// No description provided for @autoStartFocusSub.
  ///
  /// In en, this message translates to:
  /// **'The next session begins when a break ends, while the app is open.'**
  String get autoStartFocusSub;

  /// No description provided for @alerts.
  ///
  /// In en, this message translates to:
  /// **'Session alerts'**
  String get alerts;

  /// No description provided for @alertsSub.
  ///
  /// In en, this message translates to:
  /// **'A notification when a session or break ends, even with the app closed.'**
  String get alertsSub;

  /// No description provided for @alertsBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for this app'**
  String get alertsBlocked;

  /// No description provided for @alertsNeedPermission.
  ///
  /// In en, this message translates to:
  /// **'Session alerts need notifications. Allow them when your phone asks.'**
  String get alertsNeedPermission;

  /// No description provided for @notificationsOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off'**
  String get notificationsOffTitle;

  /// No description provided for @notificationsOffAndroid.
  ///
  /// In en, this message translates to:
  /// **'Your phone won\'t ask again. To get session alerts, allow notifications in Settings › Apps › {app} › Notifications.'**
  String notificationsOffAndroid(String app);

  /// No description provided for @notificationsOffIos.
  ///
  /// In en, this message translates to:
  /// **'Your phone won\'t ask again. To get session alerts, allow notifications in Settings › {app} › Notifications.'**
  String notificationsOffIos(String app);

  /// No description provided for @silentSessionHint.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off, so no alert when time is up.'**
  String get silentSessionHint;

  /// No description provided for @allowNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allowNotifications;

  /// No description provided for @alertFocusDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Focus session done ✓'**
  String get alertFocusDoneTitle;

  /// No description provided for @alertGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily goal reached! 🎉'**
  String get alertGoalTitle;

  /// No description provided for @alertProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {goal} today.'**
  String alertProgress(int done, int goal);

  /// No description provided for @alertSessionsToday.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 session today.} other{{count} sessions today.}}'**
  String alertSessionsToday(int count);

  /// No description provided for @alertBreakStarted.
  ///
  /// In en, this message translates to:
  /// **'Your {minutes}-minute break has started.'**
  String alertBreakStarted(int minutes);

  /// No description provided for @alertBreakNext.
  ///
  /// In en, this message translates to:
  /// **'Time for a {minutes}-minute break.'**
  String alertBreakNext(int minutes);

  /// No description provided for @alertLongBreakStarted.
  ///
  /// In en, this message translates to:
  /// **'Set complete: enjoy a {minutes}-minute break.'**
  String alertLongBreakStarted(int minutes);

  /// No description provided for @alertLongBreakNext.
  ///
  /// In en, this message translates to:
  /// **'Set complete: time for a {minutes}-minute break.'**
  String alertLongBreakNext(int minutes);

  /// No description provided for @alertBreakDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Break\'s over'**
  String get alertBreakDoneTitle;

  /// No description provided for @alertBreakDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Ready for the next focus session?'**
  String get alertBreakDoneBody;

  /// No description provided for @onboarding1Title.
  ///
  /// In en, this message translates to:
  /// **'Focus in short sprints'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Body.
  ///
  /// In en, this message translates to:
  /// **'25 minutes of focus, then a short break. Simple, and it works.'**
  String get onboarding1Body;

  /// No description provided for @onboarding2Title.
  ///
  /// In en, this message translates to:
  /// **'See where your time goes'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Body.
  ///
  /// In en, this message translates to:
  /// **'Label your sessions, set a daily goal and keep your streak going.'**
  String get onboarding2Body;

  /// No description provided for @onboarding3Title.
  ///
  /// In en, this message translates to:
  /// **'We\'ll tell you when'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Body.
  ///
  /// In en, this message translates to:
  /// **'A gentle alert when a session or a break ends, even with the app closed.'**
  String get onboarding3Body;

  /// No description provided for @paywallF1.
  ///
  /// In en, this message translates to:
  /// **'Your own focus and break lengths'**
  String get paywallF1;

  /// No description provided for @paywallF2.
  ///
  /// In en, this message translates to:
  /// **'Unlimited custom labels'**
  String get paywallF2;

  /// No description provided for @paywallF3.
  ///
  /// In en, this message translates to:
  /// **'30 and 90-day stats + your best hours'**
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
