// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get navToday => 'Heute';

  @override
  String get navTimes => 'Zeiten';

  @override
  String get navVerses => 'Verse';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get onboarding1Title =>
      'Gebetszeiten, auf die du dich verlassen kannst';

  @override
  String get onboarding1Body =>
      'Auf deinem Handy berechnet, mit der Methode deiner Gemeinde — Diyanet, Muslimische Weltliga, Kemenag und mehr. Offline, überall.';

  @override
  String get onboarding2Title => 'Kein Gebet mehr verpassen';

  @override
  String get onboarding2Body =>
      'Eine sanfte Benachrichtigung zur Gebetszeit, auf Wunsch eine Erinnerung davor und jeden Tag ein Vers aus dem Koran.';

  @override
  String get onboarding3Title => 'Dein Begleiter im Ramadan';

  @override
  String get onboarding3Body =>
      'Countdown zu Iftar und Sahur, die ganze Imsakiye und ein Vers für jeden Tag des Monats.';

  @override
  String get paywallF1 => 'Unbegrenzt Lieblingsverse';

  @override
  String get paywallF2 => 'Bis zu drei Verse am Tag';

  @override
  String get paywallF3 => 'Keine Werbung';

  @override
  String get paywallF4 =>
      'Unterstütze eine unabhängige App — Gebetszeiten bleiben immer kostenlos';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Sonnenaufgang';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Ischa';

  @override
  String get imsakLabel => 'Imsak';

  @override
  String get iftarLabel => 'Iftar';

  @override
  String get hijriMonths =>
      'Muharram|Safar|Rabi al-Awwal|Rabi al-Achir|Dschumada al-Ula|Dschumada al-Achira|Radschab|Schaban|Ramadan|Schawwal|Dhu l-Qada|Dhu l-Hiddscha';

  @override
  String hijriDate(int day, String month, int year) {
    return '$day. $month $year';
  }

  @override
  String get compassPoints => 'N|NO|O|SO|S|SW|W|NW';

  @override
  String nextPrayerIn(String prayer) {
    return '$prayer in';
  }

  @override
  String get iftarIn => 'Iftar in';

  @override
  String get imsakIn => 'Imsak in';

  @override
  String atTime(String time) {
    return 'um $time';
  }

  @override
  String get changeCity => 'Stadt ändern';

  @override
  String get nowBadge => 'jetzt';

  @override
  String get notifyOn => 'Benachrichtigung an';

  @override
  String get notifyOff => 'Benachrichtigung aus';

  @override
  String notifyOnToast(String prayer) {
    return '$prayer: du wirst benachrichtigt';
  }

  @override
  String notifyOffToast(String prayer) {
    return '$prayer: keine Benachrichtigung';
  }

  @override
  String get monthlyTimes => 'Monatsübersicht';

  @override
  String get highLatitudeNote =>
      'Fajr und Ischa sind in dieser Jahreszeit Schätzungen';

  @override
  String get highLatitudeTitle => 'Zeiten in hohen Breiten';

  @override
  String get highLatitudeBody =>
      'Hier wird es um den Hochsommer nie ganz dunkel, daher lassen sich Fajr und Ischa nicht an der Dämmerung ablesen. Sie werden mit einer Regel für hohe Breiten geschätzt (Einstellungen). Wenn deine Moschee einen eigenen Gebetsplan hat, richte dich danach — in den Einstellungen kannst du jede Zeit um ein paar Minuten verschieben.';

  @override
  String get verseOfTheDay => 'Vers des Tages';

  @override
  String ramadanVerseTitle(int day) {
    return 'Vers zum $day. Ramadantag';
  }

  @override
  String get qiblaTitle => 'Qibla';

  @override
  String qiblaSummary(int degrees, String direction, String km) {
    return '$degrees° $direction · $km km bis zur Kaaba';
  }

  @override
  String qiblaDistance(String km) {
    return '$km km bis zur Kaaba';
  }

  @override
  String get qiblaHowTo =>
      'Der Winkel wird im Uhrzeigersinn von geografisch Nord gemessen. Auf diesem Gerät gibt es keinen Kompass: Finde Norden mit einem Kompass (oder an der Sonne) und richte dich nach diesem Winkel aus.';

  @override
  String get notifPromptTitle =>
      'Sollen wir dir zur Gebetszeit Bescheid geben?';

  @override
  String notifPromptBody(String city) {
    return 'Eine Benachrichtigung, wenn in $city eine Gebetszeit beginnt, und morgens ein Vers. Alles einzeln in den Einstellungen änderbar.';
  }

  @override
  String get notifPromptAction => 'Benachrichtigungen einschalten';

  @override
  String get notifDeniedToast =>
      'Benachrichtigungen sind aus. Du kannst sie in den Einstellungen deines Handys einschalten.';

  @override
  String get notNow => 'Nicht jetzt';

  @override
  String get exactTitle => 'Pünktlich auf die Minute';

  @override
  String get exactBody =>
      'Android kann Benachrichtigungen zum Akkusparen um einige Minuten verzögern. Erlaube „Wecker und Erinnerungen“, damit die Gebetszeiten pünktlich kommen.';

  @override
  String get exactAction => 'Erlauben';

  @override
  String ramadanDay(int day) {
    return '$day. Tag des Ramadan';
  }

  @override
  String get ramadanEve =>
      'Morgen beginnt der Ramadan — heute Nacht der erste Sahur';

  @override
  String ramadanInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Noch $days Tage bis Ramadan',
      one: 'Morgen ist Ramadan',
    );
    return '$_temp0';
  }

  @override
  String ramadanStarts(String date) {
    return 'Erster Fastentag: $date. Sahur in der Nacht davor.';
  }

  @override
  String get ramadanApproximate =>
      'Voraussichtliches Datum — kann sich nach der Bekanntgabe um einen Tag verschieben';

  @override
  String get qadrTonight => 'Heute Nacht ist die Nacht der Bestimmung';

  @override
  String get qadrNight => 'Heute Nacht: Lailat al-Qadr';

  @override
  String get iftarDuaTitle => 'Bittgebet zum Fastenbrechen';

  @override
  String get iftarDuaTransliteration =>
      'Allāhumma laka ṣumtu wa bika āmantu wa ʿalayka tawakkaltu wa ʿalā rizqika afṭartu.';

  @override
  String get iftarDuaMeaning =>
      'O Allah, für Dich habe ich gefastet, an Dich glaube ich, auf Dich vertraue ich, und mit Deiner Versorgung breche ich mein Fasten.';

  @override
  String get eidTitle => 'Gesegnetes Fest';

  @override
  String get eidBody =>
      'Möge Allah dein Fasten und deine Gebete annehmen. Ein gesegnetes Ramadanfest dir und deinen Liebsten.';

  @override
  String get imsakiyeTitle => 'Imsakiye';

  @override
  String imsakiyeYear(int year) {
    return 'Ramadan $year';
  }

  @override
  String get thisMonth => 'Monat';

  @override
  String imsakiyeSummary(String start, String eid) {
    return 'Erstes Fasten $start · Fest $eid';
  }

  @override
  String get imsakiyeFooter =>
      'Zur Imsak-Zeit mit dem Essen aufhören, zur Iftar-Zeit das Fasten brechen. Die Zeiten folgen deiner Berechnungsmethode und deinen Anpassungen.';

  @override
  String get colDay => 'Tag';

  @override
  String get colHijri => 'Hidschri';

  @override
  String get colSunrise => 'Sonne';

  @override
  String get setupTitle => 'Wo betest du?';

  @override
  String get setupBody =>
      'Wähle deine Stadt, um ihre Gebetszeiten zu sehen. Sie werden auf deinem Handy berechnet — ohne Konto, ohne Standortverfolgung.';

  @override
  String get cityPickerTitle => 'Stadt wählen';

  @override
  String get citySearchHint => 'Stadt oder Stadtteil suchen';

  @override
  String get useMyLocation => 'Meinen Standort verwenden';

  @override
  String get useMyLocationHint =>
      'Einmalig und ungefähr — nur um deine Stadt zu finden';

  @override
  String get recentCities => 'Zuletzt';

  @override
  String get popularCities => 'Größte Städte';

  @override
  String get searchResults => 'Ergebnisse';

  @override
  String noCityFound(String query) {
    return 'Kein Ort namens „$query“. Versuch es mit einer größeren Stadt in der Nähe.';
  }

  @override
  String get locationDenied =>
      'Versuch es noch einmal oder wähle deine Stadt aus der Liste unten.';

  @override
  String get locationOffTitle => 'Ortungsdienste sind aus';

  @override
  String get locationDisabledBody =>
      'Die Ortungsdienste sind auf diesem Handy aus. Schalte sie in den Einstellungen ein oder wähle deine Stadt einfach aus der Liste.';

  @override
  String get locationDeniedForeverBody =>
      'Der Standortzugriff ist für diese App ausgeschaltet. Du kannst ihn in den Einstellungen erlauben oder deine Stadt einfach aus der Liste wählen.';

  @override
  String get locationFailed =>
      'Dein Handy konnte gerade keinen Standort ermitteln. Wähle deine Stadt einfach aus der Liste — das geht ganz schnell.';

  @override
  String get openSettings => 'Einstellungen öffnen';

  @override
  String get versesTitle => 'Verse';

  @override
  String get favoritesTab => 'Gespeichert';

  @override
  String get allVersesTab => 'Alle';

  @override
  String favoritesCount(int count, int max) {
    return '$count von $max gespeichert';
  }

  @override
  String get favoritesUnlimited => 'Unbegrenzt';

  @override
  String get favoritesEmptyTitle => 'Noch keine gespeicherten Verse';

  @override
  String get favoritesEmptyBody =>
      'Tippe bei einem Vers auf das Herz, um ihn hier aufzubewahren.';

  @override
  String favoritesLimit(int max) {
    return 'Kostenlos kannst du $max Verse speichern.';
  }

  @override
  String get themeAll => 'Alle';

  @override
  String get themeMercy => 'Barmherzigkeit';

  @override
  String get themeHope => 'Hoffnung';

  @override
  String get themePatience => 'Geduld';

  @override
  String get themeGratitude => 'Dankbarkeit';

  @override
  String get themeDua => 'Bittgebet';

  @override
  String get themeRemembrance => 'Gedenken';

  @override
  String get themePrayer => 'Gebet';

  @override
  String get themeTrust => 'Gottvertrauen';

  @override
  String get themeForgiveness => 'Vergebung';

  @override
  String get themeCharacter => 'Charakter';

  @override
  String get themeFamily => 'Familie';

  @override
  String get themeQuran => 'Der Koran';

  @override
  String relatedVerses(String theme) {
    return 'Weitere Verse: $theme';
  }

  @override
  String get verseTitle => 'Vers';

  @override
  String get verseFavorite => 'Speichern';

  @override
  String get verseUnfavorite => 'Aus Gespeicherten entfernen';

  @override
  String get verseSaved => 'Gespeichert';

  @override
  String get verseCopy => 'Kopieren';

  @override
  String get verseCopied => 'Kopiert';

  @override
  String get verseShare => 'Teilen';

  @override
  String get verseSourceNote =>
      'Arabisch: Tanzil-Korantext (Uthmani, tanzil.net, CC BY 3.0). Übersetzungen: Elmalılı Hamdi Yazır (Türkisch), M. M. Pickthall (Englisch), Kemenag RI (Indonesisch).';

  @override
  String shareSources(String translator) {
    return 'Arabisch: Tanzil.net · Übersetzung: $translator';
  }

  @override
  String get translatorYazir => 'Elmalılı Hamdi Yazır';

  @override
  String get translatorPickthall => 'M. M. Pickthall';

  @override
  String get translatorKemenag => 'Kemenag RI';

  @override
  String get settingsTimes => 'Gebetszeiten';

  @override
  String get settingsCity => 'Stadt';

  @override
  String get settingsCityNone => 'Nicht gewählt';

  @override
  String get settingsMethod => 'Berechnungsmethode';

  @override
  String get methodHint =>
      'Fajr- / Ischa-Winkel. Wähle, was deine Moschee oder Gemeinde verwendet.';

  @override
  String get settingsAsr => 'Asr';

  @override
  String get madhabStandard => 'Standard (Schafiʿi, Maliki, Hanbali)';

  @override
  String get madhabHanafi => 'Hanafi (späteres Asr)';

  @override
  String get settingsHighLatitude => 'Regel für hohe Breiten';

  @override
  String get highLatAuto => 'Automatisch';

  @override
  String get highLatMiddle => 'Mitte der Nacht';

  @override
  String get highLatSeventh => 'Ein Siebtel der Nacht';

  @override
  String get highLatAngle => 'Dämmerungswinkel';

  @override
  String get settingsAdjustments => 'Minutenkorrektur';

  @override
  String get settingsAdjustmentsNone => 'Keine';

  @override
  String get adjustmentsHint =>
      'Verschiebe eine Zeit um bis zu 10 Minuten, z. B. passend zu deiner Moschee. Die Benachrichtigungen folgen.';

  @override
  String get adjustLess => 'Eine Minute früher';

  @override
  String get adjustMore => 'Eine Minute später';

  @override
  String get adjustReset => 'Alle zurücksetzen';

  @override
  String get settingsHijri => 'Hidschri-Datum';

  @override
  String get hijriHint =>
      'Das Hidschri-Datum folgt dem Umm-al-Qura-Kalender. Wenn der Mond in deinem Land einen Tag früher oder später gesichtet wird, passe es hier an.';

  @override
  String get hijriNoAdjustment => 'Umm al-Qura';

  @override
  String hijriDays(String days) {
    return '$days Tage';
  }

  @override
  String get settingsMeal => 'Sprache der Übersetzung';

  @override
  String get mealHint =>
      'Das Arabische wird immer angezeigt; wähle die Übersetzung darunter.';

  @override
  String get mealTr => 'Türkçe';

  @override
  String get mealEn => 'English';

  @override
  String get mealId => 'Bahasa Indonesia';

  @override
  String get settingsMore => 'Mehr';

  @override
  String get settingsNotifications => 'Benachrichtigungen';

  @override
  String get settingsNotificationsSubtitle =>
      'Gebetszeiten, Erinnerungen, Vers des Tages, Ramadan';

  @override
  String get sourcesTitle => 'Quellen & Lizenzen';

  @override
  String get sourcesSubtitle => 'Korantext, Übersetzungen, Städte, Berechnung';

  @override
  String get methodDiyanet => 'Diyanet (Türkei)';

  @override
  String get methodMwl => 'Muslimische Weltliga';

  @override
  String get methodIsna => 'ISNA (Nordamerika)';

  @override
  String get methodEgypt => 'Ägyptische Vermessungsbehörde';

  @override
  String get methodKarachi => 'Karatschi (Islamische Wissenschaften)';

  @override
  String get methodUmmAlQura => 'Umm al-Qura (Mekka)';

  @override
  String get methodKemenag => 'Kemenag (Indonesien)';

  @override
  String get methodSingapore => 'MUIS / JAKIM (Singapur, Malaysia)';

  @override
  String get methodUoif => 'UOIF (Frankreich, 12°)';

  @override
  String get methodMoonsighting => 'Moonsighting Committee';

  @override
  String get methodDubai => 'Dubai (VAE)';

  @override
  String get methodQatar => 'Katar';

  @override
  String get methodKuwait => 'Kuwait';

  @override
  String get methodGulf => 'Golfregion';

  @override
  String get methodJordan => 'Jordanien';

  @override
  String get methodMorocco => 'Marokko';

  @override
  String get methodTunisia => 'Tunesien';

  @override
  String get methodAlgeria => 'Algerien';

  @override
  String get methodRussia => 'Russland (DUM)';

  @override
  String get methodPortugal => 'Portugal (CIL)';

  @override
  String get methodTehran => 'Teheran (Geophysik)';

  @override
  String get notifPrayerTimes => 'Gebetszeiten';

  @override
  String get notifBefore => 'Vorher';

  @override
  String get notifBeforeNone => 'Keine Erinnerung';

  @override
  String minutesBefore(int minutes) {
    return '$minutes Min. vorher';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes Min.';
  }

  @override
  String get notifSound => 'Ton';

  @override
  String get notifSoundHint => 'Zur Gebetszeit';

  @override
  String get soundSystem => 'Ton des Handys';

  @override
  String get soundChime => 'Sanfter Gong';

  @override
  String get soundSilent => 'Lautlos';

  @override
  String get notifVerse => 'Täglicher Vers';

  @override
  String get notifVerseDaily => 'Vers des Tages';

  @override
  String get notifVerseHint => 'Arabisch und Übersetzung, zum Lesen antippen';

  @override
  String notifVerseSlot(int number) {
    return 'Vers $number';
  }

  @override
  String get notifVerseExtra => 'Ein weiterer Vers';

  @override
  String get notifRamadan => 'Ramadan';

  @override
  String get notifSahur => 'Sahur-Wecker';

  @override
  String notifSahurHint(int minutes) {
    return '$minutes Minuten vor Imsak';
  }

  @override
  String get notifSahurBefore => 'Wie früh';

  @override
  String get notifIftar => 'Iftar';

  @override
  String get notifIftarHint => 'Wenn das Fasten gebrochen wird';

  @override
  String get notifEid => 'Festgruß';

  @override
  String get notifOffBanner =>
      'Benachrichtigungen sind für diese App ausgeschaltet, es kommt nichts an.';

  @override
  String notifUntil(String date) {
    return 'Benachrichtigungen sind bis $date geplant.';
  }

  @override
  String get notifIosHint =>
      'Das iPhone hält nur eine begrenzte Anzahl im Voraus; öffne die App ab und zu, damit es weitergeht.';

  @override
  String notifPrayerTitle(String prayer, String city, String time) {
    return '$prayer — $city $time';
  }

  @override
  String get notifBodyFajr => 'Es ist Zeit für das Morgengebet.';

  @override
  String get notifBodySunrise =>
      'Die Sonne ist aufgegangen; die Zeit für Fajr ist vorbei.';

  @override
  String get notifBodyPrayer => 'Es ist Gebetszeit.';

  @override
  String notifPreAlertTitle(String prayer, int minutes) {
    return '$prayer in $minutes Min.';
  }

  @override
  String notifPreAlertBody(String city, String time) {
    return '$city · $time';
  }

  @override
  String get notifSahurTitle => 'Zeit für Sahur';

  @override
  String notifSahurBody(int minutes, String time, String city) {
    return 'Noch $minutes Minuten bis zum Fastenbeginn um $time ($city).';
  }

  @override
  String notifIftarTitle(String city, String time) {
    return 'Iftar — $city $time';
  }

  @override
  String get notifIftarBody => 'Möge Allah dein Fasten annehmen.';

  @override
  String notifVerseTitle(String reference) {
    return 'Vers des Tages · $reference';
  }

  @override
  String get notifRenewTitle => 'Gebetsbenachrichtigungen behalten';

  @override
  String notifRenewBody(String until) {
    return 'Sie sind bis $until geplant. Öffne die App, um die nächsten Tage zu planen.';
  }

  @override
  String get channelPrayer => 'Gebetszeiten';

  @override
  String get channelPrayerDescription => 'Wenn eine Gebetszeit beginnt';

  @override
  String get channelReminder => 'Erinnerungen vor dem Gebet';

  @override
  String get channelReminderDescription =>
      'Einige Minuten vor einer Gebetszeit';

  @override
  String get channelRamadan => 'Ramadan';

  @override
  String get channelRamadanDescription => 'Sahur, Iftar und Fest';

  @override
  String get channelVerse => 'Täglicher Vers';

  @override
  String get channelVerseDescription => 'Jeden Tag ein Vers aus dem Koran';

  @override
  String get srcTanzil => 'Korantext — Tanzil-Projekt';

  @override
  String get srcTanzilBody =>
      'Tanzil-Korantext (Uthmani), © 2007–2026 Tanzil-Projekt, CC BY 3.0. Unverändert wiedergegeben.';

  @override
  String get srcMeals => 'Übersetzungen';

  @override
  String get srcMealsBody =>
      'Türkisch: Elmalılı Hamdi Yazır (gemeinfrei). Englisch: Mohammed Marmaduke Pickthall, 1930 (gemeinfrei). Indonesisch: Kementerian Agama Republik Indonesia. Über api.alquran.cloud.';

  @override
  String get srcTimes => 'Astronomie der Gebetszeiten';

  @override
  String get srcTimesBody =>
      'Adhan (adhan-js von Batoul Apps, MIT; adhan_dart, MIT), an seinen Referenzzeiten geprüft. Die Diyanet-Methode berechnet die App selbst.';

  @override
  String get srcDiyanet => 'Diyanet-Gebetspläne';

  @override
  String get srcDiyanetBody =>
      'Die Diyanet-Methode ist an den offiziellen Plänen 2026 des Präsidiums für Religionsangelegenheiten für 25 Städte getestet (±1 Minute).';

  @override
  String get srcHijri => 'Hidschri-Kalender';

  @override
  String get srcHijriBody =>
      'Umm-al-Qura-Kalender (Paket hijri, BSD-2). Ramadan 1448 nach der Bekanntgabe der Diyanet.';

  @override
  String get srcGeonames => 'Städte — GeoNames';

  @override
  String get srcGeonamesBody =>
      'Städtenamen, Koordinaten und Zeitzonen von GeoNames (geonames.org), lizenziert unter CC BY 4.0.';

  @override
  String get srcFont => 'Arabische Schrift — Amiri Quran';

  @override
  String get srcFontBody =>
      '© The Amiri Project Authors, SIL Open Font License 1.1.';

  @override
  String get srcSound => 'Benachrichtigungston';

  @override
  String get srcSoundBody =>
      'Der sanfte Gong wurde für diese App synthetisiert; keine fremde Aufnahme.';

  @override
  String get srcAllLicenses => 'Alle Open-Source-Lizenzen';

  @override
  String get locating => 'Standort wird ermittelt …';

  @override
  String get locatingHint => 'Das kann ein paar Sekunden dauern';

  @override
  String locationFound(String place) {
    return 'Gefunden: $place';
  }

  @override
  String get locationFoundHint => 'Deine Gebetszeiten werden vorbereitet …';

  @override
  String get locationDeniedTitle => 'Standort nicht erlaubt';

  @override
  String get locationBlockedTitle => 'Standort für diese App aus';

  @override
  String get locationNotFoundTitle => 'Standort nicht gefunden';

  @override
  String get pickFromList => 'Aus der Liste wählen';

  @override
  String get browseTurkeyTitle => 'Türkei nach Provinz und Bezirk';

  @override
  String browseTurkeyBody(int count) {
    return '81 Provinzen · $count Bezirke, wie in der Diyanet-Liste';
  }

  @override
  String get provincesTitle => 'Provinz wählen';

  @override
  String get provinceSearchHint => 'Provinz oder Kennzeichen-Nummer';

  @override
  String districtCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bezirke',
      one: '1 Bezirk',
    );
    return '$_temp0';
  }

  @override
  String get districtSearchHint => 'Bezirk suchen';

  @override
  String get provinceCentre => 'Provinzhauptstadt';

  @override
  String get cityCentre => 'Stadtzentrum';

  @override
  String get nearbyCities => 'In deiner Region';

  @override
  String noDistrictFound(String query) {
    return 'Nichts passt zu \"$query\".';
  }

  @override
  String get qiblaLiveHowTo =>
      'Halte dein Handy waagerecht und dreh dich langsam, bis die Kaaba die Markierung oben erreicht. Das Handy vibriert sanft, wenn du zur Qibla blickst.';

  @override
  String qiblaTurnRight(int degrees) {
    return '$degrees° nach rechts drehen';
  }

  @override
  String qiblaTurnLeft(int degrees) {
    return '$degrees° nach links drehen';
  }

  @override
  String get qiblaAligned => 'Du blickst zur Qibla';

  @override
  String get qiblaWaiting => 'Kompass wird gestartet …';

  @override
  String qiblaAngle(int degrees, String direction) {
    return 'Qibla bei $degrees° ($direction)';
  }

  @override
  String get qiblaCalibrate =>
      'Kompass kalibrieren: Bewege dein Handy ein paar Mal in Form einer 8.';

  @override
  String get qiblaDisturbed =>
      'Metall oder ein Magnet ist vielleicht in der Nähe (Hülle, Tisch, Auto). Geh ein Stück weg.';

  @override
  String get qiblaHoldFlat => 'Halte dein Handy waagerecht.';

  @override
  String qiblaDeclination(String degrees) {
    return 'Die Missweisung hier ($degrees°) wird berücksichtigt.';
  }

  @override
  String get holyThreeMonths => 'Beginn der drei heiligen Monate';

  @override
  String get holyRegaip => 'Regaib-Nacht';

  @override
  String get holyMirac => 'Nacht der Himmelfahrt (Miradsch)';

  @override
  String get holyBerat => 'Berat-Nacht';

  @override
  String get holyRamadanStart => 'Erster Tag des Ramadan';

  @override
  String get holyQadr => 'Nacht der Bestimmung';

  @override
  String get holyEidFitr => 'Ramadanfest';

  @override
  String get holyEidAdha => 'Opferfest';

  @override
  String holyHijriNewYear(int year) {
    return 'Islamisches Neujahr $year';
  }

  @override
  String get holyAshura => 'Aschura-Tag';

  @override
  String get holyMawlid => 'Nacht des Maulid';

  @override
  String holyTonightTitle(String name) {
    return 'Heute Nacht: $name';
  }

  @override
  String holyTomorrowTitle(String name) {
    return 'Morgen: $name';
  }

  @override
  String get holyNightBody =>
      'Eine gesegnete Nacht – mögen deine Gebete angenommen werden.';

  @override
  String get holyQadrBody =>
      'Besser als tausend Monate. Mögen deine Gebete angenommen werden.';

  @override
  String get holyEidBody => 'Schon jetzt ein gesegnetes Fest!';

  @override
  String get holyRamadanBody =>
      'Das erste Sahur ist heute Nacht. Ramadan Mubarak!';

  @override
  String get holyThreeMonthsBody =>
      'Radschab, Schaban und Ramadan: gesegnete Monate!';

  @override
  String get holyDayBody => 'Möge er dir Gutes bringen.';

  @override
  String get fridayTitle => 'Gesegneten Freitag';

  @override
  String fridayBody(String time, String city) {
    return 'Dhuhr ist um $time ($city): ein guter Moment, sich auf das Freitagsgebet vorzubereiten.';
  }

  @override
  String get channelHolyDays => 'Heilige Tage und Freitag';

  @override
  String get channelHolyDaysDescription =>
      'Heilige Nächte, Feste und die Freitagserinnerung';

  @override
  String get holyDaysTitle => 'Heilige Tage';

  @override
  String get holyDaysSubtitle => 'Heilige Nächte, Feste, islamisches Neujahr';

  @override
  String holyIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'In $days Tagen',
      one: 'Morgen',
      zero: 'Heute',
    );
    return '$_temp0';
  }

  @override
  String get holyTonight => 'Heute Nacht';

  @override
  String holyNightOf(String date) {
    return '$date, abends';
  }

  @override
  String get holyDaysSource =>
      'Daten nach dem Kalender des türkischen Religionsamts (Diyanet). Örtliche Ankündigungen können um einen Tag abweichen.';

  @override
  String get holyDaysEmpty =>
      'Mehr steht im aktuellen Kalender nicht. Ein Update bringt das nächste Jahr.';

  @override
  String get holyDaysNotify => 'An heilige Nächte und Feste erinnern';

  @override
  String get holyDaysNotifyHint =>
      'Vor Maghrib in einer heiligen Nacht; am Vorabend eines Festes oder heiligen Tages';

  @override
  String get fridayNotify => 'Freitagserinnerung';

  @override
  String fridayNotifyHint(int minutes) {
    return 'Freitags, $minutes Minuten vor Dhuhr';
  }

  @override
  String get holyDaysAll => 'Alle heiligen Tage';
}
