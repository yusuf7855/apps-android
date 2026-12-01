// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Drop';

  @override
  String get navToday => 'Hoy';

  @override
  String get navHistory => 'Historial';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get headline => 'Hidrátate';

  @override
  String ofGoal(String goal) {
    return 'de $goal';
  }

  @override
  String remaining(String amount) {
    return 'Faltan $amount';
  }

  @override
  String get goalReached => '¡Meta cumplida! 🎉';

  @override
  String get goalReachedToast =>
      '¡Meta diaria cumplida! Tu cuerpo te lo agradece 💧';

  @override
  String get quickAdd => 'Añadir rápido';

  @override
  String get custom => 'Personalizar';

  @override
  String get todayLog => 'Registro de hoy';

  @override
  String get emptyLog =>
      'Aún no has registrado nada hoy. ¡Empieza con un vaso de agua!';

  @override
  String get entryDeleted => 'Registro eliminado';

  @override
  String get undo => 'Deshacer';

  @override
  String addAmount(String amount) {
    return 'Añadir $amount';
  }

  @override
  String get drink => 'Bebida';

  @override
  String get drinkWater => 'Agua';

  @override
  String get drinkTea => 'Té';

  @override
  String get drinkCoffee => 'Café';

  @override
  String get drinkJuice => 'Jugo';

  @override
  String get drinkMilk => 'Leche';

  @override
  String get drinkSparkling => 'Agua con gas';

  @override
  String get lockedDrink => 'Bebida Premium';

  @override
  String get unlockDrinks => 'Mira un anuncio: todas las bebidas 24 h';

  @override
  String get drinksUnlocked =>
      '¡Todas las bebidas desbloqueadas durante 24 horas!';

  @override
  String get cupSizeTitle => 'Tamaño del vaso';

  @override
  String get cupSizeHint =>
      'Elige cuánto registra este botón de añadir rápido.';

  @override
  String get cupSizesReset => 'Restablecer tamaños predeterminados';

  @override
  String get editEntry => 'Editar registro';

  @override
  String get entryTime => 'Hora';

  @override
  String get entryUpdated => 'Registro actualizado';

  @override
  String get historyTitle => 'Historial';

  @override
  String get lastSevenDays => 'Últimos 7 días';

  @override
  String get average => 'Promedio diario';

  @override
  String get goalDays => 'Días con meta (30 d)';

  @override
  String get streak => 'Racha de metas';

  @override
  String get bestDay => 'Mejor día';

  @override
  String get trendTitle => 'Tendencia de 30 días';

  @override
  String get unlockStats => 'Desbloquea el historial completo con Premium';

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
  String get hydrationSection => 'Hidratación';

  @override
  String get dailyGoal => 'Meta diaria';

  @override
  String get unit => 'Unidad';

  @override
  String get reminders => 'Recordatorios';

  @override
  String remindersSub(int hours, String start, String end) {
    return 'Cada $hours h, $start–$end';
  }

  @override
  String get interval => 'Intervalo';

  @override
  String everyHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada $count horas',
      one: 'Cada hora',
    );
    return '$_temp0';
  }

  @override
  String get startTime => 'Desde';

  @override
  String get endTime => 'Hasta';

  @override
  String get goalCalcTitle => 'Personaliza tu meta';

  @override
  String get goalCalcBody =>
      'Dinos tu peso y te sugeriremos una meta diaria saludable.';

  @override
  String get weight => 'Peso';

  @override
  String get active => 'Hago ejercicio con regularidad';

  @override
  String suggested(String amount) {
    return 'Sugerido: $amount';
  }

  @override
  String get useGoal => 'Usar esta meta';

  @override
  String get setGoal => 'Fijar meta';

  @override
  String get reminderTitle => 'Drop 💧';

  @override
  String get reminder1 => 'Es hora de un vaso de agua.';

  @override
  String get reminder2 => 'Tu cuerpo te lo agradecerá. ¡Toma unos sorbos!';

  @override
  String get reminder3 =>
      'Mantén la mente despierta: el agua te ayuda a concentrarte.';

  @override
  String reminderRemaining(String amount) {
    return 'Te faltan $amount para tu meta de hoy.';
  }

  @override
  String get onboarding1Title => 'Bebe más, siéntete mejor';

  @override
  String get onboarding1Body =>
      'Hidratarte mejora tu energía, tu concentración y tu ánimo. Drop te lo pone fácil.';

  @override
  String get onboarding2Title => 'Registra con un toque';

  @override
  String get onboarding2Body =>
      'Añade al instante tu vaso o botella habitual y mira cómo sube la ola.';

  @override
  String get onboarding3Title => 'Recordatorios amables';

  @override
  String get onboarding3Body =>
      'Recibe un aviso amable durante el día, nunca después de cumplir tu meta.';

  @override
  String get paywallF1 => 'Todos los tipos de bebida';

  @override
  String get paywallF2 => 'Sin anuncios';

  @override
  String get paywallF3 => 'Historial completo y tendencias';

  @override
  String get paywallF4 => 'Apoya a un desarrollador independiente';

  @override
  String get quickAddHint => 'Mantén pulsado un vaso para cambiar su tamaño';

  @override
  String get paywallF5 => 'Tus propios tamaños de vaso';

  @override
  String get reminderBlocked =>
      'Las notificaciones de esta app están bloqueadas';

  @override
  String get reminderNeedsPermission =>
      'Los recordatorios necesitan notificaciones. Permítelas cuando tu teléfono pregunte.';

  @override
  String get notificationsOffTitle => 'Las notificaciones están desactivadas';

  @override
  String notificationsOffAndroid(String app) {
    return 'Tu teléfono ya no volverá a preguntar. Para recibir recordatorios, permite las notificaciones en Ajustes › Aplicaciones › $app › Notificaciones.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Tu teléfono ya no volverá a preguntar. Para recibir recordatorios, permite las notificaciones en Ajustes › $app › Notificaciones.';
  }

  @override
  String get reminderWindowInvalid => 'El inicio debe ser antes del final.';

  @override
  String get entryTimeFuture => 'Esa hora todavía no ha llegado.';
}
