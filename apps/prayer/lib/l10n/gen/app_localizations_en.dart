// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navToday => 'Today';

  @override
  String get navTimes => 'Times';

  @override
  String get navVerses => 'Verses';

  @override
  String get navSettings => 'Settings';

  @override
  String get onboarding1Title => 'Prayer times, always with you';

  @override
  String get onboarding1Body =>
      'Calculated on your phone with the method your community follows — Diyanet, Muslim World League, Kemenag and more. Works offline, anywhere.';

  @override
  String get onboarding2Title => 'Never miss a prayer';

  @override
  String get onboarding2Body =>
      'A gentle notification on time, a reminder before if you like, and a verse of the Quran every day.';

  @override
  String get onboarding3Title => 'A verse every day';

  @override
  String get onboarding3Body =>
      'Every morning a different verse of the Quran on your lock screen, in Arabic with its meaning — and in Ramadan, one for each day of the month.';

  @override
  String get paywallF1 => 'Unlimited favourite verses';

  @override
  String get paywallF2 => 'Up to three verses a day';

  @override
  String get paywallF3 => 'No ads';

  @override
  String get paywallF4 =>
      'Support an independent app — prayer times stay free forever';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Sunrise';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get imsakLabel => 'Suhoor ends';

  @override
  String get iftarLabel => 'Iftar';

  @override
  String get hijriMonths =>
      'Muharram|Safar|Rabi al-Awwal|Rabi al-Thani|Jumada al-Ula|Jumada al-Akhirah|Rajab|Sha\'ban|Ramadan|Shawwal|Dhu al-Qadah|Dhu al-Hijjah';

  @override
  String hijriDate(int day, String month, int year) {
    return '$day $month $year';
  }

  @override
  String get compassPoints => 'N|NE|E|SE|S|SW|W|NW';

  @override
  String nextPrayerIn(String prayer) {
    return '$prayer in';
  }

  @override
  String get iftarIn => 'Iftar in';

  @override
  String get imsakIn => 'Suhoor ends in';

  @override
  String atTime(String time) {
    return 'at $time';
  }

  @override
  String get changeCity => 'Change city';

  @override
  String get nowBadge => 'now';

  @override
  String get notifyOn => 'Notification on';

  @override
  String get notifyOff => 'Notification off';

  @override
  String notifyOnToast(String prayer) {
    return '$prayer: you\'ll be notified';
  }

  @override
  String notifyOffToast(String prayer) {
    return '$prayer: no notification';
  }

  @override
  String get monthlyTimes => 'Monthly times';

  @override
  String get highLatitudeNote => 'Fajr and Isha are estimates this season';

  @override
  String get highLatitudeTitle => 'Times at high latitudes';

  @override
  String get highLatitudeBody =>
      'Here, around midsummer, the sky never gets fully dark, so Fajr and Isha can\'t be observed from twilight. They are estimated with a high-latitude rule (Settings). If your local mosque publishes its own timetable, follow it — you can fine-tune each time by a few minutes in Settings.';

  @override
  String get verseOfTheDay => 'Verse of the day';

  @override
  String ramadanVerseTitle(int day) {
    return 'Verse for day $day of Ramadan';
  }

  @override
  String get qiblaTitle => 'Qibla';

  @override
  String qiblaSummary(int degrees, String direction, String km) {
    return '$degrees° $direction · $km km to the Kaaba';
  }

  @override
  String qiblaDistance(String km) {
    return '$km km to the Kaaba';
  }

  @override
  String get qiblaHowTo =>
      'The angle is measured clockwise from true north. No compass was found on this device: find north with a compass (or the sun), then face this angle.';

  @override
  String get notifPromptTitle => 'Shall we let you know at prayer time?';

  @override
  String notifPromptBody(String city) {
    return 'A notification when each time begins in $city, and a verse in the morning. You can change each one in Settings.';
  }

  @override
  String get notifPromptAction => 'Turn on notifications';

  @override
  String get notifDeniedToast =>
      'Notifications are off. You can turn them on in your phone\'s settings.';

  @override
  String get notNow => 'Not now';

  @override
  String get exactTitle => 'On the minute, every time';

  @override
  String get exactBody =>
      'Android may deliver notifications a few minutes late to save battery. Allow \"Alarms & reminders\" so prayer times arrive exactly on time.';

  @override
  String get exactAction => 'Allow';

  @override
  String ramadanDay(int day) {
    return 'Day $day of Ramadan';
  }

  @override
  String get ramadanEve => 'Ramadan starts tomorrow — first suhoor tonight';

  @override
  String ramadanInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ramadan in $days days',
      one: 'Ramadan is tomorrow',
    );
    return '$_temp0';
  }

  @override
  String ramadanStarts(String date) {
    return 'First day of fasting: $date. Suhoor the night before.';
  }

  @override
  String get ramadanApproximate =>
      'Expected date — may move by a day once announced';

  @override
  String get qadrTonight => 'Tonight is Laylat al-Qadr';

  @override
  String get qadrNight => 'Laylat al-Qadr (night of power) tonight';

  @override
  String get iftarDuaTitle => 'Dua for breaking the fast';

  @override
  String get iftarDuaTransliteration =>
      'Allāhumma laka ṣumtu wa bika āmantu wa ʿalayka tawakkaltu wa ʿalā rizqika afṭartu.';

  @override
  String get iftarDuaMeaning =>
      'O Allah, for You I fasted, in You I believe, in You I put my trust, and with Your provision I break my fast.';

  @override
  String get eidTitle => 'Eid Mubarak';

  @override
  String get eidBody =>
      'May Allah accept your fasting and prayers. Blessed Eid to you and your loved ones.';

  @override
  String get imsakiyeTitle => 'Imsakiye';

  @override
  String imsakiyeYear(int year) {
    return 'Ramadan $year';
  }

  @override
  String get thisMonth => 'Month';

  @override
  String imsakiyeSummary(String start, String eid) {
    return 'First fast $start · Eid $eid';
  }

  @override
  String get imsakiyeFooter =>
      'Stop eating at the time in the suhoor column; break your fast at iftar. Times follow your calculation method and adjustments.';

  @override
  String get colDay => 'Day';

  @override
  String get colHijri => 'Hijri';

  @override
  String get colSunrise => 'Sunrise';

  @override
  String get setupTitle => 'Where do you pray?';

  @override
  String get setupBody =>
      'Choose your city to see its prayer times. They are calculated on your phone — no account, no location tracking.';

  @override
  String get cityPickerTitle => 'Choose your city';

  @override
  String get citySearchHint => 'Search a city or district';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get useMyLocationHint =>
      'Once, approximately — only to find your city';

  @override
  String get recentCities => 'Recent';

  @override
  String get popularCities => 'Largest cities';

  @override
  String get searchResults => 'Results';

  @override
  String noCityFound(String query) {
    return 'No place called \"$query\". Try a nearby bigger city.';
  }

  @override
  String get locationDenied =>
      'Try again, or pick your city from the list below.';

  @override
  String get locationOffTitle => 'Location services are off';

  @override
  String get locationDisabledBody =>
      'Location services are off on this phone. Turn them on in Settings, or simply pick your city from the list.';

  @override
  String get locationDeniedForeverBody =>
      'Location access is turned off for this app. You can allow it in Settings, or simply pick your city from the list.';

  @override
  String get locationFailed =>
      'Your phone couldn\'t get a location just now. Pick your city from the list instead — it only takes a moment.';

  @override
  String get openSettings => 'Open settings';

  @override
  String get versesTitle => 'Verses';

  @override
  String get favoritesTab => 'Saved';

  @override
  String get allVersesTab => 'All';

  @override
  String favoritesCount(int count, int max) {
    return '$count of $max saved';
  }

  @override
  String get favoritesUnlimited => 'Unlimited';

  @override
  String get favoritesEmptyTitle => 'No saved verses yet';

  @override
  String get favoritesEmptyBody => 'Tap the heart on a verse to keep it here.';

  @override
  String favoritesLimit(int max) {
    return 'You can save $max verses for free.';
  }

  @override
  String get themeAll => 'All';

  @override
  String get themeMercy => 'Mercy';

  @override
  String get themeHope => 'Hope';

  @override
  String get themePatience => 'Patience';

  @override
  String get themeGratitude => 'Gratitude';

  @override
  String get themeDua => 'Dua';

  @override
  String get themeRemembrance => 'Remembrance';

  @override
  String get themePrayer => 'Prayer';

  @override
  String get themeTrust => 'Trust';

  @override
  String get themeForgiveness => 'Forgiveness';

  @override
  String get themeCharacter => 'Character';

  @override
  String get themeFamily => 'Family';

  @override
  String get themeQuran => 'The Quran';

  @override
  String relatedVerses(String theme) {
    return 'More verses: $theme';
  }

  @override
  String get verseTitle => 'Verse';

  @override
  String get verseFavorite => 'Save';

  @override
  String get verseUnfavorite => 'Remove from saved';

  @override
  String get verseSaved => 'Saved';

  @override
  String get verseCopy => 'Copy';

  @override
  String get verseCopied => 'Copied';

  @override
  String get verseShare => 'Share';

  @override
  String get verseSourceNote =>
      'Arabic: Tanzil Quran Text (Uthmani, tanzil.net, CC BY 3.0). Translations: Elmalılı Hamdi Yazır (Turkish), M. M. Pickthall (English), Kemenag RI (Indonesian).';

  @override
  String shareSources(String translator) {
    return 'Arabic: Tanzil.net · Translation: $translator';
  }

  @override
  String get translatorYazir => 'Elmalılı Hamdi Yazır';

  @override
  String get translatorPickthall => 'M. M. Pickthall';

  @override
  String get translatorKemenag => 'Kemenag RI';

  @override
  String get settingsTimes => 'Prayer times';

  @override
  String get settingsCity => 'City';

  @override
  String get settingsCityNone => 'Not chosen';

  @override
  String get settingsMethod => 'Calculation method';

  @override
  String get methodHint =>
      'Fajr / Isha angles. Choose what your mosque or community follows.';

  @override
  String get settingsAsr => 'Asr';

  @override
  String get madhabStandard => 'Standard (Shafi\'i, Maliki, Hanbali)';

  @override
  String get madhabHanafi => 'Hanafi (later Asr)';

  @override
  String get settingsHighLatitude => 'High-latitude rule';

  @override
  String get highLatAuto => 'Automatic';

  @override
  String get highLatMiddle => 'Middle of the night';

  @override
  String get highLatSeventh => 'One seventh of the night';

  @override
  String get highLatAngle => 'Twilight angle';

  @override
  String get settingsAdjustments => 'Minute adjustments';

  @override
  String get settingsAdjustmentsNone => 'None';

  @override
  String get adjustmentsHint =>
      'Move a time by up to 10 minutes, e.g. to match your local mosque. Notifications follow.';

  @override
  String get adjustLess => 'One minute earlier';

  @override
  String get adjustMore => 'One minute later';

  @override
  String get adjustReset => 'Reset all';

  @override
  String get settingsHijri => 'Hijri date';

  @override
  String get hijriHint =>
      'The Hijri date follows the Umm al-Qura calendar. If your country sights the moon a day earlier or later, adjust it here.';

  @override
  String get hijriNoAdjustment => 'Umm al-Qura';

  @override
  String hijriDays(String days) {
    return '$days days';
  }

  @override
  String get settingsMeal => 'Translation language';

  @override
  String get mealHint =>
      'The Arabic is always shown; choose the translation underneath.';

  @override
  String get mealTr => 'Türkçe';

  @override
  String get mealEn => 'English';

  @override
  String get mealId => 'Bahasa Indonesia';

  @override
  String get settingsMore => 'More';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotificationsSubtitle =>
      'Prayer times, reminders, daily verse, Ramadan';

  @override
  String get sourcesTitle => 'Sources & licences';

  @override
  String get sourcesSubtitle => 'Quran text, translations, cities, calculation';

  @override
  String get methodDiyanet => 'Diyanet (Türkiye)';

  @override
  String get methodMwl => 'Muslim World League';

  @override
  String get methodIsna => 'ISNA (North America)';

  @override
  String get methodEgypt => 'Egyptian General Authority';

  @override
  String get methodKarachi => 'Karachi (Islamic Sciences)';

  @override
  String get methodUmmAlQura => 'Umm al-Qura (Makkah)';

  @override
  String get methodKemenag => 'Kemenag (Indonesia)';

  @override
  String get methodSingapore => 'MUIS / JAKIM (Singapore, Malaysia)';

  @override
  String get methodUoif => 'UOIF (France, 12°)';

  @override
  String get methodMoonsighting => 'Moonsighting Committee';

  @override
  String get methodDubai => 'Dubai (UAE)';

  @override
  String get methodQatar => 'Qatar';

  @override
  String get methodKuwait => 'Kuwait';

  @override
  String get methodGulf => 'Gulf region';

  @override
  String get methodJordan => 'Jordan';

  @override
  String get methodMorocco => 'Morocco';

  @override
  String get methodTunisia => 'Tunisia';

  @override
  String get methodAlgeria => 'Algeria';

  @override
  String get methodRussia => 'Russia (DUM)';

  @override
  String get methodPortugal => 'Portugal (CIL)';

  @override
  String get methodTehran => 'Tehran (Geophysics)';

  @override
  String get notifPrayerTimes => 'Prayer times';

  @override
  String get notifBefore => 'Before';

  @override
  String get notifBeforeNone => 'No reminder';

  @override
  String minutesBefore(int minutes) {
    return '$minutes min before';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get notifSound => 'Sound';

  @override
  String get notifSoundHint => 'At prayer time';

  @override
  String get soundSystem => 'Phone\'s sound';

  @override
  String get soundChime => 'Soft chime';

  @override
  String get soundSilent => 'Silent';

  @override
  String get notifVerse => 'Daily verse';

  @override
  String get notifVerseDaily => 'Verse of the day';

  @override
  String get notifVerseHint => 'Arabic and translation, tap to read';

  @override
  String notifVerseSlot(int number) {
    return 'Verse $number';
  }

  @override
  String get notifVerseExtra => 'An extra verse';

  @override
  String get notifRamadan => 'Ramadan';

  @override
  String get notifSahur => 'Suhoor alarm';

  @override
  String notifSahurHint(int minutes) {
    return '$minutes minutes before suhoor ends';
  }

  @override
  String get notifSahurBefore => 'How early';

  @override
  String get notifIftar => 'Iftar';

  @override
  String get notifIftarHint => 'When it\'s time to break the fast';

  @override
  String get notifEid => 'Eid greeting';

  @override
  String get notifOffBanner =>
      'Notifications are turned off for this app, so nothing will arrive.';

  @override
  String notifUntil(String date) {
    return 'Notifications are set until $date.';
  }

  @override
  String get notifIosHint =>
      'iPhone keeps a limited number ahead; open the app now and then to keep them coming.';

  @override
  String notifPrayerTitle(String prayer, String city, String time) {
    return '$prayer — $city $time';
  }

  @override
  String get notifBodyFajr => 'It\'s time for the dawn prayer.';

  @override
  String get notifBodySunrise =>
      'The sun has risen; the time for Fajr has ended.';

  @override
  String get notifBodyPrayer => 'It\'s time to pray.';

  @override
  String notifPreAlertTitle(String prayer, int minutes) {
    return '$prayer in $minutes min';
  }

  @override
  String notifPreAlertBody(String city, String time) {
    return '$city · $time';
  }

  @override
  String get notifSahurTitle => 'Time for suhoor';

  @override
  String notifSahurBody(int minutes, String time, String city) {
    return '$minutes minutes until fasting begins at $time ($city).';
  }

  @override
  String notifIftarTitle(String city, String time) {
    return 'Iftar — $city $time';
  }

  @override
  String get notifIftarBody => 'May your fast be accepted.';

  @override
  String notifVerseTitle(String reference) {
    return 'Verse of the day · $reference';
  }

  @override
  String get notifRenewTitle => 'Keep your prayer notifications';

  @override
  String notifRenewBody(String until) {
    return 'They\'re set until $until. Open the app to schedule the next days.';
  }

  @override
  String get channelPrayer => 'Prayer times';

  @override
  String get channelPrayerDescription => 'When each prayer time begins';

  @override
  String get channelReminder => 'Reminders before prayer';

  @override
  String get channelReminderDescription => 'A few minutes before a prayer time';

  @override
  String get channelRamadan => 'Ramadan';

  @override
  String get channelRamadanDescription => 'Suhoor, iftar and Eid';

  @override
  String get channelVerse => 'Daily verse';

  @override
  String get channelVerseDescription => 'A verse of the Quran every day';

  @override
  String get srcTanzil => 'Quran text — Tanzil Project';

  @override
  String get srcTanzilBody =>
      'Tanzil Quran Text (Uthmani), © 2007–2026 Tanzil Project, CC BY 3.0. Shown verbatim, never changed.';

  @override
  String get srcMeals => 'Translations';

  @override
  String get srcMealsBody =>
      'Turkish: Elmalılı Hamdi Yazır (public domain). English: Mohammed Marmaduke Pickthall, 1930 (public domain). Indonesian: Kementerian Agama Republik Indonesia. Via api.alquran.cloud.';

  @override
  String get srcTimes => 'Prayer-time astronomy';

  @override
  String get srcTimesBody =>
      'Adhan (adhan-js by Batoul Apps, MIT; adhan_dart, MIT), checked against its reference times. Diyanet\'s method is computed by the app itself.';

  @override
  String get srcDiyanet => 'Diyanet timetables';

  @override
  String get srcDiyanetBody =>
      'The Diyanet method is tested against the official 2026 tables of Diyanet İşleri Başkanlığı for 25 cities (±1 minute).';

  @override
  String get srcHijri => 'Hijri calendar';

  @override
  String get srcHijriBody =>
      'Umm al-Qura calendar (hijri package, BSD-2). Ramadan 1448 dates as announced by Diyanet.';

  @override
  String get srcGeonames => 'Cities — GeoNames';

  @override
  String get srcGeonamesBody =>
      'City names, coordinates and time zones from GeoNames (geonames.org), licensed under CC BY 4.0.';

  @override
  String get srcFont => 'Arabic font — Amiri Quran';

  @override
  String get srcFontBody =>
      '© The Amiri Project Authors, SIL Open Font License 1.1.';

  @override
  String get srcSound => 'Notification chime';

  @override
  String get srcSoundBody =>
      'The soft chime is synthesized for this app; no third-party recording.';

  @override
  String get srcAllLicenses => 'All open-source licences';

  @override
  String get locating => 'Finding your location…';

  @override
  String get locatingHint => 'This can take a few seconds';

  @override
  String locationFound(String place) {
    return 'Found: $place';
  }

  @override
  String get locationFoundHint => 'Preparing your prayer times…';

  @override
  String get locationDeniedTitle => 'Location wasn\'t allowed';

  @override
  String get locationBlockedTitle => 'Location is off for this app';

  @override
  String get locationNotFoundTitle => 'Couldn\'t find your location';

  @override
  String get pickFromList => 'Pick from the list';

  @override
  String get browseTurkeyTitle => 'Turkey by province and district';

  @override
  String browseTurkeyBody(int count) {
    return '81 provinces · $count districts';
  }

  @override
  String get provincesTitle => 'Choose a province';

  @override
  String get provinceSearchHint => 'Province or plate number';

  @override
  String districtCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count districts',
      one: '1 district',
    );
    return '$_temp0';
  }

  @override
  String get districtSearchHint => 'Search districts';

  @override
  String get provinceCentre => 'Province centre';

  @override
  String get cityCentre => 'City centre';

  @override
  String get nearbyCities => 'In your region';

  @override
  String noDistrictFound(String query) {
    return 'Nothing matches \"$query\".';
  }

  @override
  String get qiblaLiveHowTo =>
      'Hold your phone flat and turn slowly until the Kaaba reaches the marker at the top. The phone vibrates gently when you face the Qibla.';

  @override
  String qiblaTurnRight(int degrees) {
    return 'Turn $degrees° to the right';
  }

  @override
  String qiblaTurnLeft(int degrees) {
    return 'Turn $degrees° to the left';
  }

  @override
  String get qiblaAligned => 'You\'re facing the Qibla';

  @override
  String get qiblaWaiting => 'Starting the compass…';

  @override
  String qiblaAngle(int degrees, String direction) {
    return 'Qibla at $degrees° ($direction)';
  }

  @override
  String get qiblaCalibrate =>
      'Calibrate the compass: move your phone in a figure 8 a few times.';

  @override
  String get qiblaDisturbed =>
      'Metal or a magnet may be nearby (a case, desk or car). Step away a little.';

  @override
  String get qiblaHoldFlat => 'Hold your phone flat.';

  @override
  String qiblaDeclination(String degrees) {
    return 'Magnetic declination here ($degrees°) is taken into account.';
  }

  @override
  String get holyThreeMonths => 'Start of the three holy months';

  @override
  String get holyRegaip => 'Laylat al-Raghaib';

  @override
  String get holyMirac => 'Laylat al-Mi\'raj';

  @override
  String get holyBerat => 'Laylat al-Bara\'at';

  @override
  String get holyRamadanStart => 'First day of Ramadan';

  @override
  String get holyQadr => 'Laylat al-Qadr';

  @override
  String get holyEidFitr => 'Eid al-Fitr';

  @override
  String get holyEidAdha => 'Eid al-Adha';

  @override
  String holyHijriNewYear(int year) {
    return 'Islamic New Year $year';
  }

  @override
  String get holyAshura => 'Day of Ashura';

  @override
  String get holyMawlid => 'Mawlid an-Nabi';

  @override
  String holyTonightTitle(String name) {
    return 'Tonight: $name';
  }

  @override
  String holyTomorrowTitle(String name) {
    return 'Tomorrow: $name';
  }

  @override
  String get holyNightBody =>
      'May it be a blessed night, and may your prayers be accepted.';

  @override
  String get holyQadrBody =>
      'Better than a thousand months. May your prayers be accepted.';

  @override
  String get holyEidBody => 'Eid Mubarak in advance!';

  @override
  String get holyRamadanBody => 'The first suhoor is tonight. Ramadan Mubarak!';

  @override
  String get holyThreeMonthsBody =>
      'Rajab, Sha\'ban and Ramadan: may these months be blessed for you.';

  @override
  String get holyDayBody => 'May it bring you goodness.';

  @override
  String get fridayTitle => 'Jumu\'ah Mubarak';

  @override
  String fridayBody(String time, String city) {
    return 'Dhuhr is at $time ($city): a good moment to get ready for the Friday prayer.';
  }

  @override
  String get channelHolyDays => 'Holy days and Friday';

  @override
  String get channelHolyDaysDescription =>
      'Holy nights, Eids and the Friday reminder';

  @override
  String get holyDaysTitle => 'Holy days';

  @override
  String get holyDaysSubtitle => 'Holy nights, Eids, Islamic New Year';

  @override
  String holyIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'In $days days',
      one: 'Tomorrow',
      zero: 'Today',
    );
    return '$_temp0';
  }

  @override
  String get holyTonight => 'Tonight';

  @override
  String holyNightOf(String date) {
    return '$date, evening';
  }

  @override
  String get holyDaysSource =>
      'Dates from the religious calendar of Turkey\'s Presidency of Religious Affairs (Diyanet). Local announcements may differ by a day.';

  @override
  String get holyDaysEmpty =>
      'That\'s all in the current calendar. An update will bring next year\'s.';

  @override
  String get holyDaysNotify => 'Remind me of holy nights and Eids';

  @override
  String get holyDaysNotifyHint =>
      'Before Maghrib on a holy night; the evening before an Eid or a holy day';

  @override
  String get fridayNotify => 'Friday reminder';

  @override
  String fridayNotifyHint(int minutes) {
    return 'On Fridays, $minutes minutes before Dhuhr';
  }

  @override
  String get holyDaysAll => 'All holy days';
}
