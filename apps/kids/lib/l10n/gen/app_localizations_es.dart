// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Poffy';

  @override
  String get hubGreeting => '¡Vamos a jugar!';

  @override
  String get gameMemory => 'Memoria';

  @override
  String get gameMemorySub => 'Encuentra las parejas';

  @override
  String get gameBalloons => 'Explota globos';

  @override
  String get gameBalloonsSub => 'Aprende los colores';

  @override
  String get gameFeed => 'Alimenta a los animales';

  @override
  String get gameFeedSub => '¿Quién come qué?';

  @override
  String level(int n) {
    return 'Nivel $n';
  }

  @override
  String get great => '¡Muy bien!';

  @override
  String get amazing => '¡Increíble!';

  @override
  String get wellDone => '¡Bien hecho!';

  @override
  String get playAgain => 'Otra vez';

  @override
  String get next => 'Siguiente';

  @override
  String get home => 'Inicio';

  @override
  String popColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'red': '¡Revienta los globos rojos!',
      'blue': '¡Revienta los globos azules!',
      'yellow': '¡Revienta los globos amarillos!',
      'green': '¡Revienta los globos verdes!',
      'purple': '¡Revienta los globos morados!',
      'orange': '¡Revienta los globos naranjas!',
      'pink': '¡Revienta los globos rosas!',
      'other': '¡Revienta los globos!',
    });
    return '$_temp0';
  }

  @override
  String thisIsColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'red': '¡Este es rojo!',
      'blue': '¡Este es azul!',
      'yellow': '¡Este es amarillo!',
      'green': '¡Este es verde!',
      'purple': '¡Este es morado!',
      'orange': '¡Este es naranja!',
      'pink': '¡Este es rosa!',
      'other': '¡Mira este color!',
    });
    return '$_temp0';
  }

  @override
  String feedPrompt(String animal) {
    String _temp0 = intl.Intl.selectLogic(animal, {
      'rabbit': '¿Qué come el conejo?',
      'dog': '¿Qué come el perro?',
      'monkey': '¿Qué come el mono?',
      'cat': '¿Qué come el gato?',
      'bear': '¿Qué come el oso?',
      'panda': '¿Qué come el panda?',
      'mouse': '¿Qué come el ratón?',
      'chick': '¿Qué come el pollito?',
      'horse': '¿Qué come el caballo?',
      'elephant': '¿Qué come el elefante?',
      'squirrel': '¿Qué come la ardilla?',
      'cow': '¿Qué come la vaca?',
      'other': '¿Qué come?',
    });
    return '$_temp0';
  }

  @override
  String get yum => '¡Qué rico!';

  @override
  String get notThat => 'Mmm, ese no.';

  @override
  String get parentsTitle => 'Para padres';

  @override
  String get gateTitle => 'Pídele ayuda a un adulto';

  @override
  String gateBody(String numbers) {
    return 'Escribe estos números: $numbers';
  }

  @override
  String get unlockTitle => 'Desbloquea todos los juegos';

  @override
  String get unlockBody =>
      'Todos los niveles, todos los animales y todos los colores. Pago único: sin suscripción ni anuncios.';

  @override
  String unlockCta(String price) {
    return 'Desbloquear por $price';
  }

  @override
  String get unlocked => 'Todo está desbloqueado. ¡Gracias!';

  @override
  String get restore => 'Restaurar compra';

  @override
  String get sound => 'Efectos de sonido';

  @override
  String get voice => 'Voz';

  @override
  String get language => 'Idioma';

  @override
  String get privacy => 'Política de privacidad';

  @override
  String get noAdsNote =>
      'Sin anuncios. Sin recopilación de datos. Hecho con cariño para los peques.';

  @override
  String get locked => 'Pide a un adulto que desbloquee más';

  @override
  String get moreSoon =>
      'Los adultos desbloquean nuevos niveles en la zona de padres.';

  @override
  String get animal_lion => 'León';

  @override
  String get animal_cat => 'Gato';

  @override
  String get animal_dog => 'Perro';

  @override
  String get animal_rabbit => 'Conejo';

  @override
  String get animal_bear => 'Oso';

  @override
  String get animal_panda => 'Panda';

  @override
  String get animal_monkey => 'Mono';

  @override
  String get animal_frog => 'Rana';

  @override
  String get animal_cow => 'Vaca';

  @override
  String get animal_fox => 'Zorro';

  @override
  String get animal_tiger => 'Tigre';

  @override
  String get animal_koala => 'Koala';

  @override
  String get animal_chick => 'Pollito';

  @override
  String get animal_penguin => 'Pingüino';

  @override
  String get animal_elephant => 'Elefante';

  @override
  String get animal_unicorn => 'Unicornio';

  @override
  String get animal_owl => 'Búho';

  @override
  String get animal_hamster => 'Hámster';

  @override
  String get animal_mouse => 'Ratón';

  @override
  String get animal_horse => 'Caballo';

  @override
  String get animal_giraffe => 'Jirafa';

  @override
  String get animal_zebra => 'Cebra';

  @override
  String get animal_turtle => 'Tortuga';

  @override
  String get animal_octopus => 'Pulpo';

  @override
  String get animal_whale => 'Ballena';

  @override
  String get animal_bee => 'Abeja';

  @override
  String get animal_butterfly => 'Mariposa';

  @override
  String get animal_ladybug => 'Mariquita';

  @override
  String get animal_squirrel => 'Ardilla';

  @override
  String get color_red => 'rojo';

  @override
  String get color_blue => 'azul';

  @override
  String get color_yellow => 'amarillo';

  @override
  String get color_green => 'verde';

  @override
  String get color_purple => 'morado';

  @override
  String get color_orange => 'naranja';

  @override
  String get color_pink => 'rosa';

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
  String get gameCount => 'A contar';

  @override
  String get gameCountSub => 'Aprende los números';

  @override
  String countPrompt(String item) {
    String _temp0 = intl.Intl.selectLogic(item, {
      'apple': '¿Cuántas manzanas hay?',
      'strawberry': '¿Cuántas fresas hay?',
      'cookie': '¿Cuántas galletas hay?',
      'fish': '¿Cuántos peces hay?',
      'chick': '¿Cuántos pollitos hay?',
      'ladybug': '¿Cuántas mariquitas hay?',
      'blossom': '¿Cuántas flores hay?',
      'star': '¿Cuántas estrellas hay?',
      'balloon': '¿Cuántos globos hay?',
      'other': '¿Cuántos hay?',
    });
    return '$_temp0';
  }

  @override
  String get countAgain => '¡Contemos otra vez!';

  @override
  String get countHint => 'Tócalos para contar';

  @override
  String get num10 => 'diez';

  @override
  String get item_apple => 'manzanas';

  @override
  String get item_strawberry => 'fresas';

  @override
  String get item_cookie => 'galletas';

  @override
  String get item_fish => 'peces';

  @override
  String get item_chick => 'pollitos';

  @override
  String get item_ladybug => 'mariquitas';

  @override
  String get item_blossom => 'flores';

  @override
  String get item_star => 'estrellas';

  @override
  String get item_balloon => 'globos';
}
