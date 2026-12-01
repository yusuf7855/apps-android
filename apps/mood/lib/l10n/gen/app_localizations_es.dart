// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Hue';

  @override
  String get navToday => 'Hoy';

  @override
  String get navCalendar => 'Calendario';

  @override
  String get navInsights => 'Análisis';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get moodAwful => 'Fatal';

  @override
  String get moodBad => 'Mal';

  @override
  String get moodOkay => 'Regular';

  @override
  String get moodGood => 'Bien';

  @override
  String get moodGreat => 'Genial';

  @override
  String get greetingMorning => 'Buenos días';

  @override
  String get greetingAfternoon => 'Buenas tardes';

  @override
  String get greetingEvening => 'Buenas noches';

  @override
  String get greetingNight => 'Hola, ave nocturna';

  @override
  String get howAreYou => '¿Cómo te sientes?';

  @override
  String get tapToCheckIn => 'Toca una cara para registrar';

  @override
  String get reactionGreat => '¡Me encanta! ✨';

  @override
  String get reactionGood => '¡Qué bien! 🙂';

  @override
  String get reactionOkay => 'Gracias por registrarlo';

  @override
  String get reactionLow => 'Gracias por compartirlo. Sé amable contigo 💛';

  @override
  String savedAt(String time) {
    return 'Guardado a las $time';
  }

  @override
  String get whatsUp => '¿Qué has hecho?';

  @override
  String get noteHint => 'Añade una nota…';

  @override
  String get notePrivate => 'Privado: tu diario se queda en este dispositivo';

  @override
  String get done => 'Listo';

  @override
  String get thisWeek => 'Esta semana';

  @override
  String get todayTitle => 'Hoy';

  @override
  String averageValue(String value) {
    return 'media $value';
  }

  @override
  String get noEntriesToday => 'Tus registros de hoy aparecerán aquí.';

  @override
  String get streakTooltip => 'Racha de registros';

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
  String milestoneToast(int days) {
    return '¡Racha de $days días! 🎉';
  }

  @override
  String milestoneGentle(int days) {
    return '$days días registrando. Sé amable contigo hoy 💛';
  }

  @override
  String get entrySaved => 'Registro guardado';

  @override
  String get entryUpdated => 'Registro actualizado';

  @override
  String get entryDeleted => 'Registro eliminado';

  @override
  String get undo => 'Deshacer';

  @override
  String get newEntryTitle => 'Nuevo registro';

  @override
  String get editEntryTitle => 'Editar registro';

  @override
  String get time => 'Hora';

  @override
  String get errorFuture => 'Los registros no pueden estar en el futuro.';

  @override
  String get tagsTitle => 'Actividades';

  @override
  String get deleteEntry => 'Eliminar registro';

  @override
  String get discardEntryTitle => '¿Descartar este registro?';

  @override
  String get discardChangesTitle => '¿Descartar los cambios?';

  @override
  String get discardBody => 'Lo que escribiste no se guardará.';

  @override
  String get discard => 'Descartar';

  @override
  String get keepEditing => 'Seguir editando';

  @override
  String get tagSleep => 'Dormí bien';

  @override
  String get tagExercise => 'Ejercicio';

  @override
  String get tagNature => 'Naturaleza';

  @override
  String get tagFriends => 'Amigos';

  @override
  String get tagFamily => 'Familia';

  @override
  String get tagLove => 'Amor';

  @override
  String get tagWork => 'Trabajo';

  @override
  String get tagReading => 'Lectura';

  @override
  String get tagRest => 'Descanso';

  @override
  String get tagFood => 'Buena comida';

  @override
  String get tagMusic => 'Música';

  @override
  String get tagCreative => 'Creatividad';

  @override
  String get tagSelfcare => 'Autocuidado';

  @override
  String get tagUnwell => 'Malestar';

  @override
  String get newTag => 'Nueva';

  @override
  String get newTagTitle => 'Nueva actividad';

  @override
  String get tagNameHint => 'Nombre, p. ej. Yoga';

  @override
  String get createTag => 'Añadir actividad';

  @override
  String tagCreated(String name) {
    return '$name añadida';
  }

  @override
  String get manageTags => 'Actividades';

  @override
  String get manageTagsSub =>
      'Oculta las predefinidas, añade o quita las tuyas';

  @override
  String get yourTags => 'Tus actividades';

  @override
  String get noCustomTags => 'Aún no has añadido ninguna.';

  @override
  String get builtInTags => 'Predefinidas';

  @override
  String freeTagsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actividades propias más gratis',
      one: '1 actividad propia más gratis',
      zero: 'No te quedan actividades propias gratis. Con Premium, ilimitadas.',
    );
    return '$_temp0';
  }

  @override
  String deleteTagTitle(String name) {
    return '¿Eliminar «$name»?';
  }

  @override
  String get deleteTagBody =>
      'Desaparecerá de tus registros. Tus estados de ánimo y notas se quedan.';

  @override
  String get tagDeleted => 'Actividad eliminada';

  @override
  String get calendarTitle => 'Calendario';

  @override
  String get viewMonth => 'Mes';

  @override
  String get viewYear => 'Año';

  @override
  String get previousMonth => 'Anterior';

  @override
  String get nextMonth => 'Siguiente';

  @override
  String get monthEntriesTitle => 'Registros de este mes';

  @override
  String get noEntriesMonth => 'No hay registros este mes.';

  @override
  String get monthAverage => 'Media del mes';

  @override
  String get daysLogged => 'Días registrados';

  @override
  String daysLoggedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días registrados',
      one: '1 día registrado',
    );
    return '$_temp0';
  }

  @override
  String get lockedMonthTitle => 'Ve cada mes en color';

  @override
  String get lockedMonthBody =>
      'Tus registros están a salvo en la lista de abajo. Premium los muestra todos en el calendario.';

  @override
  String get lockedYearBody => 'Premium muestra todo tu año en píxeles.';

  @override
  String get unlock => 'Desbloquear';

  @override
  String get dayEmpty => 'Nada registrado este día.';

  @override
  String checkIns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros',
      one: '1 registro',
    );
    return '$_temp0';
  }

  @override
  String get addForDay => 'Añadir registro';

  @override
  String get insightsTitle => 'Análisis';

  @override
  String get rangeMonth => '30 días';

  @override
  String get rangeQuarter => '90 días';

  @override
  String get rangeYear => 'Año';

  @override
  String get statStreak => 'Racha actual';

  @override
  String get statBestStreak => 'Mejor racha';

  @override
  String get statCheckIns => 'Registros';

  @override
  String get statAverage => 'Ánimo medio';

  @override
  String get trendTitle => 'Tu ánimo en el tiempo';

  @override
  String get weekdayTitle => 'Por día de la semana';

  @override
  String get distributionTitle => 'Reparto de ánimos';

  @override
  String get liftsTitle => 'Qué te sube el ánimo';

  @override
  String get liftsSubtitle => 'Tu ánimo medio con y sin cada actividad';

  @override
  String get liftsEmpty =>
      'Añade actividades a unos cuantos registros más para ver patrones.';

  @override
  String get lowsTitle => 'Frecuente en días difíciles';

  @override
  String get liftsLockedTitle => 'Descubre qué te sube el ánimo';

  @override
  String get liftsLockedBody =>
      'Mira qué actividades acompañan a tus mejores días.';

  @override
  String withVsWithout(String withValue, String withoutValue) {
    return '$withValue con · $withoutValue sin';
  }

  @override
  String get emptyInsightsTitle => 'Aún no hay registros';

  @override
  String get emptyInsightsBody =>
      'Registra unos días y tus patrones aparecerán aquí.';

  @override
  String get disclaimer =>
      'Hue es un diario personal, no una herramienta médica ni de salud mental. Si lo estás pasando mal, habla con alguien de confianza o con un profesional de la salud.';

  @override
  String get journalSection => 'Diario';

  @override
  String get reminder => 'Recordatorio diario';

  @override
  String reminderSub(String time) {
    return 'Un aviso suave a las $time';
  }

  @override
  String get reminderTime => 'Hora del recordatorio';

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
  String get notMedicalTitle => 'No es una herramienta médica';

  @override
  String get notMedicalBody =>
      'Si lo estás pasando mal, habla con alguien de confianza o con un profesional.';

  @override
  String get reminderTitle => '¿Cómo te sientes? 🌤️';

  @override
  String get reminderBody1 => 'Tómate diez segundos para ver cómo estás.';

  @override
  String get reminderBody2 => 'Un registro rápido mantiene tu racha.';

  @override
  String get reminderBody3 => '¿Qué tal tu día? Añádelo a tu diario.';

  @override
  String get onboarding1Title => 'Fíjate en cómo te sientes';

  @override
  String get onboarding1Body =>
      'Regístralo con un toque. Añade lo que hiciste y una nota si quieres.';

  @override
  String get onboarding2Title => 'Descubre tus patrones';

  @override
  String get onboarding2Body =>
      'Tus días en color, gráficos semanales y lo que te sube el ánimo.';

  @override
  String get onboarding3Title => 'Privado por diseño';

  @override
  String get onboarding3Body =>
      'Tu diario se queda en tu dispositivo. Un recordatorio diario suave te ayuda a seguir.';

  @override
  String get paywallF1 => 'Todo tu historial en color + año en píxeles';

  @override
  String get paywallF2 => 'Qué te sube el ánimo';

  @override
  String get paywallF3 => 'Tendencias de 90 días y del año';

  @override
  String get paywallF4 => 'Actividades propias ilimitadas';

  @override
  String get paywallF5 => 'Sin anuncios';
}
