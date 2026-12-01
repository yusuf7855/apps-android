// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Racha';

  @override
  String get navToday => 'Hoy';

  @override
  String get navStats => 'Estadísticas';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get greetingMorning => 'Buenos días';

  @override
  String get greetingAfternoon => 'Buenas tardes';

  @override
  String get greetingEvening => 'Buenas noches';

  @override
  String get greetingNight => 'Buenas noches';

  @override
  String todayProgress(int done, int total) {
    return '$done de $total completados';
  }

  @override
  String get todayAllDone => '¡Día perfecto! 🎉';

  @override
  String get todayKeepGoing => 'Sigue así, lo estás haciendo genial.';

  @override
  String get todayStart => 'Toda racha empieza con el primer paso.';

  @override
  String get todayNothingScheduled => 'No hay nada programado para este día.';

  @override
  String get restDay => 'Día de descanso';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Racha de $count días',
      one: 'Racha de 1 día',
      zero: 'Aún sin racha',
    );
    return '$_temp0';
  }

  @override
  String goalProgress(int count, int goal) {
    return '$count/$goal hoy';
  }

  @override
  String markDone(String name) {
    return 'Marcar $name como hecho';
  }

  @override
  String get emptyTitle => 'Planta tu primer hábito';

  @override
  String get emptyBody =>
      'Las pequeñas acciones diarias logran grandes resultados. Empieza con uno solo.';

  @override
  String get addHabit => 'Añadir hábito';

  @override
  String get newHabit => 'Nuevo hábito';

  @override
  String get editHabit => 'Editar hábito';

  @override
  String get habitName => 'Nombre';

  @override
  String get habitNameHint => 'p. ej., Leer 10 páginas';

  @override
  String get nameRequired => 'Ponle un nombre a tu hábito';

  @override
  String get templates => 'Inicio rápido';

  @override
  String get icon => 'Icono';

  @override
  String get color => 'Color';

  @override
  String get lockedColor => 'Color Premium';

  @override
  String get frequency => 'Frecuencia';

  @override
  String get everyDay => 'Todos los días';

  @override
  String get specificDays => 'Días concretos';

  @override
  String get pickAtLeastOneDay => 'Elige al menos un día';

  @override
  String get dailyGoal => 'Meta diaria';

  @override
  String timesPerDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count veces al día',
      one: 'Una vez al día',
    );
    return '$_temp0';
  }

  @override
  String get reminder => 'Recordatorio';

  @override
  String get reminderOff => 'Desactivado';

  @override
  String get deleteHabit => 'Eliminar hábito';

  @override
  String get deleteConfirm => 'Se eliminarán el hábito y todo su historial.';

  @override
  String get archive => 'Archivar';

  @override
  String get unarchive => 'Restaurar';

  @override
  String get archived => 'Hábitos archivados';

  @override
  String get archivedEmpty => 'No hay hábitos archivados.';

  @override
  String get details => 'Detalles';

  @override
  String get habitsSection => 'Hábitos';

  @override
  String get reorderHabits => 'Reordenar hábitos';

  @override
  String get reorderHint =>
      'Arrastra para cambiar el orden en la pantalla Hoy.';

  @override
  String get limitTitle => 'Llegaste al límite gratuito';

  @override
  String limitBody(int limit) {
    return 'El plan gratuito incluye $limit hábitos activos. Hazte Premium para tener hábitos ilimitados o mira un anuncio corto para desbloquear un espacio más.';
  }

  @override
  String get limitPremium => 'Sin límites';

  @override
  String get limitWatchAd => 'Mira un anuncio: +1 espacio';

  @override
  String get slotUnlocked => '¡Nuevo espacio desbloqueado!';

  @override
  String get currentStreak => 'Racha actual';

  @override
  String get bestStreak => 'Mejor racha';

  @override
  String get successRate => 'Éxito en 30 días';

  @override
  String get totalDone => 'Total completado';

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
  String get history => 'Historial';

  @override
  String get bestDays => 'Tus mejores días';

  @override
  String get less => 'Menos';

  @override
  String get more => 'Más';

  @override
  String get statsTitle => 'Estadísticas';

  @override
  String get lastSevenDays => 'Últimos 7 días';

  @override
  String get consistency => 'Los más constantes';

  @override
  String get statToday => 'Hoy';

  @override
  String get statWeek => 'Esta semana';

  @override
  String get statLongest => 'Racha más larga';

  @override
  String get statTotal => 'Completados';

  @override
  String get trendTitle => 'Tendencia de 30 días';

  @override
  String get unlockStats => 'Desbloquea estadísticas detalladas con Premium';

  @override
  String milestone(int count) {
    return '🔥 ¡Racha de $count días! ¡Sigue así!';
  }

  @override
  String get dayComplete => '¡Todo listo por hoy! 🎉';

  @override
  String get undo => 'Deshacer';

  @override
  String get progressReset => 'Progreso reiniciado';

  @override
  String get reminderBody => 'Es hora de tu hábito. ¡Mantén viva la racha!';

  @override
  String get eveningTitle => 'No rompas tu racha 🔥';

  @override
  String eveningBodyToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hoy todavía te esperan $count hábitos.',
      one: 'Hoy todavía te espera 1 hábito.',
    );
    return '$_temp0';
  }

  @override
  String get eveningBodyGeneric =>
      'Tómate un minuto para marcar los hábitos de hoy.';

  @override
  String get eveningReminder => 'Recordatorio nocturno';

  @override
  String get eveningReminderSub => 'Un aviso si aún tienes hábitos pendientes';

  @override
  String get onboarding1Title => 'Crea hábitos que duren';

  @override
  String get onboarding1Body =>
      'Marca tus hábitos diarios en segundos y mira cómo crecen tus rachas.';

  @override
  String get onboarding2Title => 'No te saltes ni un día';

  @override
  String get onboarding2Body =>
      'Los recordatorios inteligentes te avisan en el momento justo, y solo cuando importa.';

  @override
  String get onboarding3Title => 'Mira todo lo que has avanzado';

  @override
  String get onboarding3Body =>
      'Estadísticas y mapas de calor preciosos convierten tu progreso en motivación.';

  @override
  String get paywallF1 => 'Hábitos ilimitados';

  @override
  String get paywallF2 => 'Sin anuncios, nunca';

  @override
  String get paywallF3 => 'Estadísticas y tendencias detalladas';

  @override
  String get paywallF4 => 'Todos los colores desbloqueados';

  @override
  String get tplWater => 'Beber agua';

  @override
  String get tplRead => 'Leer 10 páginas';

  @override
  String get tplWalk => 'Caminar 30 minutos';

  @override
  String get tplMeditate => 'Meditar';

  @override
  String get tplWakeUp => 'Madrugar';

  @override
  String get tplStretch => 'Estirar';

  @override
  String get tplJournal => 'Escribir un diario';

  @override
  String get tplNoPhone => 'Sin pantallas antes de dormir';

  @override
  String get tplVitamins => 'Tomar vitaminas';

  @override
  String get tplLanguage => 'Practicar un idioma';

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
  String get discardHabitTitle => '¿Descartar este hábito?';

  @override
  String get discardChangesTitle => '¿Descartar los cambios?';

  @override
  String get discardBody => 'Lo que escribiste no se guardará.';

  @override
  String get discard => 'Descartar';

  @override
  String get keepEditing => 'Seguir editando';

  @override
  String get habitDeleted => 'Hábito eliminado';

  @override
  String get habitArchived => 'Hábito archivado';

  @override
  String get backToToday => 'Volver a hoy';
}
