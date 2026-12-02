// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Ñam Ñam';

  @override
  String get play => 'Jugar';

  @override
  String get worldMeadow => 'Pradera Soleada';

  @override
  String get worldClouds => 'Nubes de Azúcar';

  @override
  String get worldBeach => 'Playa Soleada';

  @override
  String levelN(int n) {
    return 'Nivel $n';
  }

  @override
  String starsOf(int count) {
    return '$count de 3 estrellas';
  }

  @override
  String totalStars(int count) {
    return '$count estrellas';
  }

  @override
  String get win3 => '¡Delicioso!';

  @override
  String get win2 => '¡Qué rico!';

  @override
  String get win1 => '¡Ñam!';

  @override
  String get oops => '¡Uy!';

  @override
  String get tryAgain => 'Probar otra vez';

  @override
  String get next => 'Siguiente';

  @override
  String get again => 'Otra vez';

  @override
  String get map => 'Mapa';

  @override
  String get back => 'Atrás';

  @override
  String get locked => 'Bloqueado';

  @override
  String get askGrownUp => 'Pregunta a un adulto';

  @override
  String get parentsTitle => 'Para padres';

  @override
  String get gateTitle => 'Pregunta a un adulto';

  @override
  String gateBody(String numbers) {
    return 'Escribe estos números: $numbers';
  }

  @override
  String get num0 => 'cero';

  @override
  String get num1 => 'uno';

  @override
  String get num2 => 'dos';

  @override
  String get num3 => 'tres';

  @override
  String get num4 => 'cuatro';

  @override
  String get num5 => 'cinco';

  @override
  String get num6 => 'seis';

  @override
  String get num7 => 'siete';

  @override
  String get num8 => 'ocho';

  @override
  String get num9 => 'nueve';

  @override
  String get unlockTitle => 'Desbloquear todos los mundos';

  @override
  String get unlockBody =>
      'Nubes de Azúcar y Playa Soleada: 24 niveles más con globos, balancines, nubes sopladoras y pompas de jabón. Pago único: sin suscripción ni anuncios.';

  @override
  String unlockCta(String price) {
    return 'Desbloquear por $price';
  }

  @override
  String get unlocked => 'Todos los mundos están desbloqueados. ¡Gracias!';

  @override
  String get restore => 'Restaurar compra';

  @override
  String get sound => 'Efectos de sonido';

  @override
  String get language => 'Idioma';

  @override
  String get systemLanguage => 'Idioma del teléfono';

  @override
  String get backup => 'Pasar el progreso a un teléfono nuevo';

  @override
  String get privacy => 'Política de privacidad';

  @override
  String get terms => 'Condiciones de uso';

  @override
  String get noAdsNote =>
      'Sin anuncios. Sin rastreo. Sin cuentas. Hecho con cariño para los peques.';

  @override
  String get credits => 'Créditos';

  @override
  String get creditsBody =>
      'Arte 3D: Microsoft Fluent Emoji (licencia MIT). Tipografía: Baloo 2 (SIL Open Font License). Los amigos, los paisajes, los sonidos y la física se hicieron para este juego.';

  @override
  String get aboutGame =>
      'Un tranquilo puzle de física para 4 a 8 años: corta lianas, revienta globos y pompas, quita tablas y sopla nubes para que el bocado llegue a un amigo hambriento. Sin tiempo ni vidas: cada intento vale.';
}
