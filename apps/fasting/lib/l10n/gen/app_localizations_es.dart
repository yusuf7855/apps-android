// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Window';

  @override
  String get navTimer => 'Temporizador';

  @override
  String get navHistory => 'Historial';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get titleFasting => 'Estás en ayuno';

  @override
  String get titleEating => 'Ventana de comida';

  @override
  String get titleReady => '¿Todo listo para ayunar?';

  @override
  String get changePlan => 'Cambiar plan';

  @override
  String get elapsed => 'Transcurrido';

  @override
  String get eatingWindow => 'Ventana de comida';

  @override
  String get yourPlan => 'Tu plan';

  @override
  String get timeToFast => 'Hora de ayunar';

  @override
  String get readyWhenYouAre => 'Empieza cuando quieras';

  @override
  String nextFastAt(String time) {
    return 'Próximo ayuno a las $time';
  }

  @override
  String percentOfGoal(String percent) {
    return '$percent de la meta';
  }

  @override
  String get goalReached => '¡Meta alcanzada! 🎉';

  @override
  String get started => 'Inicio';

  @override
  String get goal => 'Meta';

  @override
  String get left => 'Faltan';

  @override
  String get extra => 'Extra';

  @override
  String get plan => 'Plan';

  @override
  String get eating => 'Comida';

  @override
  String get streak => 'Racha';

  @override
  String get startFast => 'Empezar ayuno';

  @override
  String get endFast => 'Terminar ayuno';

  @override
  String get editStart => 'Editar hora de inicio';

  @override
  String fastStartedToast(String time) {
    return 'Ayuno iniciado. Meta a las $time';
  }

  @override
  String fastCompleteToast(String duration) {
    return 'Ayuno completado: $duration. ¡Bien hecho! 🎉';
  }

  @override
  String fastEndedToast(String duration) {
    return 'Ayuno terminado tras $duration';
  }

  @override
  String goalReachedToast(String goal) {
    return '¡Alcanzaste tu meta de $goal! 🎉';
  }

  @override
  String get endEarlyTitle => '¿Terminar el ayuno antes?';

  @override
  String endEarlyBody(String elapsed, String goal) {
    return 'Llevas $elapsed de tu meta de $goal. Se guardará como no completado.';
  }

  @override
  String get stagesTitle => 'Etapas del ayuno';

  @override
  String stageRange(int from, int to) {
    return '$from–$to h';
  }

  @override
  String stageFrom(int from) {
    return '$from h+';
  }

  @override
  String get stageNow => 'Ahora';

  @override
  String get stageDigestingTitle => 'Digestión';

  @override
  String get stageDigestingBody =>
      'Tu cuerpo aún está ocupado con tu última comida.';

  @override
  String get stageSettlingTitle => 'Adaptación';

  @override
  String get stageSettlingBody =>
      'La digestión se calma. El hambre puede llegar en oleadas; agua, té o café solo pueden ayudar.';

  @override
  String get stageFastingTitle => 'Ayuno';

  @override
  String get stageFastingBody =>
      'Muchas personas notan que el hambre baja por aquí. Sigue bebiendo agua.';

  @override
  String get stageDeepTitle => 'Ayuno profundo';

  @override
  String get stageDeepBody =>
      'Superaste la clásica marca de 16 horas. Escucha a tu cuerpo.';

  @override
  String get stageExtendedTitle => 'Ayuno prolongado';

  @override
  String get stageExtendedBody =>
      'Los ayunos largos no son para todos. Detente si no te sientes bien.';

  @override
  String get disclaimer =>
      'Solo informativo, no es consejo médico. Consulta a un médico antes de ayunar si estás embarazada o en lactancia, tienes diabetes u otra condición médica, tomas medicamentos o has tenido un trastorno alimentario.';

  @override
  String get choosePlan => 'Elige tu plan';

  @override
  String get planGentle => 'Inicio suave';

  @override
  String get planEasy => 'Fácil';

  @override
  String get planPopular => 'El más popular';

  @override
  String get planIntermediate => 'Intermedio';

  @override
  String get planAdvanced => 'Avanzado';

  @override
  String get planOmad => 'Una comida al día';

  @override
  String get planCustom => 'Personalizado';

  @override
  String get planCustomDesc => 'Tus propias horas';

  @override
  String get customPlanTitle => 'Plan personalizado';

  @override
  String get usePlan => 'Usar este plan';

  @override
  String planChangedToast(String plan) {
    return 'Plan cambiado a $plan';
  }

  @override
  String fastHoursLabel(int hours) {
    return '$hours h de ayuno';
  }

  @override
  String eatHoursLabel(int hours) {
    return '$hours h de comida';
  }

  @override
  String get editStartTitle => 'Editar hora de inicio';

  @override
  String get editFastTitle => 'Editar ayuno';

  @override
  String get start => 'Inicio';

  @override
  String get end => 'Fin';

  @override
  String durationOfGoal(String duration, String goal) {
    return '$duration de $goal';
  }

  @override
  String get completed => 'Completado';

  @override
  String get notCompleted => 'No completado';

  @override
  String get errorEndBeforeStart => 'El fin debe ser posterior al inicio.';

  @override
  String get errorFuture => 'Las horas no pueden estar en el futuro.';

  @override
  String get errorOverlap => 'Se solapa con otro ayuno.';

  @override
  String get deleteFast => 'Eliminar ayuno';

  @override
  String get discardFast => 'Descartar este ayuno';

  @override
  String get deleteFastTitle => '¿Eliminar este ayuno?';

  @override
  String get deleteFastBody => 'Se quitará de tu historial.';

  @override
  String get discardFastBody =>
      'El temporizador se detiene y este ayuno no se guarda.';

  @override
  String get fastDeleted => 'Ayuno eliminado';

  @override
  String get fastUpdated => 'Ayuno actualizado';

  @override
  String get undo => 'Deshacer';

  @override
  String get historyTitle => 'Historial';

  @override
  String get rangeWeek => '7 días';

  @override
  String get rangeMonth => '30 días';

  @override
  String get rangeQuarter => '90 días';

  @override
  String get rangeAll => 'Todo';

  @override
  String get statStreak => 'Racha actual';

  @override
  String get statLongest => 'Ayuno más largo';

  @override
  String get statAverage => 'Ayuno promedio';

  @override
  String get statSuccess => 'Metas logradas';

  @override
  String get lastSevenDays => 'Últimos 7 días';

  @override
  String get lastThirtyDays => 'Últimos 30 días';

  @override
  String get fastsTitle => 'Tus ayunos';

  @override
  String get emptyHistoryTitle => 'Aún no hay ayunos';

  @override
  String get emptyHistoryBody => 'Termina tu primer ayuno y aparecerá aquí.';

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
  String hoursValue(String hours) {
    return '$hours h';
  }

  @override
  String get fastingSection => 'Ayuno';

  @override
  String get notifyComplete => 'Aviso de ayuno completado';

  @override
  String get notifyCompleteSub => 'Cuando alcances tu meta';

  @override
  String get notifyHalfway => 'Ánimo a mitad de camino';

  @override
  String get notifyHalfwaySub => 'Un pequeño impulso a mitad del ayuno';

  @override
  String get notifyStart => 'Recordatorio para ayunar';

  @override
  String get notifyStartSub => 'Cuando termine tu ventana de comida';

  @override
  String get notifCompleteTitle => 'Ayuno completado 🎉';

  @override
  String notifCompleteBody(String goal) {
    return 'Alcanzaste tu meta de $goal. Termina el ayuno cuando quieras.';
  }

  @override
  String get notifHalfwayTitle => 'Ya vas por la mitad 💪';

  @override
  String notifHalfwayBody(String done, String left) {
    return 'Llevas $done, faltan $left. ¡Tú puedes!';
  }

  @override
  String get notifStartTitle => 'Hora de empezar tu ayuno';

  @override
  String notifStartBody(String plan) {
    return 'Tu ventana de comida $plan se cerró. Toca para iniciar el temporizador.';
  }

  @override
  String get onboarding1Title => 'Ayunar, así de fácil';

  @override
  String get onboarding1Body =>
      'Empieza un ayuno con un toque y mira cómo se llena tu anillo de progreso.';

  @override
  String get onboarding2Title => 'Encuentra tu ventana';

  @override
  String get onboarding2Body =>
      '13:11, 16:8, 18:6 o una comida al día. Cambia de plan cuando quieras.';

  @override
  String get onboarding3Title => 'Recordatorios amables';

  @override
  String get onboarding3Body =>
      'Te avisamos cuando completes tu ayuno. Tus datos se quedan en tu dispositivo.';

  @override
  String get paywallF1 => 'Todos los planes: 18:6, 20:4 y OMAD';

  @override
  String get paywallF2 => 'Horas de ayuno personalizadas';

  @override
  String get paywallF3 => 'Historial y estadísticas completos';

  @override
  String get paywallF4 => 'Sin anuncios';

  @override
  String get reminderBlocked =>
      'Las notificaciones de esta app están bloqueadas';

  @override
  String get reminderNeedsPermission =>
      'Los avisos de ayuno necesitan notificaciones. Permítelas cuando tu teléfono pregunte.';

  @override
  String get notificationsOffTitle => 'Las notificaciones están desactivadas';

  @override
  String notificationsOffAndroid(String app) {
    return 'Tu teléfono ya no volverá a preguntar. Para recibir los avisos de ayuno, permite las notificaciones en Ajustes › Aplicaciones › $app › Notificaciones.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Tu teléfono ya no volverá a preguntar. Para recibir los avisos de ayuno, permite las notificaciones en Ajustes › $app › Notificaciones.';
  }

  @override
  String fastStartedNoAlerts(String time) {
    return 'Ayuno iniciado. Las notificaciones están desactivadas, así que no habrá aviso a las $time.';
  }
}
