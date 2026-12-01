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

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navTimes.
  ///
  /// In en, this message translates to:
  /// **'Times'**
  String get navTimes;

  /// No description provided for @navVerses.
  ///
  /// In en, this message translates to:
  /// **'Verses'**
  String get navVerses;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @onboarding1Title.
  ///
  /// In en, this message translates to:
  /// **'Prayer times, always with you'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Body.
  ///
  /// In en, this message translates to:
  /// **'Calculated on your phone with the method your community follows — Diyanet, Muslim World League, Kemenag and more. Works offline, anywhere.'**
  String get onboarding1Body;

  /// No description provided for @onboarding2Title.
  ///
  /// In en, this message translates to:
  /// **'Never miss a prayer'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Body.
  ///
  /// In en, this message translates to:
  /// **'A gentle notification on time, a reminder before if you like, and a verse of the Quran every day.'**
  String get onboarding2Body;

  /// No description provided for @onboarding3Title.
  ///
  /// In en, this message translates to:
  /// **'A verse every day'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Body.
  ///
  /// In en, this message translates to:
  /// **'Every morning a different verse of the Quran on your lock screen, in Arabic with its meaning — and in Ramadan, one for each day of the month.'**
  String get onboarding3Body;

  /// No description provided for @paywallF1.
  ///
  /// In en, this message translates to:
  /// **'Unlimited favourite verses'**
  String get paywallF1;

  /// No description provided for @paywallF2.
  ///
  /// In en, this message translates to:
  /// **'Up to three verses a day'**
  String get paywallF2;

  /// No description provided for @paywallF3.
  ///
  /// In en, this message translates to:
  /// **'No ads'**
  String get paywallF3;

  /// No description provided for @paywallF4.
  ///
  /// In en, this message translates to:
  /// **'Support an independent app — prayer times stay free forever'**
  String get paywallF4;

  /// No description provided for @prayerFajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get prayerFajr;

  /// No description provided for @prayerSunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get prayerSunrise;

  /// No description provided for @prayerDhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get prayerDhuhr;

  /// No description provided for @prayerAsr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get prayerAsr;

  /// No description provided for @prayerMaghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get prayerIsha;

  /// No description provided for @imsakLabel.
  ///
  /// In en, this message translates to:
  /// **'Suhoor ends'**
  String get imsakLabel;

  /// No description provided for @iftarLabel.
  ///
  /// In en, this message translates to:
  /// **'Iftar'**
  String get iftarLabel;

  /// No description provided for @hijriMonths.
  ///
  /// In en, this message translates to:
  /// **'Muharram|Safar|Rabi al-Awwal|Rabi al-Thani|Jumada al-Ula|Jumada al-Akhirah|Rajab|Sha\'ban|Ramadan|Shawwal|Dhu al-Qadah|Dhu al-Hijjah'**
  String get hijriMonths;

  /// No description provided for @hijriDate.
  ///
  /// In en, this message translates to:
  /// **'{day} {month} {year}'**
  String hijriDate(int day, String month, int year);

  /// No description provided for @compassPoints.
  ///
  /// In en, this message translates to:
  /// **'N|NE|E|SE|S|SW|W|NW'**
  String get compassPoints;

  /// No description provided for @nextPrayerIn.
  ///
  /// In en, this message translates to:
  /// **'{prayer} in'**
  String nextPrayerIn(String prayer);

  /// No description provided for @iftarIn.
  ///
  /// In en, this message translates to:
  /// **'Iftar in'**
  String get iftarIn;

  /// No description provided for @imsakIn.
  ///
  /// In en, this message translates to:
  /// **'Suhoor ends in'**
  String get imsakIn;

  /// No description provided for @atTime.
  ///
  /// In en, this message translates to:
  /// **'at {time}'**
  String atTime(String time);

  /// No description provided for @changeCity.
  ///
  /// In en, this message translates to:
  /// **'Change city'**
  String get changeCity;

  /// No description provided for @nowBadge.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get nowBadge;

  /// No description provided for @notifyOn.
  ///
  /// In en, this message translates to:
  /// **'Notification on'**
  String get notifyOn;

  /// No description provided for @notifyOff.
  ///
  /// In en, this message translates to:
  /// **'Notification off'**
  String get notifyOff;

  /// No description provided for @notifyOnToast.
  ///
  /// In en, this message translates to:
  /// **'{prayer}: you\'ll be notified'**
  String notifyOnToast(String prayer);

  /// No description provided for @notifyOffToast.
  ///
  /// In en, this message translates to:
  /// **'{prayer}: no notification'**
  String notifyOffToast(String prayer);

  /// No description provided for @monthlyTimes.
  ///
  /// In en, this message translates to:
  /// **'Monthly times'**
  String get monthlyTimes;

  /// No description provided for @highLatitudeNote.
  ///
  /// In en, this message translates to:
  /// **'Fajr and Isha are estimates this season'**
  String get highLatitudeNote;

  /// No description provided for @highLatitudeTitle.
  ///
  /// In en, this message translates to:
  /// **'Times at high latitudes'**
  String get highLatitudeTitle;

  /// No description provided for @highLatitudeBody.
  ///
  /// In en, this message translates to:
  /// **'Here, around midsummer, the sky never gets fully dark, so Fajr and Isha can\'t be observed from twilight. They are estimated with a high-latitude rule (Settings). If your local mosque publishes its own timetable, follow it — you can fine-tune each time by a few minutes in Settings.'**
  String get highLatitudeBody;

  /// No description provided for @verseOfTheDay.
  ///
  /// In en, this message translates to:
  /// **'Verse of the day'**
  String get verseOfTheDay;

  /// No description provided for @ramadanVerseTitle.
  ///
  /// In en, this message translates to:
  /// **'Verse for day {day} of Ramadan'**
  String ramadanVerseTitle(int day);

  /// No description provided for @qiblaTitle.
  ///
  /// In en, this message translates to:
  /// **'Qibla'**
  String get qiblaTitle;

  /// No description provided for @qiblaSummary.
  ///
  /// In en, this message translates to:
  /// **'{degrees}° {direction} · {km} km to the Kaaba'**
  String qiblaSummary(int degrees, String direction, String km);

  /// No description provided for @qiblaDistance.
  ///
  /// In en, this message translates to:
  /// **'{km} km to the Kaaba'**
  String qiblaDistance(String km);

  /// No description provided for @qiblaHowTo.
  ///
  /// In en, this message translates to:
  /// **'The angle is measured clockwise from true north. No compass was found on this device: find north with a compass (or the sun), then face this angle.'**
  String get qiblaHowTo;

  /// No description provided for @notifPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Shall we let you know at prayer time?'**
  String get notifPromptTitle;

  /// No description provided for @notifPromptBody.
  ///
  /// In en, this message translates to:
  /// **'A notification when each time begins in {city}, and a verse in the morning. You can change each one in Settings.'**
  String notifPromptBody(String city);

  /// No description provided for @notifPromptAction.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications'**
  String get notifPromptAction;

  /// No description provided for @notifDeniedToast.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off. You can turn them on in your phone\'s settings.'**
  String get notifDeniedToast;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @exactTitle.
  ///
  /// In en, this message translates to:
  /// **'On the minute, every time'**
  String get exactTitle;

  /// No description provided for @exactBody.
  ///
  /// In en, this message translates to:
  /// **'Android may deliver notifications a few minutes late to save battery. Allow \"Alarms & reminders\" so prayer times arrive exactly on time.'**
  String get exactBody;

  /// No description provided for @exactAction.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get exactAction;

  /// No description provided for @ramadanDay.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of Ramadan'**
  String ramadanDay(int day);

  /// No description provided for @ramadanEve.
  ///
  /// In en, this message translates to:
  /// **'Ramadan starts tomorrow — first suhoor tonight'**
  String get ramadanEve;

  /// No description provided for @ramadanInDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Ramadan is tomorrow} other{Ramadan in {days} days}}'**
  String ramadanInDays(int days);

  /// No description provided for @ramadanStarts.
  ///
  /// In en, this message translates to:
  /// **'First day of fasting: {date}. Suhoor the night before.'**
  String ramadanStarts(String date);

  /// No description provided for @ramadanApproximate.
  ///
  /// In en, this message translates to:
  /// **'Expected date — may move by a day once announced'**
  String get ramadanApproximate;

  /// No description provided for @qadrTonight.
  ///
  /// In en, this message translates to:
  /// **'Tonight is Laylat al-Qadr'**
  String get qadrTonight;

  /// No description provided for @qadrNight.
  ///
  /// In en, this message translates to:
  /// **'Laylat al-Qadr (night of power) tonight'**
  String get qadrNight;

  /// No description provided for @iftarDuaTitle.
  ///
  /// In en, this message translates to:
  /// **'Dua for breaking the fast'**
  String get iftarDuaTitle;

  /// No description provided for @iftarDuaTransliteration.
  ///
  /// In en, this message translates to:
  /// **'Allāhumma laka ṣumtu wa bika āmantu wa ʿalayka tawakkaltu wa ʿalā rizqika afṭartu.'**
  String get iftarDuaTransliteration;

  /// No description provided for @iftarDuaMeaning.
  ///
  /// In en, this message translates to:
  /// **'O Allah, for You I fasted, in You I believe, in You I put my trust, and with Your provision I break my fast.'**
  String get iftarDuaMeaning;

  /// No description provided for @eidTitle.
  ///
  /// In en, this message translates to:
  /// **'Eid Mubarak'**
  String get eidTitle;

  /// No description provided for @eidBody.
  ///
  /// In en, this message translates to:
  /// **'May Allah accept your fasting and prayers. Blessed Eid to you and your loved ones.'**
  String get eidBody;

  /// No description provided for @imsakiyeTitle.
  ///
  /// In en, this message translates to:
  /// **'Imsakiye'**
  String get imsakiyeTitle;

  /// No description provided for @imsakiyeYear.
  ///
  /// In en, this message translates to:
  /// **'Ramadan {year}'**
  String imsakiyeYear(int year);

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get thisMonth;

  /// No description provided for @imsakiyeSummary.
  ///
  /// In en, this message translates to:
  /// **'First fast {start} · Eid {eid}'**
  String imsakiyeSummary(String start, String eid);

  /// No description provided for @imsakiyeFooter.
  ///
  /// In en, this message translates to:
  /// **'Stop eating at the time in the suhoor column; break your fast at iftar. Times follow your calculation method and adjustments.'**
  String get imsakiyeFooter;

  /// No description provided for @colDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get colDay;

  /// No description provided for @colHijri.
  ///
  /// In en, this message translates to:
  /// **'Hijri'**
  String get colHijri;

  /// Short column title for sunrise in the monthly timetable (about 6 letters).
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get colSunrise;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Where do you pray?'**
  String get setupTitle;

  /// No description provided for @setupBody.
  ///
  /// In en, this message translates to:
  /// **'Choose your city to see its prayer times. They are calculated on your phone — no account, no location tracking.'**
  String get setupBody;

  /// No description provided for @cityPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your city'**
  String get cityPickerTitle;

  /// No description provided for @citySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search a city or district'**
  String get citySearchHint;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get useMyLocation;

  /// No description provided for @useMyLocationHint.
  ///
  /// In en, this message translates to:
  /// **'Once, approximately — only to find your city'**
  String get useMyLocationHint;

  /// No description provided for @recentCities.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recentCities;

  /// No description provided for @popularCities.
  ///
  /// In en, this message translates to:
  /// **'Largest cities'**
  String get popularCities;

  /// No description provided for @searchResults.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get searchResults;

  /// No description provided for @noCityFound.
  ///
  /// In en, this message translates to:
  /// **'No place called \"{query}\". Try a nearby bigger city.'**
  String noCityFound(String query);

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Try again, or pick your city from the list below.'**
  String get locationDenied;

  /// No description provided for @locationOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Location services are off'**
  String get locationOffTitle;

  /// No description provided for @locationDisabledBody.
  ///
  /// In en, this message translates to:
  /// **'Location services are off on this phone. Turn them on in Settings, or simply pick your city from the list.'**
  String get locationDisabledBody;

  /// No description provided for @locationDeniedForeverBody.
  ///
  /// In en, this message translates to:
  /// **'Location access is turned off for this app. You can allow it in Settings, or simply pick your city from the list.'**
  String get locationDeniedForeverBody;

  /// No description provided for @locationFailed.
  ///
  /// In en, this message translates to:
  /// **'Your phone couldn\'t get a location just now. Pick your city from the list instead — it only takes a moment.'**
  String get locationFailed;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @versesTitle.
  ///
  /// In en, this message translates to:
  /// **'Verses'**
  String get versesTitle;

  /// No description provided for @favoritesTab.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get favoritesTab;

  /// No description provided for @allVersesTab.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allVersesTab;

  /// No description provided for @favoritesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} saved'**
  String favoritesCount(int count, int max);

  /// No description provided for @favoritesUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get favoritesUnlimited;

  /// No description provided for @favoritesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No saved verses yet'**
  String get favoritesEmptyTitle;

  /// No description provided for @favoritesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on a verse to keep it here.'**
  String get favoritesEmptyBody;

  /// No description provided for @favoritesLimit.
  ///
  /// In en, this message translates to:
  /// **'You can save {max} verses for free.'**
  String favoritesLimit(int max);

  /// No description provided for @themeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get themeAll;

  /// No description provided for @themeMercy.
  ///
  /// In en, this message translates to:
  /// **'Mercy'**
  String get themeMercy;

  /// No description provided for @themeHope.
  ///
  /// In en, this message translates to:
  /// **'Hope'**
  String get themeHope;

  /// No description provided for @themePatience.
  ///
  /// In en, this message translates to:
  /// **'Patience'**
  String get themePatience;

  /// No description provided for @themeGratitude.
  ///
  /// In en, this message translates to:
  /// **'Gratitude'**
  String get themeGratitude;

  /// No description provided for @themeDua.
  ///
  /// In en, this message translates to:
  /// **'Dua'**
  String get themeDua;

  /// No description provided for @themeRemembrance.
  ///
  /// In en, this message translates to:
  /// **'Remembrance'**
  String get themeRemembrance;

  /// No description provided for @themePrayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer'**
  String get themePrayer;

  /// No description provided for @themeTrust.
  ///
  /// In en, this message translates to:
  /// **'Trust'**
  String get themeTrust;

  /// No description provided for @themeForgiveness.
  ///
  /// In en, this message translates to:
  /// **'Forgiveness'**
  String get themeForgiveness;

  /// No description provided for @themeCharacter.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get themeCharacter;

  /// No description provided for @themeFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get themeFamily;

  /// No description provided for @themeQuran.
  ///
  /// In en, this message translates to:
  /// **'The Quran'**
  String get themeQuran;

  /// No description provided for @relatedVerses.
  ///
  /// In en, this message translates to:
  /// **'More verses: {theme}'**
  String relatedVerses(String theme);

  /// No description provided for @verseTitle.
  ///
  /// In en, this message translates to:
  /// **'Verse'**
  String get verseTitle;

  /// No description provided for @verseFavorite.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get verseFavorite;

  /// No description provided for @verseUnfavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get verseUnfavorite;

  /// No description provided for @verseSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get verseSaved;

  /// No description provided for @verseCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get verseCopy;

  /// No description provided for @verseCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get verseCopied;

  /// No description provided for @verseShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get verseShare;

  /// No description provided for @verseSourceNote.
  ///
  /// In en, this message translates to:
  /// **'Arabic: Tanzil Quran Text (Uthmani, tanzil.net, CC BY 3.0). Translations: Elmalılı Hamdi Yazır (Turkish), M. M. Pickthall (English), Kemenag RI (Indonesian).'**
  String get verseSourceNote;

  /// No description provided for @shareSources.
  ///
  /// In en, this message translates to:
  /// **'Arabic: Tanzil.net · Translation: {translator}'**
  String shareSources(String translator);

  /// No description provided for @translatorYazir.
  ///
  /// In en, this message translates to:
  /// **'Elmalılı Hamdi Yazır'**
  String get translatorYazir;

  /// No description provided for @translatorPickthall.
  ///
  /// In en, this message translates to:
  /// **'M. M. Pickthall'**
  String get translatorPickthall;

  /// No description provided for @translatorKemenag.
  ///
  /// In en, this message translates to:
  /// **'Kemenag RI'**
  String get translatorKemenag;

  /// No description provided for @settingsTimes.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get settingsTimes;

  /// No description provided for @settingsCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get settingsCity;

  /// No description provided for @settingsCityNone.
  ///
  /// In en, this message translates to:
  /// **'Not chosen'**
  String get settingsCityNone;

  /// No description provided for @settingsMethod.
  ///
  /// In en, this message translates to:
  /// **'Calculation method'**
  String get settingsMethod;

  /// No description provided for @methodHint.
  ///
  /// In en, this message translates to:
  /// **'Fajr / Isha angles. Choose what your mosque or community follows.'**
  String get methodHint;

  /// No description provided for @settingsAsr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get settingsAsr;

  /// No description provided for @madhabStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard (Shafi\'i, Maliki, Hanbali)'**
  String get madhabStandard;

  /// No description provided for @madhabHanafi.
  ///
  /// In en, this message translates to:
  /// **'Hanafi (later Asr)'**
  String get madhabHanafi;

  /// No description provided for @settingsHighLatitude.
  ///
  /// In en, this message translates to:
  /// **'High-latitude rule'**
  String get settingsHighLatitude;

  /// No description provided for @highLatAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get highLatAuto;

  /// No description provided for @highLatMiddle.
  ///
  /// In en, this message translates to:
  /// **'Middle of the night'**
  String get highLatMiddle;

  /// No description provided for @highLatSeventh.
  ///
  /// In en, this message translates to:
  /// **'One seventh of the night'**
  String get highLatSeventh;

  /// No description provided for @highLatAngle.
  ///
  /// In en, this message translates to:
  /// **'Twilight angle'**
  String get highLatAngle;

  /// No description provided for @settingsAdjustments.
  ///
  /// In en, this message translates to:
  /// **'Minute adjustments'**
  String get settingsAdjustments;

  /// No description provided for @settingsAdjustmentsNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get settingsAdjustmentsNone;

  /// No description provided for @adjustmentsHint.
  ///
  /// In en, this message translates to:
  /// **'Move a time by up to 10 minutes, e.g. to match your local mosque. Notifications follow.'**
  String get adjustmentsHint;

  /// No description provided for @adjustLess.
  ///
  /// In en, this message translates to:
  /// **'One minute earlier'**
  String get adjustLess;

  /// No description provided for @adjustMore.
  ///
  /// In en, this message translates to:
  /// **'One minute later'**
  String get adjustMore;

  /// No description provided for @adjustReset.
  ///
  /// In en, this message translates to:
  /// **'Reset all'**
  String get adjustReset;

  /// No description provided for @settingsHijri.
  ///
  /// In en, this message translates to:
  /// **'Hijri date'**
  String get settingsHijri;

  /// No description provided for @hijriHint.
  ///
  /// In en, this message translates to:
  /// **'The Hijri date follows the Umm al-Qura calendar. If your country sights the moon a day earlier or later, adjust it here.'**
  String get hijriHint;

  /// No description provided for @hijriNoAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Umm al-Qura'**
  String get hijriNoAdjustment;

  /// No description provided for @hijriDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String hijriDays(String days);

  /// No description provided for @settingsMeal.
  ///
  /// In en, this message translates to:
  /// **'Translation language'**
  String get settingsMeal;

  /// No description provided for @mealHint.
  ///
  /// In en, this message translates to:
  /// **'The Arabic is always shown; choose the translation underneath.'**
  String get mealHint;

  /// No description provided for @mealTr.
  ///
  /// In en, this message translates to:
  /// **'Türkçe'**
  String get mealTr;

  /// No description provided for @mealEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get mealEn;

  /// No description provided for @mealId.
  ///
  /// In en, this message translates to:
  /// **'Bahasa Indonesia'**
  String get mealId;

  /// No description provided for @settingsMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get settingsMore;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer times, reminders, daily verse, Ramadan'**
  String get settingsNotificationsSubtitle;

  /// No description provided for @sourcesTitle.
  ///
  /// In en, this message translates to:
  /// **'Sources & licences'**
  String get sourcesTitle;

  /// No description provided for @sourcesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Quran text, translations, cities, calculation'**
  String get sourcesSubtitle;

  /// No description provided for @methodDiyanet.
  ///
  /// In en, this message translates to:
  /// **'Diyanet (Türkiye)'**
  String get methodDiyanet;

  /// No description provided for @methodMwl.
  ///
  /// In en, this message translates to:
  /// **'Muslim World League'**
  String get methodMwl;

  /// No description provided for @methodIsna.
  ///
  /// In en, this message translates to:
  /// **'ISNA (North America)'**
  String get methodIsna;

  /// No description provided for @methodEgypt.
  ///
  /// In en, this message translates to:
  /// **'Egyptian General Authority'**
  String get methodEgypt;

  /// No description provided for @methodKarachi.
  ///
  /// In en, this message translates to:
  /// **'Karachi (Islamic Sciences)'**
  String get methodKarachi;

  /// No description provided for @methodUmmAlQura.
  ///
  /// In en, this message translates to:
  /// **'Umm al-Qura (Makkah)'**
  String get methodUmmAlQura;

  /// No description provided for @methodKemenag.
  ///
  /// In en, this message translates to:
  /// **'Kemenag (Indonesia)'**
  String get methodKemenag;

  /// No description provided for @methodSingapore.
  ///
  /// In en, this message translates to:
  /// **'MUIS / JAKIM (Singapore, Malaysia)'**
  String get methodSingapore;

  /// No description provided for @methodUoif.
  ///
  /// In en, this message translates to:
  /// **'UOIF (France, 12°)'**
  String get methodUoif;

  /// No description provided for @methodMoonsighting.
  ///
  /// In en, this message translates to:
  /// **'Moonsighting Committee'**
  String get methodMoonsighting;

  /// No description provided for @methodDubai.
  ///
  /// In en, this message translates to:
  /// **'Dubai (UAE)'**
  String get methodDubai;

  /// No description provided for @methodQatar.
  ///
  /// In en, this message translates to:
  /// **'Qatar'**
  String get methodQatar;

  /// No description provided for @methodKuwait.
  ///
  /// In en, this message translates to:
  /// **'Kuwait'**
  String get methodKuwait;

  /// No description provided for @methodGulf.
  ///
  /// In en, this message translates to:
  /// **'Gulf region'**
  String get methodGulf;

  /// No description provided for @methodJordan.
  ///
  /// In en, this message translates to:
  /// **'Jordan'**
  String get methodJordan;

  /// No description provided for @methodMorocco.
  ///
  /// In en, this message translates to:
  /// **'Morocco'**
  String get methodMorocco;

  /// No description provided for @methodTunisia.
  ///
  /// In en, this message translates to:
  /// **'Tunisia'**
  String get methodTunisia;

  /// No description provided for @methodAlgeria.
  ///
  /// In en, this message translates to:
  /// **'Algeria'**
  String get methodAlgeria;

  /// No description provided for @methodRussia.
  ///
  /// In en, this message translates to:
  /// **'Russia (DUM)'**
  String get methodRussia;

  /// No description provided for @methodPortugal.
  ///
  /// In en, this message translates to:
  /// **'Portugal (CIL)'**
  String get methodPortugal;

  /// No description provided for @methodTehran.
  ///
  /// In en, this message translates to:
  /// **'Tehran (Geophysics)'**
  String get methodTehran;

  /// No description provided for @notifPrayerTimes.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get notifPrayerTimes;

  /// No description provided for @notifBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get notifBefore;

  /// No description provided for @notifBeforeNone.
  ///
  /// In en, this message translates to:
  /// **'No reminder'**
  String get notifBeforeNone;

  /// No description provided for @minutesBefore.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min before'**
  String minutesBefore(int minutes);

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(int minutes);

  /// No description provided for @notifSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get notifSound;

  /// No description provided for @notifSoundHint.
  ///
  /// In en, this message translates to:
  /// **'At prayer time'**
  String get notifSoundHint;

  /// No description provided for @soundSystem.
  ///
  /// In en, this message translates to:
  /// **'Phone\'s sound'**
  String get soundSystem;

  /// No description provided for @soundChime.
  ///
  /// In en, this message translates to:
  /// **'Soft chime'**
  String get soundChime;

  /// No description provided for @soundSilent.
  ///
  /// In en, this message translates to:
  /// **'Silent'**
  String get soundSilent;

  /// No description provided for @notifVerse.
  ///
  /// In en, this message translates to:
  /// **'Daily verse'**
  String get notifVerse;

  /// No description provided for @notifVerseDaily.
  ///
  /// In en, this message translates to:
  /// **'Verse of the day'**
  String get notifVerseDaily;

  /// No description provided for @notifVerseHint.
  ///
  /// In en, this message translates to:
  /// **'Arabic and translation, tap to read'**
  String get notifVerseHint;

  /// No description provided for @notifVerseSlot.
  ///
  /// In en, this message translates to:
  /// **'Verse {number}'**
  String notifVerseSlot(int number);

  /// No description provided for @notifVerseExtra.
  ///
  /// In en, this message translates to:
  /// **'An extra verse'**
  String get notifVerseExtra;

  /// No description provided for @notifRamadan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get notifRamadan;

  /// No description provided for @notifSahur.
  ///
  /// In en, this message translates to:
  /// **'Suhoor alarm'**
  String get notifSahur;

  /// No description provided for @notifSahurHint.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes before suhoor ends'**
  String notifSahurHint(int minutes);

  /// No description provided for @notifSahurBefore.
  ///
  /// In en, this message translates to:
  /// **'How early'**
  String get notifSahurBefore;

  /// No description provided for @notifIftar.
  ///
  /// In en, this message translates to:
  /// **'Iftar'**
  String get notifIftar;

  /// No description provided for @notifIftarHint.
  ///
  /// In en, this message translates to:
  /// **'When it\'s time to break the fast'**
  String get notifIftarHint;

  /// No description provided for @notifEid.
  ///
  /// In en, this message translates to:
  /// **'Eid greeting'**
  String get notifEid;

  /// No description provided for @notifOffBanner.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off for this app, so nothing will arrive.'**
  String get notifOffBanner;

  /// No description provided for @notifUntil.
  ///
  /// In en, this message translates to:
  /// **'Notifications are set until {date}.'**
  String notifUntil(String date);

  /// No description provided for @notifIosHint.
  ///
  /// In en, this message translates to:
  /// **'iPhone keeps a limited number ahead; open the app now and then to keep them coming.'**
  String get notifIosHint;

  /// No description provided for @notifPrayerTitle.
  ///
  /// In en, this message translates to:
  /// **'{prayer} — {city} {time}'**
  String notifPrayerTitle(String prayer, String city, String time);

  /// No description provided for @notifBodyFajr.
  ///
  /// In en, this message translates to:
  /// **'It\'s time for the dawn prayer.'**
  String get notifBodyFajr;

  /// No description provided for @notifBodySunrise.
  ///
  /// In en, this message translates to:
  /// **'The sun has risen; the time for Fajr has ended.'**
  String get notifBodySunrise;

  /// No description provided for @notifBodyPrayer.
  ///
  /// In en, this message translates to:
  /// **'It\'s time to pray.'**
  String get notifBodyPrayer;

  /// No description provided for @notifPreAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'{prayer} in {minutes} min'**
  String notifPreAlertTitle(String prayer, int minutes);

  /// No description provided for @notifPreAlertBody.
  ///
  /// In en, this message translates to:
  /// **'{city} · {time}'**
  String notifPreAlertBody(String city, String time);

  /// No description provided for @notifSahurTitle.
  ///
  /// In en, this message translates to:
  /// **'Time for suhoor'**
  String get notifSahurTitle;

  /// No description provided for @notifSahurBody.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes until fasting begins at {time} ({city}).'**
  String notifSahurBody(int minutes, String time, String city);

  /// No description provided for @notifIftarTitle.
  ///
  /// In en, this message translates to:
  /// **'Iftar — {city} {time}'**
  String notifIftarTitle(String city, String time);

  /// No description provided for @notifIftarBody.
  ///
  /// In en, this message translates to:
  /// **'May your fast be accepted.'**
  String get notifIftarBody;

  /// No description provided for @notifVerseTitle.
  ///
  /// In en, this message translates to:
  /// **'Verse of the day · {reference}'**
  String notifVerseTitle(String reference);

  /// No description provided for @notifRenewTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your prayer notifications'**
  String get notifRenewTitle;

  /// No description provided for @notifRenewBody.
  ///
  /// In en, this message translates to:
  /// **'They\'re set until {until}. Open the app to schedule the next days.'**
  String notifRenewBody(String until);

  /// No description provided for @channelPrayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get channelPrayer;

  /// No description provided for @channelPrayerDescription.
  ///
  /// In en, this message translates to:
  /// **'When each prayer time begins'**
  String get channelPrayerDescription;

  /// No description provided for @channelReminder.
  ///
  /// In en, this message translates to:
  /// **'Reminders before prayer'**
  String get channelReminder;

  /// No description provided for @channelReminderDescription.
  ///
  /// In en, this message translates to:
  /// **'A few minutes before a prayer time'**
  String get channelReminderDescription;

  /// No description provided for @channelRamadan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get channelRamadan;

  /// No description provided for @channelRamadanDescription.
  ///
  /// In en, this message translates to:
  /// **'Suhoor, iftar and Eid'**
  String get channelRamadanDescription;

  /// No description provided for @channelVerse.
  ///
  /// In en, this message translates to:
  /// **'Daily verse'**
  String get channelVerse;

  /// No description provided for @channelVerseDescription.
  ///
  /// In en, this message translates to:
  /// **'A verse of the Quran every day'**
  String get channelVerseDescription;

  /// No description provided for @srcTanzil.
  ///
  /// In en, this message translates to:
  /// **'Quran text — Tanzil Project'**
  String get srcTanzil;

  /// No description provided for @srcTanzilBody.
  ///
  /// In en, this message translates to:
  /// **'Tanzil Quran Text (Uthmani), © 2007–2026 Tanzil Project, CC BY 3.0. Shown verbatim, never changed.'**
  String get srcTanzilBody;

  /// No description provided for @srcMeals.
  ///
  /// In en, this message translates to:
  /// **'Translations'**
  String get srcMeals;

  /// No description provided for @srcMealsBody.
  ///
  /// In en, this message translates to:
  /// **'Turkish: Elmalılı Hamdi Yazır (public domain). English: Mohammed Marmaduke Pickthall, 1930 (public domain). Indonesian: Kementerian Agama Republik Indonesia. Via api.alquran.cloud.'**
  String get srcMealsBody;

  /// No description provided for @srcTimes.
  ///
  /// In en, this message translates to:
  /// **'Prayer-time astronomy'**
  String get srcTimes;

  /// No description provided for @srcTimesBody.
  ///
  /// In en, this message translates to:
  /// **'Adhan (adhan-js by Batoul Apps, MIT; adhan_dart, MIT), checked against its reference times. Diyanet\'s method is computed by the app itself.'**
  String get srcTimesBody;

  /// No description provided for @srcDiyanet.
  ///
  /// In en, this message translates to:
  /// **'Diyanet timetables'**
  String get srcDiyanet;

  /// No description provided for @srcDiyanetBody.
  ///
  /// In en, this message translates to:
  /// **'The Diyanet method is tested against the official 2026 tables of Diyanet İşleri Başkanlığı for 25 cities (±1 minute).'**
  String get srcDiyanetBody;

  /// No description provided for @srcHijri.
  ///
  /// In en, this message translates to:
  /// **'Hijri calendar'**
  String get srcHijri;

  /// No description provided for @srcHijriBody.
  ///
  /// In en, this message translates to:
  /// **'Umm al-Qura calendar (hijri package, BSD-2). Ramadan 1448 dates as announced by Diyanet.'**
  String get srcHijriBody;

  /// No description provided for @srcGeonames.
  ///
  /// In en, this message translates to:
  /// **'Cities — GeoNames'**
  String get srcGeonames;

  /// No description provided for @srcGeonamesBody.
  ///
  /// In en, this message translates to:
  /// **'City names, coordinates and time zones from GeoNames (geonames.org), licensed under CC BY 4.0.'**
  String get srcGeonamesBody;

  /// No description provided for @srcFont.
  ///
  /// In en, this message translates to:
  /// **'Arabic font — Amiri Quran'**
  String get srcFont;

  /// No description provided for @srcFontBody.
  ///
  /// In en, this message translates to:
  /// **'© The Amiri Project Authors, SIL Open Font License 1.1.'**
  String get srcFontBody;

  /// No description provided for @srcSound.
  ///
  /// In en, this message translates to:
  /// **'Notification chime'**
  String get srcSound;

  /// No description provided for @srcSoundBody.
  ///
  /// In en, this message translates to:
  /// **'The soft chime is synthesized for this app; no third-party recording.'**
  String get srcSoundBody;

  /// No description provided for @srcAllLicenses.
  ///
  /// In en, this message translates to:
  /// **'All open-source licences'**
  String get srcAllLicenses;

  /// No description provided for @locating.
  ///
  /// In en, this message translates to:
  /// **'Finding your location…'**
  String get locating;

  /// No description provided for @locatingHint.
  ///
  /// In en, this message translates to:
  /// **'This can take a few seconds'**
  String get locatingHint;

  /// No description provided for @locationFound.
  ///
  /// In en, this message translates to:
  /// **'Found: {place}'**
  String locationFound(String place);

  /// No description provided for @locationFoundHint.
  ///
  /// In en, this message translates to:
  /// **'Preparing your prayer times…'**
  String get locationFoundHint;

  /// No description provided for @locationDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Location wasn\'t allowed'**
  String get locationDeniedTitle;

  /// No description provided for @locationBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Location is off for this app'**
  String get locationBlockedTitle;

  /// No description provided for @locationNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find your location'**
  String get locationNotFoundTitle;

  /// No description provided for @pickFromList.
  ///
  /// In en, this message translates to:
  /// **'Pick from the list'**
  String get pickFromList;

  /// No description provided for @browseTurkeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Turkey by province and district'**
  String get browseTurkeyTitle;

  /// No description provided for @browseTurkeyBody.
  ///
  /// In en, this message translates to:
  /// **'81 provinces · {count} districts'**
  String browseTurkeyBody(int count);

  /// No description provided for @provincesTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a province'**
  String get provincesTitle;

  /// No description provided for @provinceSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Province or plate number'**
  String get provinceSearchHint;

  /// No description provided for @districtCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 district} other{{count} districts}}'**
  String districtCount(int count);

  /// No description provided for @districtSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search districts'**
  String get districtSearchHint;

  /// No description provided for @provinceCentre.
  ///
  /// In en, this message translates to:
  /// **'Province centre'**
  String get provinceCentre;

  /// No description provided for @cityCentre.
  ///
  /// In en, this message translates to:
  /// **'City centre'**
  String get cityCentre;

  /// No description provided for @nearbyCities.
  ///
  /// In en, this message translates to:
  /// **'In your region'**
  String get nearbyCities;

  /// No description provided for @noDistrictFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches \"{query}\".'**
  String noDistrictFound(String query);

  /// No description provided for @qiblaLiveHowTo.
  ///
  /// In en, this message translates to:
  /// **'Hold your phone flat and turn slowly until the Kaaba reaches the marker at the top. The phone vibrates gently when you face the Qibla.'**
  String get qiblaLiveHowTo;

  /// No description provided for @qiblaTurnRight.
  ///
  /// In en, this message translates to:
  /// **'Turn {degrees}° to the right'**
  String qiblaTurnRight(int degrees);

  /// No description provided for @qiblaTurnLeft.
  ///
  /// In en, this message translates to:
  /// **'Turn {degrees}° to the left'**
  String qiblaTurnLeft(int degrees);

  /// No description provided for @qiblaAligned.
  ///
  /// In en, this message translates to:
  /// **'You\'re facing the Qibla'**
  String get qiblaAligned;

  /// No description provided for @qiblaWaiting.
  ///
  /// In en, this message translates to:
  /// **'Starting the compass…'**
  String get qiblaWaiting;

  /// No description provided for @qiblaAngle.
  ///
  /// In en, this message translates to:
  /// **'Qibla at {degrees}° ({direction})'**
  String qiblaAngle(int degrees, String direction);

  /// No description provided for @qiblaCalibrate.
  ///
  /// In en, this message translates to:
  /// **'Calibrate the compass: move your phone in a figure 8 a few times.'**
  String get qiblaCalibrate;

  /// No description provided for @qiblaDisturbed.
  ///
  /// In en, this message translates to:
  /// **'Metal or a magnet may be nearby (a case, desk or car). Step away a little.'**
  String get qiblaDisturbed;

  /// No description provided for @qiblaHoldFlat.
  ///
  /// In en, this message translates to:
  /// **'Hold your phone flat.'**
  String get qiblaHoldFlat;

  /// No description provided for @qiblaDeclination.
  ///
  /// In en, this message translates to:
  /// **'Magnetic declination here ({degrees}°) is taken into account.'**
  String qiblaDeclination(String degrees);

  /// No description provided for @holyThreeMonths.
  ///
  /// In en, this message translates to:
  /// **'Start of the three holy months'**
  String get holyThreeMonths;

  /// No description provided for @holyRegaip.
  ///
  /// In en, this message translates to:
  /// **'Laylat al-Raghaib'**
  String get holyRegaip;

  /// No description provided for @holyMirac.
  ///
  /// In en, this message translates to:
  /// **'Laylat al-Mi\'raj'**
  String get holyMirac;

  /// No description provided for @holyBerat.
  ///
  /// In en, this message translates to:
  /// **'Laylat al-Bara\'at'**
  String get holyBerat;

  /// No description provided for @holyRamadanStart.
  ///
  /// In en, this message translates to:
  /// **'First day of Ramadan'**
  String get holyRamadanStart;

  /// No description provided for @holyQadr.
  ///
  /// In en, this message translates to:
  /// **'Laylat al-Qadr'**
  String get holyQadr;

  /// No description provided for @holyEidFitr.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Fitr'**
  String get holyEidFitr;

  /// No description provided for @holyEidAdha.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Adha'**
  String get holyEidAdha;

  /// No description provided for @holyHijriNewYear.
  ///
  /// In en, this message translates to:
  /// **'Islamic New Year {year}'**
  String holyHijriNewYear(int year);

  /// No description provided for @holyAshura.
  ///
  /// In en, this message translates to:
  /// **'Day of Ashura'**
  String get holyAshura;

  /// No description provided for @holyMawlid.
  ///
  /// In en, this message translates to:
  /// **'Mawlid an-Nabi'**
  String get holyMawlid;

  /// No description provided for @holyTonightTitle.
  ///
  /// In en, this message translates to:
  /// **'Tonight: {name}'**
  String holyTonightTitle(String name);

  /// No description provided for @holyTomorrowTitle.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow: {name}'**
  String holyTomorrowTitle(String name);

  /// No description provided for @holyNightBody.
  ///
  /// In en, this message translates to:
  /// **'May it be a blessed night, and may your prayers be accepted.'**
  String get holyNightBody;

  /// No description provided for @holyQadrBody.
  ///
  /// In en, this message translates to:
  /// **'Better than a thousand months. May your prayers be accepted.'**
  String get holyQadrBody;

  /// No description provided for @holyEidBody.
  ///
  /// In en, this message translates to:
  /// **'Eid Mubarak in advance!'**
  String get holyEidBody;

  /// No description provided for @holyRamadanBody.
  ///
  /// In en, this message translates to:
  /// **'The first suhoor is tonight. Ramadan Mubarak!'**
  String get holyRamadanBody;

  /// No description provided for @holyThreeMonthsBody.
  ///
  /// In en, this message translates to:
  /// **'Rajab, Sha\'ban and Ramadan: may these months be blessed for you.'**
  String get holyThreeMonthsBody;

  /// No description provided for @holyDayBody.
  ///
  /// In en, this message translates to:
  /// **'May it bring you goodness.'**
  String get holyDayBody;

  /// No description provided for @fridayTitle.
  ///
  /// In en, this message translates to:
  /// **'Jumu\'ah Mubarak'**
  String get fridayTitle;

  /// No description provided for @fridayBody.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr is at {time} ({city}): a good moment to get ready for the Friday prayer.'**
  String fridayBody(String time, String city);

  /// No description provided for @channelHolyDays.
  ///
  /// In en, this message translates to:
  /// **'Holy days and Friday'**
  String get channelHolyDays;

  /// No description provided for @channelHolyDaysDescription.
  ///
  /// In en, this message translates to:
  /// **'Holy nights, Eids and the Friday reminder'**
  String get channelHolyDaysDescription;

  /// No description provided for @holyDaysTitle.
  ///
  /// In en, this message translates to:
  /// **'Holy days'**
  String get holyDaysTitle;

  /// No description provided for @holyDaysSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Holy nights, Eids, Islamic New Year'**
  String get holyDaysSubtitle;

  /// No description provided for @holyIn.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Today} =1{Tomorrow} other{In {days} days}}'**
  String holyIn(int days);

  /// No description provided for @holyTonight.
  ///
  /// In en, this message translates to:
  /// **'Tonight'**
  String get holyTonight;

  /// No description provided for @holyNightOf.
  ///
  /// In en, this message translates to:
  /// **'{date}, evening'**
  String holyNightOf(String date);

  /// No description provided for @holyDaysSource.
  ///
  /// In en, this message translates to:
  /// **'Dates from the religious calendar of Turkey\'s Presidency of Religious Affairs (Diyanet). Local announcements may differ by a day.'**
  String get holyDaysSource;

  /// No description provided for @holyDaysEmpty.
  ///
  /// In en, this message translates to:
  /// **'That\'s all in the current calendar. An update will bring next year\'s.'**
  String get holyDaysEmpty;

  /// No description provided for @holyDaysNotify.
  ///
  /// In en, this message translates to:
  /// **'Remind me of holy nights and Eids'**
  String get holyDaysNotify;

  /// No description provided for @holyDaysNotifyHint.
  ///
  /// In en, this message translates to:
  /// **'Before Maghrib on a holy night; the evening before an Eid or a holy day'**
  String get holyDaysNotifyHint;

  /// No description provided for @fridayNotify.
  ///
  /// In en, this message translates to:
  /// **'Friday reminder'**
  String get fridayNotify;

  /// No description provided for @fridayNotifyHint.
  ///
  /// In en, this message translates to:
  /// **'On Fridays, {minutes} minutes before Dhuhr'**
  String fridayNotifyHint(int minutes);

  /// No description provided for @holyDaysAll.
  ///
  /// In en, this message translates to:
  /// **'All holy days'**
  String get holyDaysAll;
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
