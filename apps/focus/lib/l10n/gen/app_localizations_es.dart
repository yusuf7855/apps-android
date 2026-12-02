// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Tempo';

  @override
  String get navTimer => 'Enfoque';

  @override
  String get navHistory => 'Historial';

  @override
  String get navStats => 'Datos';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get phaseFocus => 'Enfoque';

  @override
  String get phaseShortBreak => 'Pausa corta';

  @override
  String get phaseLongBreak => 'Pausa larga';

  @override
  String get titleReady => '¿Empezamos?';

  @override
  String get titleFocusing => 'A tope de concentración';

  @override
  String get titleOnBreak => 'Hora del descanso';

  @override
  String get titleBreakNext => 'Toca descansar';

  @override
  String get titlePaused => 'En pausa';

  @override
  String get startFocus => 'Empezar a enfocarme';

  @override
  String get startBreak => 'Empezar la pausa';

  @override
  String get pause => 'Pausar';

  @override
  String get resume => 'Seguir';

  @override
  String get skip => 'Saltar';

  @override
  String get stop => 'Terminar';

  @override
  String get skipBreak => 'Saltar la pausa';

  @override
  String get pausedLabel => 'En pausa';

  @override
  String endsAt(String time) {
    return 'Termina a las $time';
  }

  @override
  String sessionOfSet(int number, int total) {
    return 'Sesión $number de $total';
  }

  @override
  String setProgress(int done, int total) {
    return '$done de $total hechas';
  }

  @override
  String get setDone => 'Ronda completa 🎉';

  @override
  String get shortBreakHint => 'Levántate, estírate, mira por la ventana.';

  @override
  String get longBreakHint =>
      'Ronda completa. Descansa de verdad, te lo has ganado.';

  @override
  String get stopTitle => '¿Terminar esta sesión?';

  @override
  String get skipTitle => '¿Pasar a la pausa?';

  @override
  String endEarlyBody(String time) {
    return 'Tus $time de enfoque se guardarán como sesión interrumpida.';
  }

  @override
  String get endEarlyNothingBody =>
      'Aún no llevas un minuto, así que no se guardará nada.';

  @override
  String savedPartial(String time) {
    return 'Guardados $time de enfoque';
  }

  @override
  String get focusDoneToast => 'Sesión hecha ✓ Hora de una pausa.';

  @override
  String focusDoneBreakToast(int minutes) {
    return 'Sesión hecha ✓ Tu pausa de $minutes minutos ha empezado.';
  }

  @override
  String get breakOverToast => 'Se acabó la pausa. ¿Vamos con la siguiente?';

  @override
  String get backToFocusToast => 'De vuelta al enfoque 💪';

  @override
  String get goalReachedToast => '¡Meta diaria cumplida! 🎉';

  @override
  String get awayTitle => 'Mientras no estabas';

  @override
  String awayFocusDone(String time, String length) {
    return 'Sesión terminada a las $time ($length)';
  }

  @override
  String awayBreakDone(String phase, String time) {
    return '$phase terminada a las $time';
  }

  @override
  String get today => 'Hoy';

  @override
  String get yesterday => 'Ayer';

  @override
  String goalProgress(int done, int goal) {
    String _temp0 = intl.Intl.pluralLogic(
      goal,
      locale: localeName,
      other: '$done de $goal sesiones',
      one: '$done de 1 sesión',
    );
    return '$_temp0';
  }

  @override
  String toGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Te faltan $count para tu meta',
      one: 'Te falta 1 para tu meta',
    );
    return '$_temp0';
  }

  @override
  String get goalReachedLine => 'Meta diaria cumplida 🎉';

  @override
  String get focused => 'de enfoque';

  @override
  String focusedTime(String time) {
    return '$time de enfoque';
  }

  @override
  String get streakTooltip => 'Días seguidos cumpliendo la meta';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String sessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sesiones',
      one: '1 sesión',
      zero: 'Sin sesiones',
    );
    return '$_temp0';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String hoursShort(int hours) {
    return '$hours h';
  }

  @override
  String durationHm(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get whatAreYouWorkingOn => '¿En qué estás trabajando?';

  @override
  String get noLabel => 'Sin etiqueta';

  @override
  String get addLabel => 'Añadir etiqueta';

  @override
  String get labelWork => 'Trabajo';

  @override
  String get labelStudy => 'Estudio';

  @override
  String get labelReading => 'Lectura';

  @override
  String get labelWriting => 'Escritura';

  @override
  String get labelCode => 'Código';

  @override
  String get labelCreative => 'Creatividad';

  @override
  String get newLabel => 'Nueva';

  @override
  String get newLabelTitle => 'Nueva etiqueta';

  @override
  String get labelNameHint => 'p. ej. Tesis, Inglés, Guitarra';

  @override
  String get createLabel => 'Crear etiqueta';

  @override
  String labelCreated(String name) {
    return 'Etiqueta «$name» añadida';
  }

  @override
  String get manageLabels => 'Etiquetas';

  @override
  String labelsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Incluidas + $count tuyas',
      one: 'Incluidas + 1 tuya',
      zero: 'Etiquetas incluidas, añade las tuyas',
    );
    return '$_temp0';
  }

  @override
  String get yourLabels => 'Tus etiquetas';

  @override
  String get builtInLabels => 'Incluidas';

  @override
  String get noCustomLabels => 'Aún no has añadido ninguna.';

  @override
  String freeLabelsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count etiquetas propias más gratis',
      one: '1 etiqueta propia más gratis',
      zero: 'No te quedan etiquetas propias gratis. Ilimitadas con Premium.',
    );
    return '$_temp0';
  }

  @override
  String deleteLabelTitle(String name) {
    return '¿Eliminar «$name»?';
  }

  @override
  String get deleteLabelBody =>
      'Sus sesiones conservan el tiempo y aparecen sin etiqueta.';

  @override
  String get labelDeleted => 'Etiqueta eliminada';

  @override
  String get undo => 'Deshacer';

  @override
  String get historyTitle => 'Historial';

  @override
  String get addSession => 'Añadir sesión';

  @override
  String get emptyHistoryTitle => 'Aún no hay sesiones';

  @override
  String get emptyHistoryBody =>
      'Aquí aparecen las sesiones de enfoque terminadas. ¿Te concentraste lejos del móvil? Añádela a mano.';

  @override
  String get partial => 'Interrumpida';

  @override
  String get manualTag => 'Añadida';

  @override
  String get editSessionTitle => 'Editar sesión';

  @override
  String get newSessionTitle => 'Añadir sesión';

  @override
  String get newSessionHint =>
      '¿Te concentraste lejos del móvil? Regístralo aquí.';

  @override
  String get startedAt => 'Empezó a las';

  @override
  String get lengthLabel => 'Duración';

  @override
  String get less => 'Menos';

  @override
  String get more => 'Más';

  @override
  String get previousDay => 'Día anterior';

  @override
  String get nextDay => 'Día siguiente';

  @override
  String get sessionUpdated => 'Sesión actualizada';

  @override
  String get sessionAdded => 'Sesión añadida';

  @override
  String get sessionDeleted => 'Sesión eliminada';

  @override
  String get deleteSession => 'Eliminar sesión';

  @override
  String get deleteSessionTitle => '¿Eliminar esta sesión?';

  @override
  String get deleteSessionBody =>
      'Su tiempo de enfoque se quitará de tus estadísticas.';

  @override
  String get errorFuture => 'Eso está en el futuro.';

  @override
  String errorTooShort(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Una sesión dura al menos $minutes minutos.',
      one: 'Una sesión dura al menos 1 minuto.',
    );
    return '$_temp0';
  }

  @override
  String errorTooLong(int hours) {
    return 'Una sesión dura como mucho $hours horas.';
  }

  @override
  String get errorOverlap => 'Se solapa con otra sesión.';

  @override
  String get statsTitle => 'Estadísticas';

  @override
  String get rangeWeek => '7 días';

  @override
  String get rangeMonth => '30 días';

  @override
  String get rangeQuarter => '90 días';

  @override
  String get statToday => 'Enfoque hoy';

  @override
  String get statTodaySessions => 'Sesiones hoy';

  @override
  String get statStreak => 'Racha de metas';

  @override
  String get statGoalDays => 'Días con meta';

  @override
  String get statTotal => 'Enfoque total';

  @override
  String get statAverage => 'Media diaria';

  @override
  String get chartSessions => 'Sesiones por día';

  @override
  String chartLegend(int goal) {
    return 'Línea discontinua: tu meta de $goal al día';
  }

  @override
  String chartLegendWeekly(int goal) {
    return 'Medias semanales · línea discontinua: tu meta de $goal al día';
  }

  @override
  String get byLabelTitle => 'Enfoque por etiqueta';

  @override
  String get byLabelEmpty => 'Aún no hay enfoque en este periodo.';

  @override
  String get bestHoursTitle => 'Tus mejores horas';

  @override
  String bestHoursLine(String from, String to) {
    return 'Te concentras más entre las $from y las $to.';
  }

  @override
  String get bestHoursEmpty =>
      'Termina algunas sesiones para ver tus mejores horas.';

  @override
  String get bestHoursLockedTitle => 'Descubre tus mejores horas';

  @override
  String get bestHoursLockedBody =>
      'Mira en qué momento del día te concentras más, en los últimos 90 días.';

  @override
  String get unlock => 'Desbloquear';

  @override
  String get emptyStatsTitle => 'Aún no hay estadísticas';

  @override
  String get emptyStatsBody =>
      'Termina tu primera sesión de enfoque para ver tu semana.';

  @override
  String get timerSection => 'Temporizador';

  @override
  String get durations => 'Duración de sesiones';

  @override
  String get durationsSub => 'Enfoque · pausa corta · pausa larga (min)';

  @override
  String longBreakNote(int count) {
    return 'Cada $count sesiones de enfoque llega una pausa larga.';
  }

  @override
  String get resetDurations => 'Volver a 25 / 5 / 15';

  @override
  String get dailyGoal => 'Meta diaria';

  @override
  String get dailyGoalSub => 'Sesiones de enfoque al día';

  @override
  String get goalHint =>
      'Cuatro sesiones son una buena mañana de trabajo profundo.';

  @override
  String goalAbout(String time) {
    return 'Unos $time de enfoque';
  }

  @override
  String get autoStartBreaks => 'Empezar pausas solas';

  @override
  String get autoStartBreaksSub =>
      'La pausa empieza en cuanto termina una sesión.';

  @override
  String get autoStartFocus => 'Empezar el enfoque solo';

  @override
  String get autoStartFocusSub =>
      'La siguiente sesión empieza al acabar la pausa, con la app abierta.';

  @override
  String get alerts => 'Avisos de sesión';

  @override
  String get alertsSub =>
      'Una notificación al terminar una sesión o pausa, incluso con la app cerrada.';

  @override
  String get alertsBlocked =>
      'Las notificaciones de esta app están desactivadas';

  @override
  String get alertsNeedPermission =>
      'Los avisos de sesión necesitan notificaciones. Permítelas cuando tu teléfono pregunte.';

  @override
  String get notificationsOffTitle => 'Las notificaciones están desactivadas';

  @override
  String notificationsOffAndroid(String app) {
    return 'Tu teléfono ya no volverá a preguntar. Para recibir los avisos de sesión, permite las notificaciones en Ajustes › Aplicaciones › $app › Notificaciones.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Tu teléfono ya no volverá a preguntar. Para recibir los avisos de sesión, permite las notificaciones en Ajustes › $app › Notificaciones.';
  }

  @override
  String get silentSessionHint =>
      'Notificaciones desactivadas: no habrá aviso cuando acabe el tiempo.';

  @override
  String get allowNotifications => 'Permitir';

  @override
  String get alertFocusDoneTitle => 'Sesión de enfoque hecha ✓';

  @override
  String get alertGoalTitle => '¡Meta diaria cumplida! 🎉';

  @override
  String alertProgress(int done, int goal) {
    return '$done de $goal hoy.';
  }

  @override
  String alertSessionsToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sesiones hoy.',
      one: '1 sesión hoy.',
    );
    return '$_temp0';
  }

  @override
  String alertBreakStarted(int minutes) {
    return 'Tu pausa de $minutes minutos ha empezado.';
  }

  @override
  String alertBreakNext(int minutes) {
    return 'Hora de una pausa de $minutes minutos.';
  }

  @override
  String alertLongBreakStarted(int minutes) {
    return 'Ronda completa: disfruta $minutes minutos de pausa.';
  }

  @override
  String alertLongBreakNext(int minutes) {
    return 'Ronda completa: hora de $minutes minutos de pausa.';
  }

  @override
  String get alertBreakDoneTitle => 'Se acabó la pausa';

  @override
  String get alertBreakDoneBody => '¿Vamos con la siguiente sesión de enfoque?';

  @override
  String get onboarding1Title => 'Concéntrate en tramos cortos';

  @override
  String get onboarding1Body =>
      '25 minutos de enfoque y luego una pausa corta. Sencillo, y funciona.';

  @override
  String get onboarding2Title => 'Mira a dónde va tu tiempo';

  @override
  String get onboarding2Body =>
      'Etiqueta tus sesiones, ponte una meta diaria y mantén tu racha.';

  @override
  String get onboarding3Title => 'Te avisamos a tiempo';

  @override
  String get onboarding3Body =>
      'Un aviso suave al terminar una sesión o una pausa, incluso con la app cerrada.';

  @override
  String get paywallF1 => 'Tus propias duraciones de enfoque y pausa';

  @override
  String get paywallF2 => 'Etiquetas propias ilimitadas';

  @override
  String get paywallF3 => 'Estadísticas de 30 y 90 días + tus mejores horas';

  @override
  String get paywallF4 => 'Sin anuncios';
}
