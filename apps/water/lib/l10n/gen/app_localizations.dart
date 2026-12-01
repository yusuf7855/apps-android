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
  /// **'Drop'**
  String get appTitle;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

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

  /// No description provided for @headline.
  ///
  /// In en, this message translates to:
  /// **'Stay hydrated'**
  String get headline;

  /// No description provided for @ofGoal.
  ///
  /// In en, this message translates to:
  /// **'of {goal}'**
  String ofGoal(String goal);

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'{amount} to go'**
  String remaining(String amount);

  /// No description provided for @goalReached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached! 🎉'**
  String get goalReached;

  /// No description provided for @goalReachedToast.
  ///
  /// In en, this message translates to:
  /// **'Daily goal reached! Your body thanks you 💧'**
  String get goalReachedToast;

  /// No description provided for @quickAdd.
  ///
  /// In en, this message translates to:
  /// **'Quick add'**
  String get quickAdd;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @todayLog.
  ///
  /// In en, this message translates to:
  /// **'Today\'s log'**
  String get todayLog;

  /// No description provided for @emptyLog.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged yet today. Start with a glass of water!'**
  String get emptyLog;

  /// No description provided for @entryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted'**
  String get entryDeleted;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @addAmount.
  ///
  /// In en, this message translates to:
  /// **'Add {amount}'**
  String addAmount(String amount);

  /// No description provided for @drink.
  ///
  /// In en, this message translates to:
  /// **'Drink'**
  String get drink;

  /// No description provided for @drinkWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get drinkWater;

  /// No description provided for @drinkTea.
  ///
  /// In en, this message translates to:
  /// **'Tea'**
  String get drinkTea;

  /// No description provided for @drinkCoffee.
  ///
  /// In en, this message translates to:
  /// **'Coffee'**
  String get drinkCoffee;

  /// No description provided for @drinkJuice.
  ///
  /// In en, this message translates to:
  /// **'Juice'**
  String get drinkJuice;

  /// No description provided for @drinkMilk.
  ///
  /// In en, this message translates to:
  /// **'Milk'**
  String get drinkMilk;

  /// No description provided for @drinkSparkling.
  ///
  /// In en, this message translates to:
  /// **'Sparkling'**
  String get drinkSparkling;

  /// No description provided for @lockedDrink.
  ///
  /// In en, this message translates to:
  /// **'Premium drink'**
  String get lockedDrink;

  /// No description provided for @unlockDrinks.
  ///
  /// In en, this message translates to:
  /// **'Watch an ad: all drinks for 24 h'**
  String get unlockDrinks;

  /// No description provided for @drinksUnlocked.
  ///
  /// In en, this message translates to:
  /// **'All drinks unlocked for 24 hours!'**
  String get drinksUnlocked;

  /// No description provided for @cupSizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Cup size'**
  String get cupSizeTitle;

  /// No description provided for @cupSizeHint.
  ///
  /// In en, this message translates to:
  /// **'Choose how much this quick-add button logs.'**
  String get cupSizeHint;

  /// No description provided for @cupSizesReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to default sizes'**
  String get cupSizesReset;

  /// No description provided for @editEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get editEntry;

  /// No description provided for @entryTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get entryTime;

  /// No description provided for @entryUpdated.
  ///
  /// In en, this message translates to:
  /// **'Entry updated'**
  String get entryUpdated;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @lastSevenDays.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get lastSevenDays;

  /// No description provided for @average.
  ///
  /// In en, this message translates to:
  /// **'Daily average'**
  String get average;

  /// No description provided for @goalDays.
  ///
  /// In en, this message translates to:
  /// **'Goal days (30 d)'**
  String get goalDays;

  /// No description provided for @streak.
  ///
  /// In en, this message translates to:
  /// **'Goal streak'**
  String get streak;

  /// No description provided for @bestDay.
  ///
  /// In en, this message translates to:
  /// **'Best day'**
  String get bestDay;

  /// No description provided for @trendTitle.
  ///
  /// In en, this message translates to:
  /// **'30-day trend'**
  String get trendTitle;

  /// No description provided for @unlockStats.
  ///
  /// In en, this message translates to:
  /// **'Unlock the full history with Premium'**
  String get unlockStats;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String days(int count);

  /// No description provided for @hydrationSection.
  ///
  /// In en, this message translates to:
  /// **'Hydration'**
  String get hydrationSection;

  /// No description provided for @dailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get dailyGoal;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @remindersSub.
  ///
  /// In en, this message translates to:
  /// **'Every {hours} h, {start}–{end}'**
  String remindersSub(int hours, String start, String end);

  /// No description provided for @interval.
  ///
  /// In en, this message translates to:
  /// **'Interval'**
  String get interval;

  /// No description provided for @everyHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every hour} other{Every {count} hours}}'**
  String everyHours(int count);

  /// No description provided for @startTime.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get startTime;

  /// No description provided for @endTime.
  ///
  /// In en, this message translates to:
  /// **'Until'**
  String get endTime;

  /// No description provided for @goalCalcTitle.
  ///
  /// In en, this message translates to:
  /// **'Personalize your goal'**
  String get goalCalcTitle;

  /// No description provided for @goalCalcBody.
  ///
  /// In en, this message translates to:
  /// **'Tell us your weight and we\'ll suggest a healthy daily goal.'**
  String get goalCalcBody;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weight;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'I exercise regularly'**
  String get active;

  /// No description provided for @suggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested: {amount}'**
  String suggested(String amount);

  /// No description provided for @useGoal.
  ///
  /// In en, this message translates to:
  /// **'Use this goal'**
  String get useGoal;

  /// No description provided for @setGoal.
  ///
  /// In en, this message translates to:
  /// **'Set goal'**
  String get setGoal;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Drop 💧'**
  String get reminderTitle;

  /// No description provided for @reminder1.
  ///
  /// In en, this message translates to:
  /// **'Time for a glass of water.'**
  String get reminder1;

  /// No description provided for @reminder2.
  ///
  /// In en, this message translates to:
  /// **'Your body will thank you. Take a few sips!'**
  String get reminder2;

  /// No description provided for @reminder3.
  ///
  /// In en, this message translates to:
  /// **'Stay sharp: water helps you focus.'**
  String get reminder3;

  /// No description provided for @reminderRemaining.
  ///
  /// In en, this message translates to:
  /// **'{amount} left to reach today\'s goal.'**
  String reminderRemaining(String amount);

  /// No description provided for @onboarding1Title.
  ///
  /// In en, this message translates to:
  /// **'Drink more, feel better'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Body.
  ///
  /// In en, this message translates to:
  /// **'Hydration boosts energy, focus and mood. Drop makes it effortless.'**
  String get onboarding1Body;

  /// No description provided for @onboarding2Title.
  ///
  /// In en, this message translates to:
  /// **'Log in one tap'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Body.
  ///
  /// In en, this message translates to:
  /// **'Quick-add your usual glass or bottle and watch the wave rise.'**
  String get onboarding2Body;

  /// No description provided for @onboarding3Title.
  ///
  /// In en, this message translates to:
  /// **'Gentle reminders'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Body.
  ///
  /// In en, this message translates to:
  /// **'Get a friendly nudge during the day — never after you hit your goal.'**
  String get onboarding3Body;

  /// No description provided for @paywallF1.
  ///
  /// In en, this message translates to:
  /// **'All drink types'**
  String get paywallF1;

  /// No description provided for @paywallF2.
  ///
  /// In en, this message translates to:
  /// **'No ads'**
  String get paywallF2;

  /// No description provided for @paywallF3.
  ///
  /// In en, this message translates to:
  /// **'Full history & trends'**
  String get paywallF3;

  /// No description provided for @paywallF4.
  ///
  /// In en, this message translates to:
  /// **'Support an independent developer'**
  String get paywallF4;

  /// No description provided for @quickAddHint.
  ///
  /// In en, this message translates to:
  /// **'Long-press a cup to change its size'**
  String get quickAddHint;

  /// No description provided for @paywallF5.
  ///
  /// In en, this message translates to:
  /// **'Your own cup sizes'**
  String get paywallF5;

  /// No description provided for @reminderBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked for this app'**
  String get reminderBlocked;

  /// No description provided for @reminderNeedsPermission.
  ///
  /// In en, this message translates to:
  /// **'Reminders need notifications. Allow them when your phone asks.'**
  String get reminderNeedsPermission;

  /// No description provided for @notificationsOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off'**
  String get notificationsOffTitle;

  /// No description provided for @notificationsOffAndroid.
  ///
  /// In en, this message translates to:
  /// **'Your phone won\'t ask again. To get reminders, allow notifications in Settings › Apps › {app} › Notifications.'**
  String notificationsOffAndroid(String app);

  /// No description provided for @notificationsOffIos.
  ///
  /// In en, this message translates to:
  /// **'Your phone won\'t ask again. To get reminders, allow notifications in Settings › {app} › Notifications.'**
  String notificationsOffIos(String app);

  /// No description provided for @reminderWindowInvalid.
  ///
  /// In en, this message translates to:
  /// **'The start must be before the end.'**
  String get reminderWindowInvalid;

  /// No description provided for @entryTimeFuture.
  ///
  /// In en, this message translates to:
  /// **'That time hasn\'t come yet.'**
  String get entryTimeFuture;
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
