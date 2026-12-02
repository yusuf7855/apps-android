// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get navToday => 'Hoy';

  @override
  String get navTimes => 'Horarios';

  @override
  String get navVerses => 'Aleyas';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get onboarding1Title => 'Los horarios de oración, siempre contigo';

  @override
  String get onboarding1Body =>
      'Calculados en tu teléfono con el método de tu comunidad: Liga Musulmana Mundial, Diyanet, Kemenag y más. Sin conexión y en cualquier lugar.';

  @override
  String get onboarding2Title => 'No te pierdas ninguna oración';

  @override
  String get onboarding2Body =>
      'Un aviso suave a la hora, un recordatorio antes si quieres y cada día una aleya del Corán.';

  @override
  String get onboarding3Title => 'Una aleya cada día';

  @override
  String get onboarding3Body =>
      'Cada mañana, una aleya distinta del Corán en tu pantalla de bloqueo, en árabe y con su significado; en Ramadán, una para cada día del mes.';

  @override
  String get paywallF1 => 'Aleyas favoritas ilimitadas';

  @override
  String get paywallF2 => 'Hasta tres aleyas al día';

  @override
  String get paywallF3 => 'Sin anuncios';

  @override
  String get paywallF4 =>
      'Apoya una app independiente: los horarios de oración siempre serán gratis';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Amanecer';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Magrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get imsakLabel => 'Imsak';

  @override
  String get iftarLabel => 'Iftar';

  @override
  String get hijriMonths =>
      'Muharram|Safar|Rabi al-Awwal|Rabi al-Thani|Yumada al-Ula|Yumada al-Thani|Rayab|Shabán|Ramadán|Shawwal|Du al-Qada|Du al-Hiyya';

  @override
  String hijriDate(int day, String month, int year) {
    return '$day $month $year';
  }

  @override
  String get compassPoints => 'N|NE|E|SE|S|SO|O|NO';

  @override
  String nextPrayerIn(String prayer) {
    return '$prayer en';
  }

  @override
  String get iftarIn => 'Iftar en';

  @override
  String get imsakIn => 'Imsak en';

  @override
  String atTime(String time) {
    return 'a las $time';
  }

  @override
  String get changeCity => 'Cambiar ciudad';

  @override
  String get nowBadge => 'ahora';

  @override
  String get notifyOn => 'Aviso activado';

  @override
  String get notifyOff => 'Aviso desactivado';

  @override
  String notifyOnToast(String prayer) {
    return '$prayer: recibirás un aviso';
  }

  @override
  String notifyOffToast(String prayer) {
    return '$prayer: sin aviso';
  }

  @override
  String get monthlyTimes => 'Horarios del mes';

  @override
  String get highLatitudeNote => 'En esta época Fajr e Isha son estimaciones';

  @override
  String get highLatitudeTitle => 'Horarios en latitudes altas';

  @override
  String get highLatitudeBody =>
      'Aquí, alrededor del verano, el cielo nunca se oscurece del todo, así que Fajr e Isha no se pueden determinar por el crepúsculo. Se estiman con una regla para latitudes altas (Ajustes). Si tu mezquita publica su propio horario, síguelo: en Ajustes puedes mover cada hora unos minutos.';

  @override
  String get verseOfTheDay => 'Aleya del día';

  @override
  String ramadanVerseTitle(int day) {
    return 'Aleya del día $day de Ramadán';
  }

  @override
  String get qiblaTitle => 'Alquibla';

  @override
  String qiblaSummary(int degrees, String direction, String km) {
    return '$degrees° $direction · $km km hasta la Kaaba';
  }

  @override
  String qiblaDistance(String km) {
    return '$km km hasta la Kaaba';
  }

  @override
  String get qiblaHowTo =>
      'El ángulo se mide en el sentido de las agujas del reloj desde el norte geográfico. Este dispositivo no tiene brújula: busca el norte con una brújula (o el sol) y oriéntate a este ángulo.';

  @override
  String get notifPromptTitle => '¿Te avisamos a la hora de la oración?';

  @override
  String notifPromptBody(String city) {
    return 'Un aviso cuando empieza cada oración en $city y una aleya por la mañana. Puedes cambiar cada uno en Ajustes.';
  }

  @override
  String get notifPromptAction => 'Activar avisos';

  @override
  String get notifDeniedToast =>
      'Los avisos están desactivados. Puedes activarlos en los ajustes del teléfono.';

  @override
  String get notNow => 'Ahora no';

  @override
  String get exactTitle => 'Al minuto, siempre';

  @override
  String get exactBody =>
      'Android puede retrasar los avisos unos minutos para ahorrar batería. Permite «Alarmas y recordatorios» para que los horarios lleguen puntuales.';

  @override
  String get exactAction => 'Permitir';

  @override
  String ramadanDay(int day) {
    return 'Día $day de Ramadán';
  }

  @override
  String get ramadanEve => 'Ramadán empieza mañana: primer suhur esta noche';

  @override
  String ramadanInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ramadán en $days días',
      one: 'Ramadán es mañana',
    );
    return '$_temp0';
  }

  @override
  String ramadanStarts(String date) {
    return 'Primer día de ayuno: $date. Suhur la noche anterior.';
  }

  @override
  String get ramadanApproximate =>
      'Fecha prevista: puede moverse un día cuando se anuncie';

  @override
  String get qadrTonight => 'Esta noche es Laylat al-Qadr';

  @override
  String get qadrNight => 'Esta noche: Laylat al-Qadr';

  @override
  String get iftarDuaTitle => 'Súplica para romper el ayuno';

  @override
  String get iftarDuaTransliteration =>
      'Allāhumma laka ṣumtu wa bika āmantu wa ʿalayka tawakkaltu wa ʿalā rizqika afṭartu.';

  @override
  String get iftarDuaMeaning =>
      'Oh Allah, por Ti he ayunado, en Ti creo, en Ti confío y con Tu sustento rompo mi ayuno.';

  @override
  String get eidTitle => 'Eid Mubarak';

  @override
  String get eidBody =>
      'Que Allah acepte tu ayuno y tus oraciones. Feliz Eid para ti y tus seres queridos.';

  @override
  String get imsakiyeTitle => 'Imsakiye';

  @override
  String imsakiyeYear(int year) {
    return 'Ramadán $year';
  }

  @override
  String get thisMonth => 'Mes';

  @override
  String imsakiyeSummary(String start, String eid) {
    return 'Primer ayuno $start · Eid $eid';
  }

  @override
  String get imsakiyeFooter =>
      'Deja de comer a la hora del imsak y rompe el ayuno en el iftar. Los horarios siguen tu método de cálculo y tus ajustes.';

  @override
  String get colDay => 'Día';

  @override
  String get colHijri => 'Hégira';

  @override
  String get colSunrise => 'Salida';

  @override
  String get setupTitle => '¿Dónde rezas?';

  @override
  String get setupBody =>
      'Elige tu ciudad para ver sus horarios de oración. Se calculan en tu teléfono: sin cuenta, sin seguimiento de ubicación.';

  @override
  String get cityPickerTitle => 'Elige tu ciudad';

  @override
  String get citySearchHint => 'Busca una ciudad o un barrio';

  @override
  String get useMyLocation => 'Usar mi ubicación';

  @override
  String get useMyLocationHint =>
      'Una vez y de forma aproximada, solo para encontrar tu ciudad';

  @override
  String get recentCities => 'Recientes';

  @override
  String get popularCities => 'Ciudades principales';

  @override
  String get searchResults => 'Resultados';

  @override
  String noCityFound(String query) {
    return 'No hay ningún lugar llamado «$query». Prueba con una ciudad grande cercana.';
  }

  @override
  String get locationDenied =>
      'Vuelve a intentarlo o elige tu ciudad en la lista de abajo.';

  @override
  String get locationOffTitle => 'La ubicación está desactivada';

  @override
  String get locationDisabledBody =>
      'La ubicación está desactivada en este teléfono. Actívala en ajustes o simplemente elige tu ciudad en la lista.';

  @override
  String get locationDeniedForeverBody =>
      'El acceso a la ubicación está desactivado para esta app. Puedes permitirlo en ajustes o simplemente elegir tu ciudad en la lista.';

  @override
  String get locationFailed =>
      'Tu teléfono no pudo obtener la ubicación ahora. Elige tu ciudad en la lista: solo toma un momento.';

  @override
  String get openSettings => 'Abrir ajustes';

  @override
  String get versesTitle => 'Aleyas';

  @override
  String get favoritesTab => 'Guardadas';

  @override
  String get allVersesTab => 'Todas';

  @override
  String favoritesCount(int count, int max) {
    return '$count de $max guardadas';
  }

  @override
  String get favoritesUnlimited => 'Ilimitadas';

  @override
  String get favoritesEmptyTitle => 'Aún no has guardado aleyas';

  @override
  String get favoritesEmptyBody =>
      'Toca el corazón de una aleya para guardarla aquí.';

  @override
  String favoritesLimit(int max) {
    return 'Puedes guardar $max aleyas gratis.';
  }

  @override
  String get themeAll => 'Todas';

  @override
  String get themeMercy => 'Misericordia';

  @override
  String get themeHope => 'Esperanza';

  @override
  String get themePatience => 'Paciencia';

  @override
  String get themeGratitude => 'Gratitud';

  @override
  String get themeDua => 'Súplica';

  @override
  String get themeRemembrance => 'Recuerdo de Allah';

  @override
  String get themePrayer => 'Oración';

  @override
  String get themeTrust => 'Confianza';

  @override
  String get themeForgiveness => 'Perdón';

  @override
  String get themeCharacter => 'Buen carácter';

  @override
  String get themeFamily => 'Familia';

  @override
  String get themeQuran => 'El Corán';

  @override
  String relatedVerses(String theme) {
    return 'Más aleyas: $theme';
  }

  @override
  String get verseTitle => 'Aleya';

  @override
  String get verseFavorite => 'Guardar';

  @override
  String get verseUnfavorite => 'Quitar de guardadas';

  @override
  String get verseSaved => 'Guardada';

  @override
  String get verseCopy => 'Copiar';

  @override
  String get verseCopied => 'Copiada';

  @override
  String get verseShare => 'Compartir';

  @override
  String get verseSourceNote =>
      'Árabe: texto coránico Tanzil (uthmani, tanzil.net, CC BY 3.0). Traducciones: Elmalılı Hamdi Yazır (turco), M. M. Pickthall (inglés), Kemenag RI (indonesio).';

  @override
  String shareSources(String translator) {
    return 'Árabe: Tanzil.net · Traducción: $translator';
  }

  @override
  String get translatorYazir => 'Elmalılı Hamdi Yazır';

  @override
  String get translatorPickthall => 'M. M. Pickthall';

  @override
  String get translatorKemenag => 'Kemenag RI';

  @override
  String get settingsTimes => 'Horarios de oración';

  @override
  String get settingsCity => 'Ciudad';

  @override
  String get settingsCityNone => 'Sin elegir';

  @override
  String get settingsMethod => 'Método de cálculo';

  @override
  String get methodHint =>
      'Ángulos de Fajr / Isha. Elige el que sigue tu mezquita o tu comunidad.';

  @override
  String get settingsAsr => 'Asr';

  @override
  String get madhabStandard => 'Estándar (shafií, malikí, hanbalí)';

  @override
  String get madhabHanafi => 'Hanafí (Asr más tarde)';

  @override
  String get settingsHighLatitude => 'Regla de latitudes altas';

  @override
  String get highLatAuto => 'Automática';

  @override
  String get highLatMiddle => 'Mitad de la noche';

  @override
  String get highLatSeventh => 'Un séptimo de la noche';

  @override
  String get highLatAngle => 'Ángulo del crepúsculo';

  @override
  String get settingsAdjustments => 'Ajuste de minutos';

  @override
  String get settingsAdjustmentsNone => 'Ninguno';

  @override
  String get adjustmentsHint =>
      'Mueve un horario hasta 10 minutos, por ejemplo para coincidir con tu mezquita. Los avisos también se ajustan.';

  @override
  String get adjustLess => 'Un minuto antes';

  @override
  String get adjustMore => 'Un minuto después';

  @override
  String get adjustReset => 'Restablecer todo';

  @override
  String get settingsHijri => 'Fecha de la hégira';

  @override
  String get hijriHint =>
      'La fecha sigue el calendario Umm al-Qura. Si en tu país la luna se avista un día antes o después, ajústala aquí.';

  @override
  String get hijriNoAdjustment => 'Umm al-Qura';

  @override
  String hijriDays(String days) {
    return '$days días';
  }

  @override
  String get settingsMeal => 'Idioma de la traducción';

  @override
  String get mealHint =>
      'El árabe siempre se muestra; elige la traducción que va debajo.';

  @override
  String get mealTr => 'Türkçe';

  @override
  String get mealEn => 'English';

  @override
  String get mealId => 'Bahasa Indonesia';

  @override
  String get settingsMore => 'Más';

  @override
  String get settingsNotifications => 'Avisos';

  @override
  String get settingsNotificationsSubtitle =>
      'Horarios, recordatorios, aleya del día, Ramadán';

  @override
  String get sourcesTitle => 'Fuentes y licencias';

  @override
  String get sourcesSubtitle =>
      'Texto del Corán, traducciones, ciudades, cálculo';

  @override
  String get methodDiyanet => 'Diyanet (Turquía)';

  @override
  String get methodMwl => 'Liga Musulmana Mundial';

  @override
  String get methodIsna => 'ISNA (Norteamérica)';

  @override
  String get methodEgypt => 'Autoridad Egipcia de Topografía';

  @override
  String get methodKarachi => 'Karachi (Ciencias Islámicas)';

  @override
  String get methodUmmAlQura => 'Umm al-Qura (La Meca)';

  @override
  String get methodKemenag => 'Kemenag (Indonesia)';

  @override
  String get methodSingapore => 'MUIS / JAKIM (Singapur, Malasia)';

  @override
  String get methodUoif => 'UOIF (Francia, 12°)';

  @override
  String get methodMoonsighting => 'Moonsighting Committee';

  @override
  String get methodDubai => 'Dubái (EAU)';

  @override
  String get methodQatar => 'Catar';

  @override
  String get methodKuwait => 'Kuwait';

  @override
  String get methodGulf => 'Región del Golfo';

  @override
  String get methodJordan => 'Jordania';

  @override
  String get methodMorocco => 'Marruecos';

  @override
  String get methodTunisia => 'Túnez';

  @override
  String get methodAlgeria => 'Argelia';

  @override
  String get methodRussia => 'Rusia (DUM)';

  @override
  String get methodPortugal => 'Portugal (CIL)';

  @override
  String get methodTehran => 'Teherán (Geofísica)';

  @override
  String get notifPrayerTimes => 'Horarios de oración';

  @override
  String get notifBefore => 'Antes';

  @override
  String get notifBeforeNone => 'Sin recordatorio';

  @override
  String minutesBefore(int minutes) {
    return '$minutes min antes';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get notifSound => 'Sonido';

  @override
  String get notifSoundHint => 'A la hora de la oración';

  @override
  String get soundSystem => 'Sonido del teléfono';

  @override
  String get soundChime => 'Campanilla suave';

  @override
  String get soundSilent => 'Silencio';

  @override
  String get notifVerse => 'Aleya diaria';

  @override
  String get notifVerseDaily => 'Aleya del día';

  @override
  String get notifVerseHint => 'Árabe y traducción, toca para leer';

  @override
  String notifVerseSlot(int number) {
    return 'Aleya $number';
  }

  @override
  String get notifVerseExtra => 'Una aleya más';

  @override
  String get notifRamadan => 'Ramadán';

  @override
  String get notifSahur => 'Alarma del suhur';

  @override
  String notifSahurHint(int minutes) {
    return '$minutes minutos antes del imsak';
  }

  @override
  String get notifSahurBefore => 'Con cuánta antelación';

  @override
  String get notifIftar => 'Iftar';

  @override
  String get notifIftarHint => 'Cuando llega la hora de romper el ayuno';

  @override
  String get notifEid => 'Felicitación del Eid';

  @override
  String get notifOffBanner =>
      'Los avisos de esta app están desactivados, así que no llegará nada.';

  @override
  String notifUntil(String date) {
    return 'Avisos programados hasta el $date.';
  }

  @override
  String get notifIosHint =>
      'El iPhone guarda un número limitado por adelantado; abre la app de vez en cuando para que sigan llegando.';

  @override
  String notifPrayerTitle(String prayer, String city, String time) {
    return '$prayer — $city $time';
  }

  @override
  String get notifBodyFajr => 'Es la hora de la oración del alba.';

  @override
  String get notifBodySunrise =>
      'Ha salido el sol; el tiempo del Fajr ha terminado.';

  @override
  String get notifBodyPrayer => 'Es la hora de rezar.';

  @override
  String notifPreAlertTitle(String prayer, int minutes) {
    return '$prayer en $minutes min';
  }

  @override
  String notifPreAlertBody(String city, String time) {
    return '$city · $time';
  }

  @override
  String get notifSahurTitle => 'Hora del suhur';

  @override
  String notifSahurBody(int minutes, String time, String city) {
    return 'Quedan $minutes minutos para empezar el ayuno a las $time ($city).';
  }

  @override
  String notifIftarTitle(String city, String time) {
    return 'Iftar — $city $time';
  }

  @override
  String get notifIftarBody => 'Que Allah acepte tu ayuno.';

  @override
  String notifVerseTitle(String reference) {
    return 'Aleya del día · $reference';
  }

  @override
  String get notifRenewTitle => 'Mantén tus avisos de oración';

  @override
  String notifRenewBody(String until) {
    return 'Están programados hasta el $until. Abre la app para programar los próximos días.';
  }

  @override
  String get channelPrayer => 'Horarios de oración';

  @override
  String get channelPrayerDescription => 'Cuando empieza cada oración';

  @override
  String get channelReminder => 'Recordatorios antes de la oración';

  @override
  String get channelReminderDescription => 'Unos minutos antes de una oración';

  @override
  String get channelRamadan => 'Ramadán';

  @override
  String get channelRamadanDescription => 'Suhur, iftar y Eid';

  @override
  String get channelVerse => 'Aleya diaria';

  @override
  String get channelVerseDescription => 'Una aleya del Corán cada día';

  @override
  String get srcTanzil => 'Texto del Corán — Proyecto Tanzil';

  @override
  String get srcTanzilBody =>
      'Texto coránico Tanzil (uthmani), © 2007–2026 Proyecto Tanzil, CC BY 3.0. Se muestra tal cual, sin cambios.';

  @override
  String get srcMeals => 'Traducciones';

  @override
  String get srcMealsBody =>
      'Turco: Elmalılı Hamdi Yazır (dominio público). Inglés: Mohammed Marmaduke Pickthall, 1930 (dominio público). Indonesio: Kementerian Agama Republik Indonesia. A través de api.alquran.cloud.';

  @override
  String get srcTimes => 'Astronomía de los horarios';

  @override
  String get srcTimesBody =>
      'Adhan (adhan-js de Batoul Apps, MIT; adhan_dart, MIT), comprobado con sus horarios de referencia. El método Diyanet lo calcula la propia app.';

  @override
  String get srcDiyanet => 'Horarios oficiales de la Diyanet';

  @override
  String get srcDiyanetBody =>
      'El método Diyanet se prueba con las tablas oficiales de 2026 de la Presidencia de Asuntos Religiosos de Turquía para 25 ciudades (±1 minuto).';

  @override
  String get srcHijri => 'Calendario de la hégira';

  @override
  String get srcHijriBody =>
      'Calendario Umm al-Qura (paquete hijri, BSD-2). Fechas del Ramadán 1448 según el anuncio de la Diyanet.';

  @override
  String get srcGeonames => 'Ciudades — GeoNames';

  @override
  String get srcGeonamesBody =>
      'Nombres de ciudades, coordenadas y zonas horarias de GeoNames (geonames.org), con licencia CC BY 4.0.';

  @override
  String get srcFont => 'Tipografía árabe — Amiri Quran';

  @override
  String get srcFontBody =>
      '© The Amiri Project Authors, SIL Open Font License 1.1.';

  @override
  String get srcSound => 'Sonido de aviso';

  @override
  String get srcSoundBody =>
      'La campanilla suave se sintetizó para esta app; no es una grabación de terceros.';

  @override
  String get srcAllLicenses => 'Todas las licencias de código abierto';

  @override
  String get locating => 'Buscando tu ubicación…';

  @override
  String get locatingHint => 'Puede tardar unos segundos';

  @override
  String locationFound(String place) {
    return 'Encontrado: $place';
  }

  @override
  String get locationFoundHint => 'Preparando tus horarios…';

  @override
  String get locationDeniedTitle => 'No se permitió la ubicación';

  @override
  String get locationBlockedTitle => 'Ubicación desactivada para esta app';

  @override
  String get locationNotFoundTitle => 'No se encontró tu ubicación';

  @override
  String get pickFromList => 'Elegir de la lista';

  @override
  String get browseTurkeyTitle => 'Turquía por provincia y distrito';

  @override
  String browseTurkeyBody(int count) {
    return '81 provincias · $count distritos';
  }

  @override
  String get provincesTitle => 'Elige una provincia';

  @override
  String get provinceSearchHint => 'Provincia o número de matrícula';

  @override
  String districtCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count distritos',
      one: '1 distrito',
    );
    return '$_temp0';
  }

  @override
  String get districtSearchHint => 'Buscar distrito';

  @override
  String get provinceCentre => 'Capital de la provincia';

  @override
  String get cityCentre => 'Centro de la ciudad';

  @override
  String get nearbyCities => 'En tu región';

  @override
  String noDistrictFound(String query) {
    return 'Nada coincide con \"$query\".';
  }

  @override
  String get qiblaLiveHowTo =>
      'Sostén el teléfono en horizontal y gira despacio hasta que la Kaaba llegue a la marca de arriba. El teléfono vibra suavemente cuando miras hacia la alquibla.';

  @override
  String qiblaTurnRight(int degrees) {
    return 'Gira $degrees° a la derecha';
  }

  @override
  String qiblaTurnLeft(int degrees) {
    return 'Gira $degrees° a la izquierda';
  }

  @override
  String get qiblaAligned => 'Estás mirando hacia la alquibla';

  @override
  String get qiblaWaiting => 'Iniciando la brújula…';

  @override
  String qiblaAngle(int degrees, String direction) {
    return 'Alquibla a $degrees° ($direction)';
  }

  @override
  String get qiblaCalibrate =>
      'Calibra la brújula: mueve el teléfono dibujando un 8 varias veces.';

  @override
  String get qiblaDisturbed =>
      'Puede haber metal o un imán cerca (funda, mesa o coche). Aléjate un poco.';

  @override
  String get qiblaHoldFlat => 'Sostén el teléfono en horizontal.';

  @override
  String qiblaDeclination(String degrees) {
    return 'Se tiene en cuenta la declinación magnética de aquí ($degrees°).';
  }

  @override
  String get holyThreeMonths => 'Inicio de los tres meses sagrados';

  @override
  String get holyRegaip => 'Noche de Ragaib';

  @override
  String get holyMirac => 'Noche del Miraj';

  @override
  String get holyBerat => 'Noche de Bara\'a';

  @override
  String get holyRamadanStart => 'Primer día de Ramadán';

  @override
  String get holyQadr => 'Noche del Destino';

  @override
  String get holyEidFitr => 'Eid al-Fitr';

  @override
  String get holyEidAdha => 'Eid al-Adha';

  @override
  String holyHijriNewYear(int year) {
    return 'Año Nuevo islámico $year';
  }

  @override
  String get holyAshura => 'Día de Ashura';

  @override
  String get holyMawlid => 'Noche del Mawlid';

  @override
  String holyTonightTitle(String name) {
    return 'Esta noche: $name';
  }

  @override
  String holyTomorrowTitle(String name) {
    return 'Mañana: $name';
  }

  @override
  String get holyNightBody =>
      'Que sea una noche bendita y que tus súplicas sean aceptadas.';

  @override
  String get holyQadrBody =>
      'Mejor que mil meses. Que tus súplicas sean aceptadas.';

  @override
  String get holyEidBody => '¡Eid Mubarak por adelantado!';

  @override
  String get holyRamadanBody =>
      'El primer suhur es esta noche. ¡Ramadán Mubarak!';

  @override
  String get holyThreeMonthsBody =>
      'Rajab, Shaabán y Ramadán: que sean meses benditos.';

  @override
  String get holyDayBody => 'Que te traiga el bien.';

  @override
  String get fridayTitle => 'Yumu\'a Mubarak';

  @override
  String fridayBody(String time, String city) {
    return 'El Dhuhr es a las $time ($city): buen momento para prepararse para la oración del viernes.';
  }

  @override
  String get channelHolyDays => 'Días sagrados y viernes';

  @override
  String get channelHolyDaysDescription =>
      'Noches sagradas, Eids y el recordatorio del viernes';

  @override
  String get holyDaysTitle => 'Días sagrados';

  @override
  String get holyDaysSubtitle => 'Noches sagradas, Eids, Año Nuevo islámico';

  @override
  String holyIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'En $days días',
      one: 'Mañana',
      zero: 'Hoy',
    );
    return '$_temp0';
  }

  @override
  String get holyTonight => 'Esta noche';

  @override
  String holyNightOf(String date) {
    return '$date, por la noche';
  }

  @override
  String get holyDaysSource =>
      'Fechas según el calendario religioso de la Presidencia de Asuntos Religiosos de Turquía (Diyanet). Los anuncios locales pueden variar un día.';

  @override
  String get holyDaysEmpty =>
      'Eso es todo en el calendario actual. Una actualización traerá el próximo año.';

  @override
  String get holyDaysNotify => 'Recordarme las noches sagradas y los Eids';

  @override
  String get holyDaysNotifyHint =>
      'Antes del Maghrib en una noche sagrada; la víspera de un Eid o día sagrado';

  @override
  String get fridayNotify => 'Recordatorio del viernes';

  @override
  String fridayNotifyHint(int minutes) {
    return 'Los viernes, $minutes minutos antes del Dhuhr';
  }

  @override
  String get holyDaysAll => 'Todos los días sagrados';
}
