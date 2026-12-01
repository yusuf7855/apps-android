// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Tasbih';

  @override
  String get navCounter => 'Tasbih';

  @override
  String get navDhikr => 'Dhikr';

  @override
  String get navStats => 'Estadísticas';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get today => 'Hoy';

  @override
  String get yesterday => 'Ayer';

  @override
  String todayOfGoal(String count, String goal) {
    return '$count / $goal';
  }

  @override
  String streakChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días seguidos',
      one: '1 día seguido',
    );
    return '$_temp0';
  }

  @override
  String ramadanDay(int day) {
    return 'Ramadán · día $day';
  }

  @override
  String get changeDhikr => 'Cambiar de dhikr';

  @override
  String get chooseDhikr => 'Elige un dhikr';

  @override
  String get tapHint => 'Toca en cualquier parte aquí para contar';

  @override
  String get tapAreaLabel => 'Contar';

  @override
  String roundLabel(int round) {
    return 'Vuelta $round';
  }

  @override
  String get targetReached => 'Meta alcanzada · Que Allah lo acepte';

  @override
  String get undoTooltip => 'Deshacer la última cuenta';

  @override
  String get reset => 'Reiniciar';

  @override
  String resetTitle(String name) {
    return '¿Poner $name a cero?';
  }

  @override
  String get resetBody => 'Lo que contaste hoy se queda en tus estadísticas.';

  @override
  String targetChip(String target) {
    return 'Meta $target';
  }

  @override
  String get targetTitle => 'Meta';

  @override
  String get targetBody =>
      'Al llegar a la meta se completa una vuelta, y la cuenta sigue en la siguiente.';

  @override
  String get endless => 'Sin meta';

  @override
  String get endlessBody => 'Cuenta sin parar, en vueltas de 33.';

  @override
  String get customTarget => 'Otra';

  @override
  String get customTargetHint => 'De 1 a 9999';

  @override
  String get numberTooLow => 'Debe ser al menos 1';

  @override
  String numberTooHigh(String max) {
    return 'Como máximo $max';
  }

  @override
  String get guidedShort => 'Tras la oración';

  @override
  String get guidedTitle => 'Tasbihat tras la oración';

  @override
  String get guidedSubtitle =>
      'Subhanallah, Alhamdulillah y Allahu Akbar, 33 veces cada uno, y después las palabras finales';

  @override
  String guidedStep(int step, int steps) {
    return '$step de $steps';
  }

  @override
  String get guidedClosing => 'Para completar las cien';

  @override
  String get guidedAccept => 'Que Allah lo acepte';

  @override
  String get guidedAgain => 'Empezar de nuevo';

  @override
  String get dhikrTitle => 'Dhikr';

  @override
  String get presetsSection => 'Dhikr';

  @override
  String get customSection => 'Los tuyos';

  @override
  String get counting => 'Contando';

  @override
  String countToday(String count) {
    return '$count hoy';
  }

  @override
  String get ramadanTitle => 'Dhikr de Ramadán';

  @override
  String get ramadanBody =>
      'Una súplica para las noches de Ramadán, sobre todo la Noche del Decreto (Laylat al-Qadr).';

  @override
  String get countThis => 'Contarlo';

  @override
  String get addCustom => 'Añade tu propio dhikr';

  @override
  String customFreeLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Te quedan $count dhikr propios gratis',
      one: 'Te queda 1 dhikr propio gratis',
      zero: 'Ya no te quedan dhikr propios gratis',
    );
    return '$_temp0';
  }

  @override
  String get customEmptyBody =>
      'Añade un dhikr propio: un nombre, su texto en árabe si quieres y una meta.';

  @override
  String get newDhikr => 'Nuevo dhikr';

  @override
  String get editDhikr => 'Editar dhikr';

  @override
  String get dhikrName => 'Nombre';

  @override
  String get dhikrNameHint => 'p. ej., Ya Latif';

  @override
  String get dhikrArabic => 'Árabe (opcional)';

  @override
  String get dhikrArabicHint => 'Texto en árabe';

  @override
  String get deleteDhikr => 'Eliminar dhikr';

  @override
  String deleteDhikrTitle(String name) {
    return '¿Eliminar «$name»?';
  }

  @override
  String get deleteDhikrBody => 'Lo que contaste se queda en tus estadísticas.';

  @override
  String dhikrAdded(String name) {
    return '$name añadido';
  }

  @override
  String get dhikrDeleted => 'Dhikr eliminado';

  @override
  String get undo => 'Deshacer';

  @override
  String get statsTitle => 'Estadísticas';

  @override
  String goalLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Te faltan $count para tu meta diaria',
      one: 'Te falta 1 para tu meta diaria',
    );
    return '$_temp0';
  }

  @override
  String get goalReached => 'Meta diaria alcanzada';

  @override
  String get goalReachedToast => 'Meta diaria alcanzada · Que Allah lo acepte';

  @override
  String get streakTile => 'Días seguidos';

  @override
  String get bestStreakTile => 'Mejor racha';

  @override
  String get lifetimeTile => 'En total';

  @override
  String get rangeTotal => 'Total';

  @override
  String get dailyAverage => 'Media diaria';

  @override
  String get activeDays => 'Días con dhikr';

  @override
  String get bestDay => 'Mejor día';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get rangeWeek => '7 días';

  @override
  String get rangeMonth => '30 días';

  @override
  String get chartLegend => 'Línea discontinua: tu meta diaria';

  @override
  String get byDhikr => 'Por dhikr';

  @override
  String get otherDhikr => 'Dhikr eliminado';

  @override
  String get history => 'Historial';

  @override
  String get historyLockedTitle => 'Todo tu historial está en Premium';

  @override
  String historyLockedBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'La versión gratuita muestra los últimos $days días.',
      one: 'La versión gratuita muestra solo hoy.',
    );
    return '$_temp0';
  }

  @override
  String get rangeLockedBody =>
      'Las estadísticas de 30 días vienen con Premium.';

  @override
  String get emptyStatsTitle => 'Aún no has contado nada';

  @override
  String get emptyStatsBody =>
      'Tus días, tu racha y tus totales aparecerán aquí en cuanto empieces a contar.';

  @override
  String get themesTitle => 'Temas del tasbih';

  @override
  String get themesBody => 'El modo claro y el oscuro siguen a tu teléfono.';

  @override
  String get themesPremiumNote => 'Los temas de cuentas vienen con Premium.';

  @override
  String get themeInUse => 'En uso';

  @override
  String get paletteClassic => 'Oro rosa';

  @override
  String get paletteOlive => 'Madera de olivo';

  @override
  String get paletteNight => 'Noche';

  @override
  String get paletteRose => 'Rosa';

  @override
  String get paletteEmerald => 'Esmeralda';

  @override
  String get tesbihSection => 'Tasbih';

  @override
  String get dailyGoal => 'Meta diaria';

  @override
  String get dailyGoalSub => 'El anillo del contador se va llenando hacia ella';

  @override
  String get goalBody => 'Cada cuenta suma, sea cual sea el dhikr.';

  @override
  String get themeSetting => 'Tema del tasbih';

  @override
  String get clickSound => 'Sonido de clic';

  @override
  String get clickSoundSub => 'Un clic suave con cada cuenta';

  @override
  String get reminder => 'Recordatorio diario';

  @override
  String reminderSub(String time) {
    return 'Todos los días a las $time';
  }

  @override
  String get reminderTime => 'Hora del recordatorio';

  @override
  String get reminderBlocked =>
      'Las notificaciones de esta app están bloqueadas';

  @override
  String get reminderNeedsPermission =>
      'El recordatorio necesita notificaciones. Permítelas cuando tu teléfono pregunte.';

  @override
  String get notificationsOffTitle => 'Las notificaciones están desactivadas';

  @override
  String notificationsOffAndroid(String app) {
    return 'Tu teléfono ya no volverá a preguntar. Para recibir el recordatorio, permite las notificaciones en Ajustes › Aplicaciones › $app › Notificaciones.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Tu teléfono ya no volverá a preguntar. Para recibir el recordatorio, permite las notificaciones en Ajustes › $app › Notificaciones.';
  }

  @override
  String get reminderTitle => 'Tasbih';

  @override
  String get reminderBody => 'Tu dhikr de hoy te está esperando';

  @override
  String get onboarding1Title => 'Cuenta tu dhikr con calma';

  @override
  String get onboarding1Body =>
      'Toca en cualquier parte de la mitad inferior: una vibración suave con cada cuenta y una más firme al final de cada vuelta.';

  @override
  String get onboarding2Title => 'Tasbihat tras la oración';

  @override
  String get onboarding2Body =>
      '33 Subhanallah, 33 Alhamdulillah, 33 Allahu Akbar: avanza solo.';

  @override
  String get onboarding3Title => 'Un poco cada día';

  @override
  String get onboarding3Body =>
      'Una meta diaria, tu racha y, si quieres, un recordatorio amable.';

  @override
  String get paywallF1 =>
      'Temas de cuentas: madera de olivo, noche, rosa, esmeralda';

  @override
  String get paywallF2 => 'Dhikr propios ilimitados';

  @override
  String get paywallF3 => 'Todo tu historial y estadísticas de 30 días';

  @override
  String get paywallF4 => 'Sin anuncios';

  @override
  String get dhikrSubhanallah => 'Subhanallah';

  @override
  String get dhikrSubhanallahMeaning => 'Gloria a Allah';

  @override
  String get dhikrAlhamdulillah => 'Alhamdulillah';

  @override
  String get dhikrAlhamdulillahMeaning => 'Alabado sea Allah';

  @override
  String get dhikrAllahuakbar => 'Allahu Akbar';

  @override
  String get dhikrAllahuakbarMeaning => 'Allah es el más grande';

  @override
  String get dhikrTahlil => 'La ilaha illallah';

  @override
  String get dhikrTahlilMeaning => 'No hay más dios que Allah';

  @override
  String get dhikrIstighfar => 'Astaghfirullah';

  @override
  String get dhikrIstighfarMeaning => 'Pido perdón a Allah';

  @override
  String get dhikrSalawat => 'Allahumma salli ala sayyidina Muhammad';

  @override
  String get dhikrSalawatMeaning =>
      'Oh Allah, bendice a nuestro señor Muhammad';

  @override
  String get dhikrHawqala => 'La hawla wa la quwwata illa billah';

  @override
  String get dhikrHawqalaMeaning => 'No hay poder ni fuerza sino en Allah';

  @override
  String get dhikrBihamdihi => 'Subhanallahi wa bihamdihi';

  @override
  String get dhikrBihamdihiMeaning => 'Gloria a Allah, y alabado sea';

  @override
  String get dhikrAzim => 'Subhanallahil Azim';

  @override
  String get dhikrAzimMeaning => 'Gloria a Allah, el Inmenso';

  @override
  String get dhikrHasbunallah => 'Hasbunallahu wa ni\'mal wakil';

  @override
  String get dhikrHasbunallahMeaning =>
      'Allah nos basta, y Él es el mejor protector';

  @override
  String get dhikrRahman => 'Ya Rahman, ya Rahim';

  @override
  String get dhikrRahmanMeaning => 'Oh Compasivo, oh Misericordioso';

  @override
  String get dhikrAfw => 'Allahumma innaka afuwwun tuhibbul afwa fa\'fu anni';

  @override
  String get dhikrAfwMeaning =>
      'Oh Allah, Tú eres Perdonador y amas el perdón, perdóname';

  @override
  String get closingTehlil =>
      'La ilaha illallahu wahdahu la sharika lah, lahul mulku wa lahul hamdu wa huwa ala kulli shay\'in qadir';

  @override
  String get closingTehlilMeaning =>
      'No hay más dios que Allah, Único, sin asociados. Suyo es el reino y Suya es la alabanza, y Él tiene poder sobre todas las cosas.';
}
