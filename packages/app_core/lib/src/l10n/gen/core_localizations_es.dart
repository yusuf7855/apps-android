// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'core_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class CoreLocalizationsEs extends CoreLocalizations {
  CoreLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get commonContinue => 'Continuar';

  @override
  String get commonGetStarted => '¡Empecemos!';

  @override
  String get commonSkip => 'Omitir';

  @override
  String get commonClose => 'Cerrar';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonDelete => 'Eliminar';

  @override
  String get commonEdit => 'Editar';

  @override
  String get commonDone => 'Listo';

  @override
  String get commonOk => 'Aceptar';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get commonOpenSettings => 'Abrir ajustes';

  @override
  String get commonCopy => 'Copiar';

  @override
  String get commonShare => 'Compartir';

  @override
  String get commonToday => 'Hoy';

  @override
  String get commonYesterday => 'Ayer';

  @override
  String get commonSomethingWentWrong => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get commonNoConnection =>
      'Sin conexión. Revisa tu internet e inténtalo de nuevo.';

  @override
  String get premiumBadge => 'PRO';

  @override
  String get paywallTitle => 'Desbloquea Premium';

  @override
  String get paywallSubtitle =>
      'Todo ilimitado, sin anuncios y con todas las funciones.';

  @override
  String get paywallMostPopular => 'Más popular';

  @override
  String get paywallBestValue => 'Mejor precio';

  @override
  String paywallSavePercent(int percent) {
    return 'Ahorra un $percent%';
  }

  @override
  String get paywallWeekly => 'Semanal';

  @override
  String get paywallMonthly => 'Mensual';

  @override
  String get paywallAnnual => 'Anual';

  @override
  String get paywallLifetime => 'De por vida';

  @override
  String paywallPerWeek(String price) {
    return '$price / semana';
  }

  @override
  String get paywallOneTime => 'Pago único';

  @override
  String get paywallCta => 'Continuar';

  @override
  String get paywallCtaLifetime => 'Desbloquear para siempre';

  @override
  String get paywallRestore => 'Restaurar compras';

  @override
  String get paywallRestored =>
      'Compras restauradas. ¡Qué bueno verte de nuevo!';

  @override
  String get paywallNothingToRestore =>
      'No encontramos compras anteriores en esta cuenta.';

  @override
  String get paywallFailed => 'No se pudo completar la compra.';

  @override
  String get paywallPending => 'Tu compra está pendiente de aprobación.';

  @override
  String get paywallUnavailable =>
      'Las compras no están disponibles en este momento.';

  @override
  String get paywallDisclaimer =>
      'Las suscripciones se renuevan automáticamente salvo que las canceles al menos 24 horas antes de que termine el periodo. Puedes gestionarlas o cancelarlas cuando quieras en los ajustes de tu cuenta de la tienda.';

  @override
  String get paywallTerms => 'Términos de uso';

  @override
  String get paywallPrivacy => 'Política de privacidad';

  @override
  String get paywallPremiumActive => 'Premium está activo';

  @override
  String get paywallThanks => '¡Gracias! Ya tienes Premium desbloqueado.';

  @override
  String get paywallLoading => 'Cargando planes…';

  @override
  String get paywallDebugNote =>
      'Modo de prueba: no se hará ningún cobro real.';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsPremiumTitle => 'Hazte Premium';

  @override
  String get settingsPremiumSubtitle => 'Sin anuncios y con todo desbloqueado';

  @override
  String get settingsPremiumActiveSubtitle => '¡Gracias por apoyarnos!';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Oscuro';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageSystem => 'Idioma del sistema';

  @override
  String get settingsHaptics => 'Vibración háptica';

  @override
  String get settingsData => 'Datos';

  @override
  String get settingsBackup => 'Copia de seguridad';

  @override
  String get settingsBackupSubtitle =>
      'Pasa tus datos a un teléfono nuevo con un código';

  @override
  String get settingsSupport => 'Ayuda';

  @override
  String get settingsRate => 'Valorar la app';

  @override
  String get settingsShare => 'Recomendar a un amigo';

  @override
  String settingsShareText(String appName, String url) {
    return 'Uso $appName y me encanta. Pruébala: $url';
  }

  @override
  String get settingsFeedback => 'Enviar comentarios';

  @override
  String get settingsMoreApps => 'Más apps nuestras';

  @override
  String get settingsPrivacy => 'Privacidad';

  @override
  String get settingsAnalytics => 'Compartir datos de uso anónimos';

  @override
  String get settingsAnalyticsSubtitle =>
      'Nos ayuda a mejorar. Sin datos personales.';

  @override
  String get settingsPrivacyOptions => 'Privacidad de los anuncios';

  @override
  String get settingsRestore => 'Restaurar compras';

  @override
  String settingsVersion(String version) {
    return 'Versión $version';
  }

  @override
  String get settingsDebug => 'Desarrollador';

  @override
  String get settingsDebugPremium => 'Simular Premium';

  @override
  String get backupTitle => 'Copia de seguridad';

  @override
  String get backupIntro =>
      'Crea una copia de seguridad cifrada y obtén un código personal. Introdúcelo en cualquier teléfono para recuperar tus datos.';

  @override
  String get backupCreate => 'Crear copia';

  @override
  String get backupCreated => 'Copia creada';

  @override
  String get backupCodeHint =>
      'Guarda este código en un lugar seguro. Cualquiera que lo tenga puede restaurar esta copia, y no podemos recuperar un código perdido.';

  @override
  String get backupCopied => 'Código copiado';

  @override
  String get backupRestoreTitle => 'Restaurar con un código';

  @override
  String get backupRestoreHint => 'XXXX-XXXX-XXXX-XXXX';

  @override
  String get backupRestoreAction => 'Restaurar';

  @override
  String get backupRestoreConfirmTitle => '¿Reemplazar los datos actuales?';

  @override
  String get backupRestoreConfirmBody =>
      'Al restaurar, los datos de este dispositivo se sustituyen por los de la copia.';

  @override
  String get backupRestoreSuccess => 'Tus datos se han restaurado.';

  @override
  String get backupInvalidCode =>
      'Este código no es válido. Revísalo e inténtalo de nuevo.';

  @override
  String get backupNotFound => 'No hay ninguna copia asociada a este código.';

  @override
  String get backupUnavailable =>
      'Las copias de seguridad no están disponibles en esta versión.';

  @override
  String get updateTitle => 'Actualización necesaria';

  @override
  String get updateBody =>
      'Hay una nueva versión con mejoras importantes. Actualiza para continuar.';

  @override
  String get updateAction => 'Actualizar ahora';

  @override
  String get adsWatchToUnlock => 'Mira un anuncio corto para desbloquear';

  @override
  String get adsNotReady =>
      'No hay anuncios disponibles ahora. Inténtalo de nuevo en un momento.';

  @override
  String get adsRewardGranted => '¡Desbloqueado! Disfrútalo.';

  @override
  String get notificationsPermissionDenied =>
      'Las notificaciones están desactivadas. Puedes activarlas en los ajustes del sistema.';

  @override
  String get notificationsChannelName => 'Recordatorios';

  @override
  String get notificationsChannelDescription =>
      'Recordatorios diarios para que no pierdas tu racha.';
}
