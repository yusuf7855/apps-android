// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Drift';

  @override
  String get navTonight => 'Esta noche';

  @override
  String get navHistory => 'Historial';

  @override
  String get navInsights => 'Análisis';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get greetingMorning => 'Buenos días';

  @override
  String get greetingAfternoon => 'Buenas tardes';

  @override
  String get greetingEvening => 'Buenas noches';

  @override
  String get greetingNight => 'Hola, ave nocturna';

  @override
  String get titleAsleep => 'Que descanses';

  @override
  String hoursShort(int hours) {
    return '$hours h';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String durationHm(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String hoursValue(String value) {
    return '$value h';
  }

  @override
  String nights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noches',
      one: '1 noche',
    );
    return '$_temp0';
  }

  @override
  String get qualityTerrible => 'Fatal';

  @override
  String get qualityPoor => 'Mal';

  @override
  String get qualityOkay => 'Regular';

  @override
  String get qualityGood => 'Bien';

  @override
  String get qualityGreat => 'Genial';

  @override
  String get tagCaffeine => 'Cafeína tarde';

  @override
  String get tagScreen => 'Pantalla en la cama';

  @override
  String get tagExercise => 'Ejercicio';

  @override
  String get tagAlcohol => 'Alcohol';

  @override
  String get tagStress => 'Estrés';

  @override
  String get tagNap => 'Siesta';

  @override
  String get tagNoise => 'Ruido';

  @override
  String get targetBedtime => 'Hora de acostarse';

  @override
  String get targetWake => 'Hora de levantarse';

  @override
  String bedtimeIn(String duration) {
    return 'A dormir en $duration';
  }

  @override
  String get bedtimeNow => 'Hora de dormir 🌙';

  @override
  String get pastBedtime => 'Ya pasó tu hora de dormir. Toca relajarse 🌙';

  @override
  String get goingToBed => 'Me voy a dormir';

  @override
  String get logPastNight => 'Registrar una noche pasada';

  @override
  String get sleepWellToast =>
      'Que descanses 🌙 Por la mañana toca “Me desperté”.';

  @override
  String asleepSince(String time) {
    return 'Durmiendo desde las $time';
  }

  @override
  String percentOfGoal(String percent) {
    return '$percent de tu objetivo';
  }

  @override
  String get wentToBed => 'Te acostaste';

  @override
  String get goalWakeUp => 'Objetivo a las';

  @override
  String get wokeUp => 'Me desperté';

  @override
  String get tooShortTitle => 'Qué rápido';

  @override
  String tooShortBody(int minutes) {
    return 'Hace menos de $minutes minutos que te acostaste. ¿Descartar esta noche?';
  }

  @override
  String get forgotWakeTitle => '¿Cuándo te despertaste?';

  @override
  String get goodMorning => '¡Buenos días! Dormiste';

  @override
  String get goalReached => 'Objetivo cumplido';

  @override
  String underGoal(String duration) {
    return '$duration por debajo de tu objetivo';
  }

  @override
  String get howDidYouSleep => '¿Cómo dormiste?';

  @override
  String get tagsQuestion => '¿Algo que pudo influir?';

  @override
  String get tagsTitle => 'Etiquetas';

  @override
  String get noteHint => 'Añade una nota…';

  @override
  String get notePrivate =>
      'Privado: tu diario de sueño se queda en este dispositivo';

  @override
  String get done => 'Listo';

  @override
  String goalStreakToast(int nights) {
    return '¡$nights noches seguidas cumpliendo tu objetivo! 🎉';
  }

  @override
  String get lastNight => 'Anoche';

  @override
  String get thisWeek => 'Esta semana';

  @override
  String goalLine(String duration) {
    return 'Tu objetivo: $duration por noche';
  }

  @override
  String get logLastNight => 'Registrar anoche';

  @override
  String get logLastNightBody =>
      '¿Se te olvidó tocar? Añádela en unos segundos.';

  @override
  String get streakTooltip => 'Noches registradas seguidas';

  @override
  String get newNightTitle => 'Registrar una noche';

  @override
  String get editNightTitle => 'Editar noche';

  @override
  String get editBedtimeTitle => '¿Cuándo te acostaste?';

  @override
  String get wokeUpOn => 'Te despertaste el';

  @override
  String get previousDay => 'Día anterior';

  @override
  String get nextDay => 'Día siguiente';

  @override
  String get bedtime => 'Cama';

  @override
  String get wakeUp => 'Arriba';

  @override
  String asleepFor(String duration) {
    return 'Dormido $duration';
  }

  @override
  String get errorFuture => 'Las noches no pueden estar en el futuro.';

  @override
  String errorTooShort(int minutes) {
    return 'Una noche necesita al menos $minutes minutos.';
  }

  @override
  String errorTooLong(int hours) {
    return 'Son más de $hours horas. Revisa las horas.';
  }

  @override
  String get errorOverlap => 'Se solapa con otra noche.';

  @override
  String get deleteNight => 'Eliminar noche';

  @override
  String get discardChangesTitle => '¿Descartar los cambios?';

  @override
  String get discardBody => 'Lo que escribiste no se guardará.';

  @override
  String get discard => 'Descartar';

  @override
  String get keepEditing => 'Seguir editando';

  @override
  String get discardNewNightTitle => '¿Descartar esta noche?';

  @override
  String get deleteNightTitle => '¿Eliminar esta noche?';

  @override
  String get deleteNightBody =>
      'Se borrarán sus horas, valoración, etiquetas y nota.';

  @override
  String get discardNight => 'Descartar noche';

  @override
  String get nightSaved => 'Noche guardada';

  @override
  String get nightUpdated => 'Noche actualizada';

  @override
  String get nightDeleted => 'Noche eliminada';

  @override
  String get nightDiscarded => 'Noche descartada';

  @override
  String get undo => 'Deshacer';

  @override
  String get historyTitle => 'Historial';

  @override
  String get logNight => 'Registrar una noche';

  @override
  String get nightsTitle => 'Noches';

  @override
  String weekSummary(String average, int met, int days) {
    return 'Media $average · objetivo en $met de $days';
  }

  @override
  String get emptyHistoryTitle => 'Aún no hay noches';

  @override
  String get emptyHistoryBody =>
      'Toca “Me voy a dormir” esta noche o registra una noche pasada.';

  @override
  String get insightsTitle => 'Análisis';

  @override
  String get rangeWeek => '7 días';

  @override
  String get rangeMonth => '30 días';

  @override
  String get rangeQuarter => '90 días';

  @override
  String get statAverage => 'Sueño medio';

  @override
  String get statQuality => 'Calidad media';

  @override
  String get statConsistency => 'Regularidad al acostarte';

  @override
  String get statDebt => 'Deuda de sueño';

  @override
  String get statStreak => 'Registradas seguidas';

  @override
  String get statGoalMet => 'Noches con objetivo';

  @override
  String plusMinusMinutes(int minutes) {
    return '± $minutes min';
  }

  @override
  String get durationTitle => 'Sueño por noche';

  @override
  String get windowTitle => 'Acostarse y levantarse';

  @override
  String usuallyBedWake(String bedtime, String wake) {
    return 'Normalmente $bedtime → $wake';
  }

  @override
  String get affectsTitle => 'Qué afecta a tu sueño';

  @override
  String affectsSubtitle(int days) {
    return 'Tus noches con y sin cada etiqueta (últimos $days días)';
  }

  @override
  String get affectsEmpty =>
      'Añade etiquetas a algunas noches más para ver patrones aquí.';

  @override
  String get affectsWorse => 'Peores noches con';

  @override
  String get affectsBetter => 'Mejores noches con';

  @override
  String get affectsLockedTitle => 'Descubre qué afecta a tu sueño';

  @override
  String get affectsLockedBody =>
      'Averigua qué hábitos acompañan a tus mejores y peores noches.';

  @override
  String qualityWithWithout(String withValue, String withoutValue) {
    return 'Calidad $withValue con · $withoutValue sin';
  }

  @override
  String durationWithWithout(String withValue, String withoutValue) {
    return '$withValue con · $withoutValue sin';
  }

  @override
  String get unlock => 'Desbloquear';

  @override
  String get emptyInsightsTitle => 'Aún no hay noches';

  @override
  String get emptyInsightsBody =>
      'Registra algunas noches y aquí aparecerán tus patrones.';

  @override
  String get disclaimer =>
      'Drift es un diario de sueño, no un dispositivo médico. No diagnostica ni trata nada. Si tu sueño te preocupa, consulta a un médico.';

  @override
  String get sleepSection => 'Sueño';

  @override
  String get sleepGoal => 'Objetivo de sueño';

  @override
  String get sleepGoalSub => 'Cuánto te gustaría dormir cada noche';

  @override
  String get goalHint =>
      'La mayoría de los adultos se sienten mejor con 7–9 horas.';

  @override
  String get less => 'Menos';

  @override
  String get more => 'Más';

  @override
  String get bedtimeReminder => 'Recordatorio para dormir';

  @override
  String bedtimeReminderSub(int minutes, String time) {
    return '$minutes min antes de acostarte ($time)';
  }

  @override
  String bedtimeReminderAtSub(String time) {
    return 'A la hora de dormir ($time)';
  }

  @override
  String get reminderLead => 'Avisarme';

  @override
  String leadMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get atBedtime => 'A la hora de dormir';

  @override
  String leadBefore(int minutes) {
    return '$minutes min antes';
  }

  @override
  String get morningNudge => 'Aviso matutino';

  @override
  String morningNudgeSub(String time) {
    return 'A las $time si no registraste anoche';
  }

  @override
  String get reminderBlocked =>
      'Las notificaciones de esta app están desactivadas';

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
  String get notMedicalTitle => 'No es un dispositivo médico';

  @override
  String get notMedicalBody =>
      'Drift es un diario. Si tu sueño te preocupa, consulta a un médico.';

  @override
  String bedtimeTitle(int minutes) {
    return 'A dormir en $minutes min 🌙';
  }

  @override
  String get bedtimeNowTitle => 'Hora de dormir 🌙';

  @override
  String bedtimeAt(String time) {
    return 'Luces fuera a las $time.';
  }

  @override
  String get bedtimeBody1 => 'Hora de relajarte y dejar el móvil.';

  @override
  String get bedtimeBody2 => 'Baja las luces y ponte cómodo.';

  @override
  String get bedtimeBody3 => 'Una tarde tranquila hace una noche mejor.';

  @override
  String get morningTitle => 'Buenos días ☀️';

  @override
  String get morningBody1 =>
      '¿Cómo dormiste? Registra anoche en unos segundos.';

  @override
  String get morningBody2 => 'Toca para añadir anoche a tu diario de sueño.';

  @override
  String get onboarding1Title => 'Registra tu sueño en dos toques';

  @override
  String get onboarding1Body =>
      '“Me voy a dormir” por la noche, “Me desperté” por la mañana. Valora la noche y añade lo que influyó.';

  @override
  String get onboarding2Title => 'Descubre tus patrones';

  @override
  String get onboarding2Body =>
      'Gráficos semanales, tu objetivo, regularidad, deuda de sueño y qué afecta a tus noches.';

  @override
  String get onboarding3Title => 'Un suave aviso para dormir';

  @override
  String get onboarding3Body =>
      'Un recordatorio para relajarte antes de acostarte. Tu diario de sueño se queda en tu dispositivo.';

  @override
  String get paywallF1 => 'Qué afecta a tu sueño';

  @override
  String get paywallF2 => 'Análisis de 30 y 90 días';

  @override
  String get paywallF3 => 'Tendencias de horarios durante meses';

  @override
  String get paywallF4 => 'Sin anuncios';
}
