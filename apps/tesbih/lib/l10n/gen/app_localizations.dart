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
  /// **'Tasbih'**
  String get appTitle;

  /// No description provided for @navCounter.
  ///
  /// In en, this message translates to:
  /// **'Tasbih'**
  String get navCounter;

  /// No description provided for @navDhikr.
  ///
  /// In en, this message translates to:
  /// **'Dhikr'**
  String get navDhikr;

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

  /// No description provided for @todayOfGoal.
  ///
  /// In en, this message translates to:
  /// **'{count} / {goal}'**
  String todayOfGoal(String count, String goal);

  /// No description provided for @streakChip.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1-day streak} other{{count}-day streak}}'**
  String streakChip(int count);

  /// No description provided for @ramadanDay.
  ///
  /// In en, this message translates to:
  /// **'Ramadan · day {day}'**
  String ramadanDay(int day);

  /// No description provided for @changeDhikr.
  ///
  /// In en, this message translates to:
  /// **'Change dhikr'**
  String get changeDhikr;

  /// No description provided for @chooseDhikr.
  ///
  /// In en, this message translates to:
  /// **'Choose a dhikr'**
  String get chooseDhikr;

  /// No description provided for @tapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere here to count'**
  String get tapHint;

  /// No description provided for @tapAreaLabel.
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get tapAreaLabel;

  /// No description provided for @roundLabel.
  ///
  /// In en, this message translates to:
  /// **'Round {round}'**
  String roundLabel(int round);

  /// No description provided for @targetReached.
  ///
  /// In en, this message translates to:
  /// **'Target reached · May Allah accept it'**
  String get targetReached;

  /// No description provided for @undoTooltip.
  ///
  /// In en, this message translates to:
  /// **'Undo last count'**
  String get undoTooltip;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @resetTitle.
  ///
  /// In en, this message translates to:
  /// **'Start {name} from zero?'**
  String resetTitle(String name);

  /// No description provided for @resetBody.
  ///
  /// In en, this message translates to:
  /// **'What you counted today stays in your stats.'**
  String get resetBody;

  /// No description provided for @targetChip.
  ///
  /// In en, this message translates to:
  /// **'Target {target}'**
  String targetChip(String target);

  /// No description provided for @targetTitle.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get targetTitle;

  /// No description provided for @targetBody.
  ///
  /// In en, this message translates to:
  /// **'A round ends at the target, and the count goes on into the next one.'**
  String get targetBody;

  /// No description provided for @endless.
  ///
  /// In en, this message translates to:
  /// **'No target'**
  String get endless;

  /// No description provided for @endlessBody.
  ///
  /// In en, this message translates to:
  /// **'Counts on and on, in rounds of 33.'**
  String get endlessBody;

  /// No description provided for @customTarget.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get customTarget;

  /// No description provided for @customTargetHint.
  ///
  /// In en, this message translates to:
  /// **'1 to 9999'**
  String get customTargetHint;

  /// No description provided for @numberTooLow.
  ///
  /// In en, this message translates to:
  /// **'Must be at least 1'**
  String get numberTooLow;

  /// No description provided for @numberTooHigh.
  ///
  /// In en, this message translates to:
  /// **'At most {max}'**
  String numberTooHigh(String max);

  /// No description provided for @guidedShort.
  ///
  /// In en, this message translates to:
  /// **'After prayer'**
  String get guidedShort;

  /// No description provided for @guidedTitle.
  ///
  /// In en, this message translates to:
  /// **'After-prayer tasbihat'**
  String get guidedTitle;

  /// No description provided for @guidedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'SubhanAllah, Alhamdulillah and Allahu Akbar, 33 each, then the closing words'**
  String get guidedSubtitle;

  /// No description provided for @guidedStep.
  ///
  /// In en, this message translates to:
  /// **'{step} of {steps}'**
  String guidedStep(int step, int steps);

  /// No description provided for @guidedClosing.
  ///
  /// In en, this message translates to:
  /// **'To complete the hundred'**
  String get guidedClosing;

  /// No description provided for @guidedAccept.
  ///
  /// In en, this message translates to:
  /// **'May Allah accept it'**
  String get guidedAccept;

  /// No description provided for @guidedAgain.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get guidedAgain;

  /// No description provided for @dhikrTitle.
  ///
  /// In en, this message translates to:
  /// **'Dhikr'**
  String get dhikrTitle;

  /// No description provided for @presetsSection.
  ///
  /// In en, this message translates to:
  /// **'Dhikr'**
  String get presetsSection;

  /// No description provided for @customSection.
  ///
  /// In en, this message translates to:
  /// **'Your own'**
  String get customSection;

  /// No description provided for @counting.
  ///
  /// In en, this message translates to:
  /// **'Counting'**
  String get counting;

  /// No description provided for @countToday.
  ///
  /// In en, this message translates to:
  /// **'{count} today'**
  String countToday(String count);

  /// No description provided for @ramadanTitle.
  ///
  /// In en, this message translates to:
  /// **'Dhikr for Ramadan'**
  String get ramadanTitle;

  /// No description provided for @ramadanBody.
  ///
  /// In en, this message translates to:
  /// **'A prayer for the nights of Ramadan, especially Laylat al-Qadr.'**
  String get ramadanBody;

  /// No description provided for @countThis.
  ///
  /// In en, this message translates to:
  /// **'Count it'**
  String get countThis;

  /// No description provided for @addCustom.
  ///
  /// In en, this message translates to:
  /// **'Add your own dhikr'**
  String get addCustom;

  /// No description provided for @customFreeLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No free custom dhikr left} =1{1 free custom dhikr left} other{{count} free custom dhikr left}}'**
  String customFreeLeft(int count);

  /// No description provided for @customEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add a dhikr of your own: a name, its Arabic if you like, and a target.'**
  String get customEmptyBody;

  /// No description provided for @newDhikr.
  ///
  /// In en, this message translates to:
  /// **'New dhikr'**
  String get newDhikr;

  /// No description provided for @editDhikr.
  ///
  /// In en, this message translates to:
  /// **'Edit dhikr'**
  String get editDhikr;

  /// No description provided for @dhikrName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get dhikrName;

  /// No description provided for @dhikrNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ya Latif'**
  String get dhikrNameHint;

  /// No description provided for @dhikrArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic (optional)'**
  String get dhikrArabic;

  /// No description provided for @dhikrArabicHint.
  ///
  /// In en, this message translates to:
  /// **'Arabic text'**
  String get dhikrArabicHint;

  /// No description provided for @deleteDhikr.
  ///
  /// In en, this message translates to:
  /// **'Delete dhikr'**
  String get deleteDhikr;

  /// No description provided for @deleteDhikrTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String deleteDhikrTitle(String name);

  /// No description provided for @deleteDhikrBody.
  ///
  /// In en, this message translates to:
  /// **'What you counted stays in your stats.'**
  String get deleteDhikrBody;

  /// No description provided for @dhikrAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added'**
  String dhikrAdded(String name);

  /// No description provided for @dhikrDeleted.
  ///
  /// In en, this message translates to:
  /// **'Dhikr deleted'**
  String get dhikrDeleted;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @statsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get statsTitle;

  /// No description provided for @goalLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more to your daily goal} other{{count} more to your daily goal}}'**
  String goalLeft(int count);

  /// No description provided for @goalReached.
  ///
  /// In en, this message translates to:
  /// **'Daily goal reached'**
  String get goalReached;

  /// No description provided for @goalReachedToast.
  ///
  /// In en, this message translates to:
  /// **'Daily goal reached · May Allah accept it'**
  String get goalReachedToast;

  /// No description provided for @streakTile.
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get streakTile;

  /// No description provided for @bestStreakTile.
  ///
  /// In en, this message translates to:
  /// **'Best streak'**
  String get bestStreakTile;

  /// No description provided for @lifetimeTile.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get lifetimeTile;

  /// No description provided for @rangeTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get rangeTotal;

  /// No description provided for @dailyAverage.
  ///
  /// In en, this message translates to:
  /// **'Daily average'**
  String get dailyAverage;

  /// No description provided for @activeDays.
  ///
  /// In en, this message translates to:
  /// **'Days with dhikr'**
  String get activeDays;

  /// No description provided for @bestDay.
  ///
  /// In en, this message translates to:
  /// **'Best day'**
  String get bestDay;

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String daysCount(int count);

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

  /// No description provided for @chartLegend.
  ///
  /// In en, this message translates to:
  /// **'Dashed line: your daily goal'**
  String get chartLegend;

  /// No description provided for @byDhikr.
  ///
  /// In en, this message translates to:
  /// **'By dhikr'**
  String get byDhikr;

  /// No description provided for @otherDhikr.
  ///
  /// In en, this message translates to:
  /// **'Deleted dhikr'**
  String get otherDhikr;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @historyLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your full history is in Premium'**
  String get historyLockedTitle;

  /// No description provided for @historyLockedBody.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Free shows today.} other{Free shows the last {days} days.}}'**
  String historyLockedBody(int days);

  /// No description provided for @rangeLockedBody.
  ///
  /// In en, this message translates to:
  /// **'30-day stats come with Premium.'**
  String get rangeLockedBody;

  /// No description provided for @emptyStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing counted yet'**
  String get emptyStatsTitle;

  /// No description provided for @emptyStatsBody.
  ///
  /// In en, this message translates to:
  /// **'Your days, streak and totals show up here once you start counting.'**
  String get emptyStatsBody;

  /// No description provided for @themesTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasbih themes'**
  String get themesTitle;

  /// No description provided for @themesBody.
  ///
  /// In en, this message translates to:
  /// **'Light and dark follow your phone.'**
  String get themesBody;

  /// No description provided for @themesPremiumNote.
  ///
  /// In en, this message translates to:
  /// **'The bead themes come with Premium.'**
  String get themesPremiumNote;

  /// No description provided for @themeInUse.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get themeInUse;

  /// No description provided for @paletteClassic.
  ///
  /// In en, this message translates to:
  /// **'Rose gold'**
  String get paletteClassic;

  /// No description provided for @paletteOlive.
  ///
  /// In en, this message translates to:
  /// **'Olive wood'**
  String get paletteOlive;

  /// No description provided for @paletteNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get paletteNight;

  /// No description provided for @paletteRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get paletteRose;

  /// No description provided for @paletteEmerald.
  ///
  /// In en, this message translates to:
  /// **'Emerald'**
  String get paletteEmerald;

  /// No description provided for @tesbihSection.
  ///
  /// In en, this message translates to:
  /// **'Tasbih'**
  String get tesbihSection;

  /// No description provided for @dailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get dailyGoal;

  /// No description provided for @dailyGoalSub.
  ///
  /// In en, this message translates to:
  /// **'The ring on the counter fills up toward it'**
  String get dailyGoalSub;

  /// No description provided for @goalBody.
  ///
  /// In en, this message translates to:
  /// **'Every count adds up, whatever the dhikr.'**
  String get goalBody;

  /// No description provided for @themeSetting.
  ///
  /// In en, this message translates to:
  /// **'Tasbih theme'**
  String get themeSetting;

  /// No description provided for @clickSound.
  ///
  /// In en, this message translates to:
  /// **'Click sound'**
  String get clickSound;

  /// No description provided for @clickSoundSub.
  ///
  /// In en, this message translates to:
  /// **'A soft click with every count'**
  String get clickSoundSub;

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get reminder;

  /// No description provided for @reminderSub.
  ///
  /// In en, this message translates to:
  /// **'Every day at {time}'**
  String reminderSub(String time);

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get reminderTime;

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

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasbih'**
  String get reminderTitle;

  /// No description provided for @reminderBody.
  ///
  /// In en, this message translates to:
  /// **'Your dhikr for today is waiting'**
  String get reminderBody;

  /// No description provided for @onboarding1Title.
  ///
  /// In en, this message translates to:
  /// **'Count your dhikr in peace'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Body.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere on the lower half: a light touch with every count, a firmer one at the end of each round.'**
  String get onboarding1Body;

  /// No description provided for @onboarding2Title.
  ///
  /// In en, this message translates to:
  /// **'After-prayer tasbihat'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Body.
  ///
  /// In en, this message translates to:
  /// **'33 SubhanAllah, 33 Alhamdulillah, 33 Allahu Akbar: it moves on by itself.'**
  String get onboarding2Body;

  /// No description provided for @onboarding3Title.
  ///
  /// In en, this message translates to:
  /// **'A little every day'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Body.
  ///
  /// In en, this message translates to:
  /// **'A daily goal, your streak and, if you like, a gentle reminder.'**
  String get onboarding3Body;

  /// No description provided for @paywallF1.
  ///
  /// In en, this message translates to:
  /// **'Bead themes: olive wood, night, rose, emerald'**
  String get paywallF1;

  /// No description provided for @paywallF2.
  ///
  /// In en, this message translates to:
  /// **'Unlimited dhikr of your own'**
  String get paywallF2;

  /// No description provided for @paywallF3.
  ///
  /// In en, this message translates to:
  /// **'Your full history and 30-day stats'**
  String get paywallF3;

  /// No description provided for @paywallF4.
  ///
  /// In en, this message translates to:
  /// **'No ads'**
  String get paywallF4;

  /// No description provided for @dhikrSubhanallah.
  ///
  /// In en, this message translates to:
  /// **'SubhanAllah'**
  String get dhikrSubhanallah;

  /// No description provided for @dhikrSubhanallahMeaning.
  ///
  /// In en, this message translates to:
  /// **'Glory be to Allah'**
  String get dhikrSubhanallahMeaning;

  /// No description provided for @dhikrAlhamdulillah.
  ///
  /// In en, this message translates to:
  /// **'Alhamdulillah'**
  String get dhikrAlhamdulillah;

  /// No description provided for @dhikrAlhamdulillahMeaning.
  ///
  /// In en, this message translates to:
  /// **'All praise is due to Allah'**
  String get dhikrAlhamdulillahMeaning;

  /// No description provided for @dhikrAllahuakbar.
  ///
  /// In en, this message translates to:
  /// **'Allahu Akbar'**
  String get dhikrAllahuakbar;

  /// No description provided for @dhikrAllahuakbarMeaning.
  ///
  /// In en, this message translates to:
  /// **'Allah is the Greatest'**
  String get dhikrAllahuakbarMeaning;

  /// No description provided for @dhikrTahlil.
  ///
  /// In en, this message translates to:
  /// **'La ilaha illallah'**
  String get dhikrTahlil;

  /// No description provided for @dhikrTahlilMeaning.
  ///
  /// In en, this message translates to:
  /// **'There is no god but Allah'**
  String get dhikrTahlilMeaning;

  /// No description provided for @dhikrIstighfar.
  ///
  /// In en, this message translates to:
  /// **'Astaghfirullah'**
  String get dhikrIstighfar;

  /// No description provided for @dhikrIstighfarMeaning.
  ///
  /// In en, this message translates to:
  /// **'I seek forgiveness from Allah'**
  String get dhikrIstighfarMeaning;

  /// No description provided for @dhikrSalawat.
  ///
  /// In en, this message translates to:
  /// **'Allahumma salli ala sayyidina Muhammad'**
  String get dhikrSalawat;

  /// No description provided for @dhikrSalawatMeaning.
  ///
  /// In en, this message translates to:
  /// **'O Allah, send blessings upon our master Muhammad'**
  String get dhikrSalawatMeaning;

  /// No description provided for @dhikrHawqala.
  ///
  /// In en, this message translates to:
  /// **'La hawla wa la quwwata illa billah'**
  String get dhikrHawqala;

  /// No description provided for @dhikrHawqalaMeaning.
  ///
  /// In en, this message translates to:
  /// **'There is no power and no strength except with Allah'**
  String get dhikrHawqalaMeaning;

  /// No description provided for @dhikrBihamdihi.
  ///
  /// In en, this message translates to:
  /// **'SubhanAllahi wa bihamdihi'**
  String get dhikrBihamdihi;

  /// No description provided for @dhikrBihamdihiMeaning.
  ///
  /// In en, this message translates to:
  /// **'Glory be to Allah, and praise be to Him'**
  String get dhikrBihamdihiMeaning;

  /// No description provided for @dhikrAzim.
  ///
  /// In en, this message translates to:
  /// **'SubhanAllahil Azim'**
  String get dhikrAzim;

  /// No description provided for @dhikrAzimMeaning.
  ///
  /// In en, this message translates to:
  /// **'Glory be to Allah, the Magnificent'**
  String get dhikrAzimMeaning;

  /// No description provided for @dhikrHasbunallah.
  ///
  /// In en, this message translates to:
  /// **'Hasbunallahu wa ni\'mal wakil'**
  String get dhikrHasbunallah;

  /// No description provided for @dhikrHasbunallahMeaning.
  ///
  /// In en, this message translates to:
  /// **'Allah is sufficient for us, and He is the best Disposer of affairs'**
  String get dhikrHasbunallahMeaning;

  /// No description provided for @dhikrRahman.
  ///
  /// In en, this message translates to:
  /// **'Ya Rahman, ya Rahim'**
  String get dhikrRahman;

  /// No description provided for @dhikrRahmanMeaning.
  ///
  /// In en, this message translates to:
  /// **'O Most Gracious, O Most Merciful'**
  String get dhikrRahmanMeaning;

  /// No description provided for @dhikrAfw.
  ///
  /// In en, this message translates to:
  /// **'Allahumma innaka afuwwun tuhibbul afwa fa\'fu anni'**
  String get dhikrAfw;

  /// No description provided for @dhikrAfwMeaning.
  ///
  /// In en, this message translates to:
  /// **'O Allah, You are Pardoning and love to pardon, so pardon me'**
  String get dhikrAfwMeaning;

  /// No description provided for @closingTehlil.
  ///
  /// In en, this message translates to:
  /// **'La ilaha illallahu wahdahu la sharika lah, lahul mulku wa lahul hamdu wa huwa ala kulli shay\'in qadir'**
  String get closingTehlil;

  /// No description provided for @closingTehlilMeaning.
  ///
  /// In en, this message translates to:
  /// **'There is no god but Allah, alone, without partner. His is the dominion and His is the praise, and He has power over all things.'**
  String get closingTehlilMeaning;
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
