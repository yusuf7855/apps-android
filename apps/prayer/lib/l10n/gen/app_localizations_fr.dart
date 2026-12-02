// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get navToday => 'Aujourd\'hui';

  @override
  String get navTimes => 'Horaires';

  @override
  String get navVerses => 'Versets';

  @override
  String get navSettings => 'Réglages';

  @override
  String get onboarding1Title => 'Les horaires de prière, toujours avec toi';

  @override
  String get onboarding1Body =>
      'Calculés sur ton téléphone selon la méthode de ta communauté — UOIF, Ligue islamique mondiale, Diyanet et d\'autres. Hors ligne, partout.';

  @override
  String get onboarding2Title => 'Ne manque plus aucune prière';

  @override
  String get onboarding2Body =>
      'Une notification douce à l\'heure, un rappel avant si tu veux, et chaque jour un verset du Coran.';

  @override
  String get onboarding3Title => 'Un verset chaque jour';

  @override
  String get onboarding3Body =>
      'Chaque matin, un verset différent du Coran sur ton écran verrouillé, en arabe avec sa signification — et pendant le Ramadan, un pour chaque jour du mois.';

  @override
  String get paywallF1 => 'Versets favoris illimités';

  @override
  String get paywallF2 => 'Jusqu\'à trois versets par jour';

  @override
  String get paywallF3 => 'Sans publicité';

  @override
  String get paywallF4 =>
      'Soutiens une appli indépendante — les horaires de prière restent toujours gratuits';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Lever du soleil';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get imsakLabel => 'Imsak';

  @override
  String get iftarLabel => 'Iftar';

  @override
  String get hijriMonths =>
      'Mouharram|Safar|Rabia al-awwal|Rabia ath-thani|Joumada al-oula|Joumada ath-thania|Rajab|Chaabane|Ramadan|Chawwal|Dhou al-qi\'da|Dhou al-hijja';

  @override
  String hijriDate(int day, String month, int year) {
    return '$day $month $year';
  }

  @override
  String get compassPoints => 'N|NE|E|SE|S|SO|O|NO';

  @override
  String nextPrayerIn(String prayer) {
    return '$prayer dans';
  }

  @override
  String get iftarIn => 'Iftar dans';

  @override
  String get imsakIn => 'Imsak dans';

  @override
  String atTime(String time) {
    return 'à $time';
  }

  @override
  String get changeCity => 'Changer de ville';

  @override
  String get nowBadge => 'maintenant';

  @override
  String get notifyOn => 'Notification activée';

  @override
  String get notifyOff => 'Notification désactivée';

  @override
  String notifyOnToast(String prayer) {
    return '$prayer : tu seras prévenu';
  }

  @override
  String notifyOffToast(String prayer) {
    return '$prayer : pas de notification';
  }

  @override
  String get monthlyTimes => 'Horaires du mois';

  @override
  String get highLatitudeNote => 'Fajr et Isha sont estimés en cette saison';

  @override
  String get highLatitudeTitle => 'Horaires aux hautes latitudes';

  @override
  String get highLatitudeBody =>
      'Ici, autour du solstice d\'été, le ciel ne devient jamais complètement noir : Fajr et Isha ne peuvent pas être déterminés par le crépuscule. Ils sont estimés avec une règle pour les hautes latitudes (Réglages). Si ta mosquée publie son propre calendrier, suis-le — tu peux décaler chaque horaire de quelques minutes dans les Réglages.';

  @override
  String get verseOfTheDay => 'Verset du jour';

  @override
  String ramadanVerseTitle(int day) {
    return 'Verset du $dayᵉ jour du Ramadan';
  }

  @override
  String get qiblaTitle => 'Qibla';

  @override
  String qiblaSummary(int degrees, String direction, String km) {
    return '$degrees° $direction · $km km jusqu\'à la Kaaba';
  }

  @override
  String qiblaDistance(String km) {
    return '$km km jusqu\'à la Kaaba';
  }

  @override
  String get qiblaHowTo =>
      'L\'angle est mesuré dans le sens des aiguilles d\'une montre depuis le nord géographique. Cet appareil n\'a pas de boussole : trouve le nord avec une boussole (ou le soleil), puis tourne-toi vers cet angle.';

  @override
  String get notifPromptTitle => 'On te prévient à l\'heure de la prière ?';

  @override
  String notifPromptBody(String city) {
    return 'Une notification au début de chaque prière à $city, et un verset le matin. Tout se règle un par un dans les Réglages.';
  }

  @override
  String get notifPromptAction => 'Activer les notifications';

  @override
  String get notifDeniedToast =>
      'Les notifications sont désactivées. Tu peux les activer dans les réglages du téléphone.';

  @override
  String get notNow => 'Plus tard';

  @override
  String get exactTitle => 'À la minute près, à chaque fois';

  @override
  String get exactBody =>
      'Android peut retarder les notifications de quelques minutes pour économiser la batterie. Autorise « Alarmes et rappels » pour que les horaires arrivent pile à l\'heure.';

  @override
  String get exactAction => 'Autoriser';

  @override
  String ramadanDay(int day) {
    return '$dayᵉ jour du Ramadan';
  }

  @override
  String get ramadanEve =>
      'Le Ramadan commence demain — premier suhour cette nuit';

  @override
  String ramadanInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ramadan dans $days jours',
      one: 'Le Ramadan, c\'est demain',
    );
    return '$_temp0';
  }

  @override
  String ramadanStarts(String date) {
    return 'Premier jour de jeûne : $date. Suhour la nuit d\'avant.';
  }

  @override
  String get ramadanApproximate =>
      'Date prévue — peut bouger d\'un jour à l\'annonce';

  @override
  String get qadrTonight => 'Cette nuit est Laylat al-Qadr';

  @override
  String get qadrNight => 'Cette nuit : Laylat al-Qadr';

  @override
  String get iftarDuaTitle => 'Invocation de la rupture du jeûne';

  @override
  String get iftarDuaTransliteration =>
      'Allāhumma laka ṣumtu wa bika āmantu wa ʿalayka tawakkaltu wa ʿalā rizqika afṭartu.';

  @override
  String get iftarDuaMeaning =>
      'Ô Allah, c\'est pour Toi que j\'ai jeûné, en Toi que je crois, en Toi que je place ma confiance, et c\'est avec Ta subsistance que je romps mon jeûne.';

  @override
  String get eidTitle => 'Aïd Moubarak';

  @override
  String get eidBody =>
      'Qu\'Allah accepte ton jeûne et tes prières. Bonne fête à toi et à tes proches.';

  @override
  String get imsakiyeTitle => 'Imsakiye';

  @override
  String imsakiyeYear(int year) {
    return 'Ramadan $year';
  }

  @override
  String get thisMonth => 'Mois';

  @override
  String imsakiyeSummary(String start, String eid) {
    return 'Premier jeûne $start · Aïd $eid';
  }

  @override
  String get imsakiyeFooter =>
      'Arrête de manger à l\'heure de l\'imsak et romps le jeûne à l\'iftar. Les horaires suivent ta méthode de calcul et tes ajustements.';

  @override
  String get colDay => 'Jour';

  @override
  String get colHijri => 'Hégire';

  @override
  String get colSunrise => 'Lever';

  @override
  String get setupTitle => 'Où pries-tu ?';

  @override
  String get setupBody =>
      'Choisis ta ville pour voir ses horaires de prière. Ils sont calculés sur ton téléphone — sans compte, sans suivi de position.';

  @override
  String get cityPickerTitle => 'Choisis ta ville';

  @override
  String get citySearchHint => 'Chercher une ville ou un quartier';

  @override
  String get useMyLocation => 'Utiliser ma position';

  @override
  String get useMyLocationHint =>
      'Une fois, approximativement — juste pour trouver ta ville';

  @override
  String get recentCities => 'Récentes';

  @override
  String get popularCities => 'Grandes villes';

  @override
  String get searchResults => 'Résultats';

  @override
  String noCityFound(String query) {
    return 'Aucun lieu nommé « $query ». Essaie une grande ville proche.';
  }

  @override
  String get locationDenied =>
      'Réessaie ou choisis ta ville dans la liste ci-dessous.';

  @override
  String get locationOffTitle => 'La localisation est désactivée';

  @override
  String get locationDisabledBody =>
      'La localisation est désactivée sur ce téléphone. Active-la dans les réglages ou choisis simplement ta ville dans la liste.';

  @override
  String get locationDeniedForeverBody =>
      'L\'accès à la position est désactivé pour cette appli. Tu peux l\'autoriser dans les réglages ou simplement choisir ta ville dans la liste.';

  @override
  String get locationFailed =>
      'Ton téléphone n\'a pas pu obtenir de position pour l\'instant. Choisis ta ville dans la liste, ça ne prend qu\'un instant.';

  @override
  String get openSettings => 'Ouvrir les réglages';

  @override
  String get versesTitle => 'Versets';

  @override
  String get favoritesTab => 'Enregistrés';

  @override
  String get allVersesTab => 'Tous';

  @override
  String favoritesCount(int count, int max) {
    return '$count sur $max enregistrés';
  }

  @override
  String get favoritesUnlimited => 'Illimité';

  @override
  String get favoritesEmptyTitle => 'Aucun verset enregistré';

  @override
  String get favoritesEmptyBody =>
      'Touche le cœur d\'un verset pour le garder ici.';

  @override
  String favoritesLimit(int max) {
    return 'Tu peux enregistrer $max versets gratuitement.';
  }

  @override
  String get themeAll => 'Tous';

  @override
  String get themeMercy => 'Miséricorde';

  @override
  String get themeHope => 'Espoir';

  @override
  String get themePatience => 'Patience';

  @override
  String get themeGratitude => 'Gratitude';

  @override
  String get themeDua => 'Invocation';

  @override
  String get themeRemembrance => 'Rappel d\'Allah';

  @override
  String get themePrayer => 'Prière';

  @override
  String get themeTrust => 'Confiance';

  @override
  String get themeForgiveness => 'Pardon';

  @override
  String get themeCharacter => 'Bon caractère';

  @override
  String get themeFamily => 'Famille';

  @override
  String get themeQuran => 'Le Coran';

  @override
  String relatedVerses(String theme) {
    return 'Autres versets : $theme';
  }

  @override
  String get verseTitle => 'Verset';

  @override
  String get verseFavorite => 'Enregistrer';

  @override
  String get verseUnfavorite => 'Retirer des enregistrés';

  @override
  String get verseSaved => 'Enregistré';

  @override
  String get verseCopy => 'Copier';

  @override
  String get verseCopied => 'Copié';

  @override
  String get verseShare => 'Partager';

  @override
  String get verseSourceNote =>
      'Arabe : texte coranique Tanzil (uthmani, tanzil.net, CC BY 3.0). Traductions : Elmalılı Hamdi Yazır (turc), M. M. Pickthall (anglais), Kemenag RI (indonésien).';

  @override
  String shareSources(String translator) {
    return 'Arabe : Tanzil.net · Traduction : $translator';
  }

  @override
  String get translatorYazir => 'Elmalılı Hamdi Yazır';

  @override
  String get translatorPickthall => 'M. M. Pickthall';

  @override
  String get translatorKemenag => 'Kemenag RI';

  @override
  String get settingsTimes => 'Horaires de prière';

  @override
  String get settingsCity => 'Ville';

  @override
  String get settingsCityNone => 'Non choisie';

  @override
  String get settingsMethod => 'Méthode de calcul';

  @override
  String get methodHint =>
      'Angles du Fajr / de l\'Isha. Choisis celle que suit ta mosquée ou ta communauté.';

  @override
  String get settingsAsr => 'Asr';

  @override
  String get madhabStandard => 'Standard (chaféite, malékite, hanbalite)';

  @override
  String get madhabHanafi => 'Hanafite (Asr plus tardif)';

  @override
  String get settingsHighLatitude => 'Règle des hautes latitudes';

  @override
  String get highLatAuto => 'Automatique';

  @override
  String get highLatMiddle => 'Milieu de la nuit';

  @override
  String get highLatSeventh => 'Un septième de la nuit';

  @override
  String get highLatAngle => 'Angle du crépuscule';

  @override
  String get settingsAdjustments => 'Ajustements en minutes';

  @override
  String get settingsAdjustmentsNone => 'Aucun';

  @override
  String get adjustmentsHint =>
      'Décale un horaire de 10 minutes au plus, par exemple pour suivre ta mosquée. Les notifications suivent.';

  @override
  String get adjustLess => 'Une minute plus tôt';

  @override
  String get adjustMore => 'Une minute plus tard';

  @override
  String get adjustReset => 'Tout réinitialiser';

  @override
  String get settingsHijri => 'Date hégirienne';

  @override
  String get hijriHint =>
      'La date hégirienne suit le calendrier Umm al-Qura. Si ton pays observe la lune un jour plus tôt ou plus tard, ajuste-la ici.';

  @override
  String get hijriNoAdjustment => 'Umm al-Qura';

  @override
  String hijriDays(String days) {
    return '$days jours';
  }

  @override
  String get settingsMeal => 'Langue de la traduction';

  @override
  String get mealHint =>
      'L\'arabe est toujours affiché ; choisis la traduction en dessous.';

  @override
  String get mealTr => 'Türkçe';

  @override
  String get mealEn => 'English';

  @override
  String get mealId => 'Bahasa Indonesia';

  @override
  String get settingsMore => 'Plus';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotificationsSubtitle =>
      'Horaires, rappels, verset du jour, Ramadan';

  @override
  String get sourcesTitle => 'Sources et licences';

  @override
  String get sourcesSubtitle => 'Texte du Coran, traductions, villes, calcul';

  @override
  String get methodDiyanet => 'Diyanet (Turquie)';

  @override
  String get methodMwl => 'Ligue islamique mondiale';

  @override
  String get methodIsna => 'ISNA (Amérique du Nord)';

  @override
  String get methodEgypt => 'Autorité égyptienne de géodésie';

  @override
  String get methodKarachi => 'Karachi (sciences islamiques)';

  @override
  String get methodUmmAlQura => 'Umm al-Qura (La Mecque)';

  @override
  String get methodKemenag => 'Kemenag (Indonésie)';

  @override
  String get methodSingapore => 'MUIS / JAKIM (Singapour, Malaisie)';

  @override
  String get methodUoif => 'UOIF (France, 12°)';

  @override
  String get methodMoonsighting => 'Moonsighting Committee';

  @override
  String get methodDubai => 'Dubaï (EAU)';

  @override
  String get methodQatar => 'Qatar';

  @override
  String get methodKuwait => 'Koweït';

  @override
  String get methodGulf => 'Région du Golfe';

  @override
  String get methodJordan => 'Jordanie';

  @override
  String get methodMorocco => 'Maroc';

  @override
  String get methodTunisia => 'Tunisie';

  @override
  String get methodAlgeria => 'Algérie';

  @override
  String get methodRussia => 'Russie (DUM)';

  @override
  String get methodPortugal => 'Portugal (CIL)';

  @override
  String get methodTehran => 'Téhéran (géophysique)';

  @override
  String get notifPrayerTimes => 'Horaires de prière';

  @override
  String get notifBefore => 'Avant';

  @override
  String get notifBeforeNone => 'Pas de rappel';

  @override
  String minutesBefore(int minutes) {
    return '$minutes min avant';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get notifSound => 'Son';

  @override
  String get notifSoundHint => 'À l\'heure de la prière';

  @override
  String get soundSystem => 'Son du téléphone';

  @override
  String get soundChime => 'Carillon doux';

  @override
  String get soundSilent => 'Silencieux';

  @override
  String get notifVerse => 'Verset quotidien';

  @override
  String get notifVerseDaily => 'Verset du jour';

  @override
  String get notifVerseHint => 'Arabe et traduction, touche pour lire';

  @override
  String notifVerseSlot(int number) {
    return 'Verset $number';
  }

  @override
  String get notifVerseExtra => 'Un verset de plus';

  @override
  String get notifRamadan => 'Ramadan';

  @override
  String get notifSahur => 'Réveil du suhour';

  @override
  String notifSahurHint(int minutes) {
    return '$minutes minutes avant l\'imsak';
  }

  @override
  String get notifSahurBefore => 'Combien de temps avant';

  @override
  String get notifIftar => 'Iftar';

  @override
  String get notifIftarHint => 'À l\'heure de rompre le jeûne';

  @override
  String get notifEid => 'Vœux de l\'Aïd';

  @override
  String get notifOffBanner =>
      'Les notifications sont désactivées pour cette appli : rien n\'arrivera.';

  @override
  String notifUntil(String date) {
    return 'Notifications programmées jusqu\'au $date.';
  }

  @override
  String get notifIosHint =>
      'L\'iPhone n\'en garde qu\'un nombre limité à l\'avance ; ouvre l\'appli de temps en temps pour qu\'elles continuent.';

  @override
  String notifPrayerTitle(String prayer, String city, String time) {
    return '$prayer — $city $time';
  }

  @override
  String get notifBodyFajr => 'C\'est l\'heure de la prière de l\'aube.';

  @override
  String get notifBodySunrise =>
      'Le soleil est levé ; le temps du Fajr est passé.';

  @override
  String get notifBodyPrayer => 'C\'est l\'heure de la prière.';

  @override
  String notifPreAlertTitle(String prayer, int minutes) {
    return '$prayer dans $minutes min';
  }

  @override
  String notifPreAlertBody(String city, String time) {
    return '$city · $time';
  }

  @override
  String get notifSahurTitle => 'C\'est l\'heure du suhour';

  @override
  String notifSahurBody(int minutes, String time, String city) {
    return 'Encore $minutes minutes avant le début du jeûne à $time ($city).';
  }

  @override
  String notifIftarTitle(String city, String time) {
    return 'Iftar — $city $time';
  }

  @override
  String get notifIftarBody => 'Qu\'Allah accepte ton jeûne.';

  @override
  String notifVerseTitle(String reference) {
    return 'Verset du jour · $reference';
  }

  @override
  String get notifRenewTitle => 'Garde tes notifications de prière';

  @override
  String notifRenewBody(String until) {
    return 'Elles sont programmées jusqu\'au $until. Ouvre l\'appli pour planifier les jours suivants.';
  }

  @override
  String get channelPrayer => 'Horaires de prière';

  @override
  String get channelPrayerDescription => 'Au début de chaque prière';

  @override
  String get channelReminder => 'Rappels avant la prière';

  @override
  String get channelReminderDescription => 'Quelques minutes avant une prière';

  @override
  String get channelRamadan => 'Ramadan';

  @override
  String get channelRamadanDescription => 'Suhour, iftar et Aïd';

  @override
  String get channelVerse => 'Verset quotidien';

  @override
  String get channelVerseDescription => 'Un verset du Coran chaque jour';

  @override
  String get srcTanzil => 'Texte du Coran — projet Tanzil';

  @override
  String get srcTanzilBody =>
      'Texte coranique Tanzil (uthmani), © 2007–2026 projet Tanzil, CC BY 3.0. Reproduit tel quel, jamais modifié.';

  @override
  String get srcMeals => 'Traductions';

  @override
  String get srcMealsBody =>
      'Turc : Elmalılı Hamdi Yazır (domaine public). Anglais : Mohammed Marmaduke Pickthall, 1930 (domaine public). Indonésien : Kementerian Agama Republik Indonesia. Via api.alquran.cloud.';

  @override
  String get srcTimes => 'Astronomie des horaires';

  @override
  String get srcTimesBody =>
      'Adhan (adhan-js de Batoul Apps, MIT ; adhan_dart, MIT), vérifié avec ses horaires de référence. La méthode Diyanet est calculée par l\'appli elle-même.';

  @override
  String get srcDiyanet => 'Calendriers de la Diyanet';

  @override
  String get srcDiyanetBody =>
      'La méthode Diyanet est testée avec les tableaux officiels 2026 de la Présidence des affaires religieuses de Turquie pour 25 villes (±1 minute).';

  @override
  String get srcHijri => 'Calendrier hégirien';

  @override
  String get srcHijriBody =>
      'Calendrier Umm al-Qura (paquet hijri, BSD-2). Dates du Ramadan 1448 selon l\'annonce de la Diyanet.';

  @override
  String get srcGeonames => 'Villes — GeoNames';

  @override
  String get srcGeonamesBody =>
      'Noms de villes, coordonnées et fuseaux horaires de GeoNames (geonames.org), sous licence CC BY 4.0.';

  @override
  String get srcFont => 'Police arabe — Amiri Quran';

  @override
  String get srcFontBody =>
      '© The Amiri Project Authors, SIL Open Font License 1.1.';

  @override
  String get srcSound => 'Son de notification';

  @override
  String get srcSoundBody =>
      'Le carillon doux est synthétisé pour cette appli ; aucun enregistrement de tiers.';

  @override
  String get srcAllLicenses => 'Toutes les licences open source';

  @override
  String get locating => 'Recherche de ta position…';

  @override
  String get locatingHint => 'Cela peut prendre quelques secondes';

  @override
  String locationFound(String place) {
    return 'Trouvé : $place';
  }

  @override
  String get locationFoundHint => 'Préparation de tes horaires…';

  @override
  String get locationDeniedTitle => 'Position non autorisée';

  @override
  String get locationBlockedTitle => 'Position désactivée pour cette appli';

  @override
  String get locationNotFoundTitle => 'Position introuvable';

  @override
  String get pickFromList => 'Choisir dans la liste';

  @override
  String get browseTurkeyTitle => 'Turquie par province et district';

  @override
  String browseTurkeyBody(int count) {
    return '81 provinces · $count districts';
  }

  @override
  String get provincesTitle => 'Choisis une province';

  @override
  String get provinceSearchHint => 'Province ou numéro de plaque';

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
  String get districtSearchHint => 'Chercher un district';

  @override
  String get provinceCentre => 'Chef-lieu de la province';

  @override
  String get cityCentre => 'Centre-ville';

  @override
  String get nearbyCities => 'Dans ta région';

  @override
  String noDistrictFound(String query) {
    return 'Rien ne correspond à « $query ».';
  }

  @override
  String get qiblaLiveHowTo =>
      'Tiens ton téléphone à plat et tourne lentement jusqu\'à ce que la Kaaba atteigne le repère du haut. Le téléphone vibre doucement quand tu fais face à la qibla.';

  @override
  String qiblaTurnRight(int degrees) {
    return 'Tourne de $degrees° vers la droite';
  }

  @override
  String qiblaTurnLeft(int degrees) {
    return 'Tourne de $degrees° vers la gauche';
  }

  @override
  String get qiblaAligned => 'Tu fais face à la qibla';

  @override
  String get qiblaWaiting => 'Démarrage de la boussole…';

  @override
  String qiblaAngle(int degrees, String direction) {
    return 'Qibla à $degrees° ($direction)';
  }

  @override
  String get qiblaCalibrate =>
      'Calibre la boussole : dessine un 8 avec ton téléphone plusieurs fois.';

  @override
  String get qiblaDisturbed =>
      'Du métal ou un aimant est peut-être proche (coque, bureau, voiture). Éloigne-toi un peu.';

  @override
  String get qiblaHoldFlat => 'Tiens ton téléphone à plat.';

  @override
  String qiblaDeclination(String degrees) {
    return 'La déclinaison magnétique ici ($degrees°) est prise en compte.';
  }

  @override
  String get holyThreeMonths => 'Début des trois mois sacrés';

  @override
  String get holyRegaip => 'Nuit de Ragaïb';

  @override
  String get holyMirac => 'Nuit du Mi\'raj';

  @override
  String get holyBerat => 'Nuit de la Bara\'a';

  @override
  String get holyRamadanStart => 'Premier jour du Ramadan';

  @override
  String get holyQadr => 'Nuit du Destin';

  @override
  String get holyEidFitr => 'Aïd al-Fitr';

  @override
  String get holyEidAdha => 'Aïd al-Adha';

  @override
  String holyHijriNewYear(int year) {
    return 'Nouvel An de l\'Hégire $year';
  }

  @override
  String get holyAshura => 'Jour d\'Achoura';

  @override
  String get holyMawlid => 'Nuit du Mawlid';

  @override
  String holyTonightTitle(String name) {
    return 'Cette nuit : $name';
  }

  @override
  String holyTomorrowTitle(String name) {
    return 'Demain : $name';
  }

  @override
  String get holyNightBody =>
      'Que cette nuit soit bénie et tes prières exaucées.';

  @override
  String get holyQadrBody =>
      'Meilleure que mille mois. Que tes prières soient exaucées.';

  @override
  String get holyEidBody => 'Aïd Moubarak par avance !';

  @override
  String get holyRamadanBody =>
      'Le premier shour est cette nuit. Ramadan Moubarak !';

  @override
  String get holyThreeMonthsBody =>
      'Rajab, Chaabane et Ramadan : que ces mois soient bénis.';

  @override
  String get holyDayBody => 'Qu\'il t\'apporte le bien.';

  @override
  String get fridayTitle => 'Joumou\'a Moubarak';

  @override
  String fridayBody(String time, String city) {
    return 'Le Dhuhr est à $time ($city) : un bon moment pour se préparer à la prière du vendredi.';
  }

  @override
  String get channelHolyDays => 'Jours saints et vendredi';

  @override
  String get channelHolyDaysDescription =>
      'Nuits saintes, Aïds et rappel du vendredi';

  @override
  String get holyDaysTitle => 'Jours saints';

  @override
  String get holyDaysSubtitle => 'Nuits saintes, Aïds, Nouvel An de l\'Hégire';

  @override
  String holyIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Dans $days jours',
      one: 'Demain',
      zero: 'Aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String get holyTonight => 'Cette nuit';

  @override
  String holyNightOf(String date) {
    return '$date, le soir';
  }

  @override
  String get holyDaysSource =>
      'Dates selon le calendrier religieux de la Présidence des affaires religieuses de Turquie (Diyanet). Les annonces locales peuvent différer d\'un jour.';

  @override
  String get holyDaysEmpty =>
      'C\'est tout pour le calendrier actuel. Une mise à jour apportera l\'année suivante.';

  @override
  String get holyDaysNotify => 'Me rappeler les nuits saintes et les Aïds';

  @override
  String get holyDaysNotifyHint =>
      'Avant le Maghrib d\'une nuit sainte ; la veille d\'un Aïd ou d\'un jour saint';

  @override
  String get fridayNotify => 'Rappel du vendredi';

  @override
  String fridayNotifyHint(int minutes) {
    return 'Le vendredi, $minutes minutes avant le Dhuhr';
  }

  @override
  String get holyDaysAll => 'Tous les jours saints';
}
