// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Thrift';

  @override
  String get navHome => 'Inicio';

  @override
  String get navStats => 'Estadísticas';

  @override
  String get navCategories => 'Categorías';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get homeOverline => 'Este mes';

  @override
  String get spent => 'Gastado';

  @override
  String ofBudget(String amount) {
    return 'de $amount';
  }

  @override
  String ofIncome(String amount) {
    return 'de $amount de ingresos';
  }

  @override
  String get left => 'Disponible';

  @override
  String perDayHint(String amount, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$amount al día durante los próximos $days días',
      one: 'Te quedan $amount para hoy',
    );
    return '$_temp0';
  }

  @override
  String overBudget(String amount) {
    return '$amount por encima del presupuesto';
  }

  @override
  String overIncome(String amount) {
    return '$amount por encima de los ingresos del mes';
  }

  @override
  String get overBudgetHint => 'Intenta gastar poco el resto del mes.';

  @override
  String get fromIncome => 'Contando desde los ingresos de este mes';

  @override
  String get budgetFallback =>
      'Sin ingresos este mes: contando desde tu presupuesto';

  @override
  String get noBudgetTitle => 'Aún no hay presupuesto';

  @override
  String get noBudgetBody =>
      'Fija un presupuesto mensual para ver cuánto te queda cada día.';

  @override
  String get setBudget => 'Fijar presupuesto';

  @override
  String get noIncomeTitle => 'Aún no hay ingresos este mes';

  @override
  String get noIncomeBody =>
      'Añade los ingresos del mes para ver cuánto te queda cada día.';

  @override
  String get addIncome => 'Añadir ingreso';

  @override
  String dayOfPeriod(int day, int days) {
    return 'Día $day de $days';
  }

  @override
  String get spentToday => 'Gastado hoy';

  @override
  String get spentThisWeek => 'Esta semana';

  @override
  String get incomeMinusSpent => 'Ingresos − gastos';

  @override
  String get incomeThisMonth => 'Ingresos';

  @override
  String get averagePerDay => 'Media diaria';

  @override
  String get transactions => 'Movimientos';

  @override
  String get today => 'Hoy';

  @override
  String get yesterday => 'Ayer';

  @override
  String get emptyTitle => 'Aún no hay nada';

  @override
  String get emptyBody =>
      'Añade tu primer gasto: importe, categoría y guardar.';

  @override
  String get addExpense => 'Añadir gasto';

  @override
  String get emptyPeriodBody => 'Aún no has registrado nada este mes.';

  @override
  String get newExpense => 'Nuevo gasto';

  @override
  String get newIncome => 'Nuevo ingreso';

  @override
  String get editEntry => 'Editar movimiento';

  @override
  String get expense => 'Gasto';

  @override
  String get income => 'Ingreso';

  @override
  String get noteHint => 'Añadir una nota';

  @override
  String get deleteEntry => 'Eliminar movimiento';

  @override
  String get deleteEntryTitle => '¿Eliminar este movimiento?';

  @override
  String get deleteEntryBody => 'Dejará de contar en tus totales.';

  @override
  String get entryDeleted => 'Movimiento eliminado';

  @override
  String get entryUpdated => 'Movimiento actualizado';

  @override
  String entryAdded(String category, String amount) {
    return '$category · $amount añadido';
  }

  @override
  String get undo => 'Deshacer';

  @override
  String get keypadBackspace => 'Borrar cifra';

  @override
  String get pickDay => 'Cambiar día';

  @override
  String get addCategory => 'Nueva';

  @override
  String get discardExpenseTitle => '¿Descartar este gasto?';

  @override
  String get discardIncomeTitle => '¿Descartar este ingreso?';

  @override
  String get discardChangesTitle => '¿Descartar los cambios?';

  @override
  String get discardBody => 'Lo que escribiste no se guardará.';

  @override
  String get discard => 'Descartar';

  @override
  String get keepEditing => 'Seguir editando';

  @override
  String get statsTitle => 'Estadísticas';

  @override
  String get previousPeriod => 'Mes anterior';

  @override
  String get nextPeriod => 'Mes siguiente';

  @override
  String compareLess(String percent) {
    return '$percent menos que el mes pasado';
  }

  @override
  String compareMore(String percent) {
    return '$percent más que el mes pasado';
  }

  @override
  String get compareSame => 'Casi igual que el mes pasado';

  @override
  String get compareSameDays => 'Comparado con los mismos días del mes pasado';

  @override
  String get compareNone => 'Aún no hay un mes con el que comparar';

  @override
  String get statBiggest => 'Categoría principal';

  @override
  String get statExpenses => 'Gastos';

  @override
  String get byCategory => 'Por categoría';

  @override
  String get byCategoryEmpty => 'No hay gastos este mes.';

  @override
  String get lastMonths => 'Últimos 6 meses';

  @override
  String get chartLegend => 'Línea discontinua: tu presupuesto mensual';

  @override
  String get emptyStatsTitle => 'Aún no hay cifras';

  @override
  String get emptyStatsBody =>
      'Cuando registres algunos gastos, verás aquí tus categorías y meses.';

  @override
  String get statsEmptyCurrentTitle => 'Aún no hay nada este mes';

  @override
  String get statsEmptyCurrentBody =>
      'Las cifras de este mes aparecerán aquí cuando añadas gastos.';

  @override
  String get statsEmptyPastTitle => 'Nada registrado ese mes';

  @override
  String get statsEmptyPastBody => 'Usa las flechas para ver otros meses.';

  @override
  String ofLimit(String spent, String limit) {
    return '$spent de $limit';
  }

  @override
  String overLimit(String amount) {
    return '$amount por encima del límite';
  }

  @override
  String get categoriesTitle => 'Categorías';

  @override
  String categorySpent(String amount) {
    return '$amount este mes';
  }

  @override
  String get nothingSpent => 'Nada este mes';

  @override
  String get newCategory => 'Nueva categoría';

  @override
  String get editCategory => 'Editar categoría';

  @override
  String get categoryNameHint => 'Nombre de la categoría';

  @override
  String get createCategory => 'Crear categoría';

  @override
  String get yourCategories => 'Tus categorías';

  @override
  String get builtInCategories => 'Predeterminadas';

  @override
  String get noCustomCategories =>
      'Crea tus propias categorías: gimnasio, mascota, niños…';

  @override
  String freeCategoriesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Te quedan $count categorías propias gratis',
      one: 'Te queda 1 categoría propia gratis',
      zero: 'No te quedan categorías propias gratis',
    );
    return '$_temp0';
  }

  @override
  String deleteCategoryTitle(String name) {
    return '¿Eliminar «$name»?';
  }

  @override
  String get deleteCategoryBody =>
      'Sus gastos se mantienen y cuentan como Otros.';

  @override
  String get deleteCategory => 'Eliminar categoría';

  @override
  String get categoryDeleted => 'Categoría eliminada';

  @override
  String categoryCreated(String name) {
    return '«$name» añadida';
  }

  @override
  String get monthlyLimit => 'Límite mensual';

  @override
  String get monthlyLimitSub => 'Mira cuándo una categoría se pasa';

  @override
  String get noLimit => 'Ninguno';

  @override
  String limitTitle(String category) {
    return '$category: límite mensual';
  }

  @override
  String get removeLimit => 'Sin límite';

  @override
  String get color => 'Color';

  @override
  String get icon => 'Icono';

  @override
  String get catFood => 'Comer fuera';

  @override
  String get catGroceries => 'Supermercado';

  @override
  String get catTransport => 'Transporte';

  @override
  String get catHome => 'Casa y alquiler';

  @override
  String get catBills => 'Facturas';

  @override
  String get catShopping => 'Compras';

  @override
  String get catHealth => 'Salud';

  @override
  String get catFun => 'Ocio';

  @override
  String get catCoffee => 'Café';

  @override
  String get catOther => 'Otros';

  @override
  String get budgetSection => 'Presupuesto';

  @override
  String get currency => 'Moneda';

  @override
  String get currencyNote =>
      'Al cambiarla, los importes no cambian: no se convierte nada.';

  @override
  String get monthlyBudget => 'Presupuesto mensual';

  @override
  String get monthlyBudgetSub => 'Lo que piensas gastar en un mes';

  @override
  String get monthlyBudgetFallbackSub => 'Se usa en meses sin ingresos';

  @override
  String get budgetSheetHint =>
      'Todo lo que piensas gastar en un mes, alquiler y facturas incluidos.';

  @override
  String get removeBudget => 'Sin presupuesto';

  @override
  String get none => 'Ninguno';

  @override
  String get startDay => 'El mes empieza el';

  @override
  String get startDaySub => 'Por ejemplo, el día de cobro';

  @override
  String startDayValue(int day) {
    return 'Día $day';
  }

  @override
  String get startDayTitle => 'Tu mes empieza el día…';

  @override
  String startDayPreview(String range) {
    return 'Este mes: $range';
  }

  @override
  String get incomeBased => 'Contar desde los ingresos';

  @override
  String get incomeBasedSub =>
      '«Disponible» son los ingresos del mes menos los gastos';

  @override
  String get reminder => 'Recordatorio nocturno';

  @override
  String reminderSub(String time) {
    return 'Cada día a las $time';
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
  String get reminderTitle => '¿Has gastado algo hoy? 🐷';

  @override
  String get reminderBody1 => 'Registra los gastos de hoy en unos toques.';

  @override
  String get reminderBody2 => 'Un repaso rápido mantiene tu mes en orden.';

  @override
  String get reminderBody3 =>
      '¿Café, comida, súper? Añádelos mientras lo recuerdas.';

  @override
  String get unlock => 'Desbloquear';

  @override
  String get onboarding1Title => 'Sabe a dónde va tu dinero';

  @override
  String get onboarding1Body =>
      'Registra tus gastos en segundos y ve todo tu mes de un vistazo.';

  @override
  String get onboarding2Title => 'Tres toques y listo';

  @override
  String get onboarding2Body =>
      'Escribe el importe, elige la categoría y guarda. La fecha de hoy ya está puesta.';

  @override
  String get onboarding3Title => 'Un presupuesto a tu ritmo';

  @override
  String get onboarding3Body =>
      'Fija un presupuesto mensual y tu día de cobro: Thrift te dice cuánto puedes gastar cada día.';

  @override
  String get paywallF1 => 'Categorías propias ilimitadas';

  @override
  String get paywallF2 => 'Límites mensuales por categoría';

  @override
  String get paywallF3 => 'Sin anuncios';

  @override
  String get paywallF4 => 'Apoya a un desarrollador independiente';
}
