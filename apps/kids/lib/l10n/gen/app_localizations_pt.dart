// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Poffy';

  @override
  String get hubGreeting => 'Vamos brincar!';

  @override
  String get gameMemory => 'Memória';

  @override
  String get gameMemorySub => 'Encontre os pares';

  @override
  String get gameBalloons => 'Estoura balões';

  @override
  String get gameBalloonsSub => 'Aprenda as cores';

  @override
  String get gameFeed => 'Alimente os animais';

  @override
  String get gameFeedSub => 'Quem come o quê?';

  @override
  String level(int n) {
    return 'Nível $n';
  }

  @override
  String get great => 'Muito bem!';

  @override
  String get amazing => 'Incrível!';

  @override
  String get wellDone => 'Mandou bem!';

  @override
  String get playAgain => 'De novo';

  @override
  String get next => 'Próximo';

  @override
  String get home => 'Início';

  @override
  String popColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'red': 'Estoure os balões vermelhos!',
      'blue': 'Estoure os balões azuis!',
      'yellow': 'Estoure os balões amarelos!',
      'green': 'Estoure os balões verdes!',
      'purple': 'Estoure os balões roxos!',
      'orange': 'Estoure os balões laranja!',
      'pink': 'Estoure os balões cor-de-rosa!',
      'other': 'Estoure os balões!',
    });
    return '$_temp0';
  }

  @override
  String thisIsColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'red': 'Este é vermelho!',
      'blue': 'Este é azul!',
      'yellow': 'Este é amarelo!',
      'green': 'Este é verde!',
      'purple': 'Este é roxo!',
      'orange': 'Este é laranja!',
      'pink': 'Este é cor-de-rosa!',
      'other': 'Olha essa cor!',
    });
    return '$_temp0';
  }

  @override
  String feedPrompt(String animal) {
    String _temp0 = intl.Intl.selectLogic(animal, {
      'rabbit': 'O que o coelho come?',
      'dog': 'O que o cachorro come?',
      'monkey': 'O que o macaco come?',
      'cat': 'O que o gato come?',
      'bear': 'O que o urso come?',
      'panda': 'O que o panda come?',
      'mouse': 'O que o rato come?',
      'chick': 'O que o pintinho come?',
      'horse': 'O que o cavalo come?',
      'elephant': 'O que o elefante come?',
      'squirrel': 'O que o esquilo come?',
      'cow': 'O que a vaca come?',
      'other': 'O que ele come?',
    });
    return '$_temp0';
  }

  @override
  String get yum => 'Que delícia!';

  @override
  String get notThat => 'Hmm, esse não!';

  @override
  String get parentsTitle => 'Para os pais';

  @override
  String get gateTitle => 'Peça a um adulto';

  @override
  String gateBody(String numbers) {
    return 'Digite estes números: $numbers';
  }

  @override
  String get unlockTitle => 'Desbloqueie todos os jogos';

  @override
  String get unlockBody =>
      'Todos os níveis, todos os animais e todas as cores. Compra única: sem assinatura, sem anúncios.';

  @override
  String unlockCta(String price) {
    return 'Desbloquear por $price';
  }

  @override
  String get unlocked => 'Tudo desbloqueado. Obrigado!';

  @override
  String get restore => 'Restaurar compra';

  @override
  String get sound => 'Efeitos sonoros';

  @override
  String get voice => 'Narração';

  @override
  String get language => 'Idioma';

  @override
  String get privacy => 'Política de privacidade';

  @override
  String get noAdsNote =>
      'Sem anúncios. Sem coleta de dados. Feito com carinho para os pequenos.';

  @override
  String get locked => 'Peça a um adulto para desbloquear mais';

  @override
  String get moreSoon =>
      'Os adultos desbloqueiam novos níveis na área dos pais.';

  @override
  String get animal_lion => 'Leão';

  @override
  String get animal_cat => 'Gato';

  @override
  String get animal_dog => 'Cachorro';

  @override
  String get animal_rabbit => 'Coelho';

  @override
  String get animal_bear => 'Urso';

  @override
  String get animal_panda => 'Panda';

  @override
  String get animal_monkey => 'Macaco';

  @override
  String get animal_frog => 'Sapo';

  @override
  String get animal_cow => 'Vaca';

  @override
  String get animal_fox => 'Raposa';

  @override
  String get animal_tiger => 'Tigre';

  @override
  String get animal_koala => 'Coala';

  @override
  String get animal_chick => 'Pintinho';

  @override
  String get animal_penguin => 'Pinguim';

  @override
  String get animal_elephant => 'Elefante';

  @override
  String get animal_unicorn => 'Unicórnio';

  @override
  String get animal_owl => 'Coruja';

  @override
  String get animal_hamster => 'Hamster';

  @override
  String get animal_mouse => 'Rato';

  @override
  String get animal_horse => 'Cavalo';

  @override
  String get animal_giraffe => 'Girafa';

  @override
  String get animal_zebra => 'Zebra';

  @override
  String get animal_turtle => 'Tartaruga';

  @override
  String get animal_octopus => 'Polvo';

  @override
  String get animal_whale => 'Baleia';

  @override
  String get animal_bee => 'Abelha';

  @override
  String get animal_butterfly => 'Borboleta';

  @override
  String get animal_ladybug => 'Joaninha';

  @override
  String get animal_squirrel => 'Esquilo';

  @override
  String get color_red => 'vermelho';

  @override
  String get color_blue => 'azul';

  @override
  String get color_yellow => 'amarelo';

  @override
  String get color_green => 'verde';

  @override
  String get color_purple => 'roxo';

  @override
  String get color_orange => 'laranja';

  @override
  String get color_pink => 'cor-de-rosa';

  @override
  String get num0 => 'zero';

  @override
  String get num1 => 'um';

  @override
  String get num2 => 'dois';

  @override
  String get num3 => 'três';

  @override
  String get num4 => 'quatro';

  @override
  String get num5 => 'cinco';

  @override
  String get num6 => 'seis';

  @override
  String get num7 => 'sete';

  @override
  String get num8 => 'oito';

  @override
  String get num9 => 'nove';

  @override
  String get gameCount => 'Vamos contar';

  @override
  String get gameCountSub => 'Aprenda os números';

  @override
  String countPrompt(String item) {
    String _temp0 = intl.Intl.selectLogic(item, {
      'apple': 'Quantas maçãs você vê?',
      'strawberry': 'Quantos morangos você vê?',
      'cookie': 'Quantos biscoitos você vê?',
      'fish': 'Quantos peixes você vê?',
      'chick': 'Quantos pintinhos você vê?',
      'ladybug': 'Quantas joaninhas você vê?',
      'blossom': 'Quantas flores você vê?',
      'star': 'Quantas estrelas você vê?',
      'balloon': 'Quantos balões você vê?',
      'other': 'Quantos você vê?',
    });
    return '$_temp0';
  }

  @override
  String get countAgain => 'Vamos contar de novo!';

  @override
  String get countHint => 'Toque neles para contar';

  @override
  String get num10 => 'dez';

  @override
  String get item_apple => 'maçãs';

  @override
  String get item_strawberry => 'morangos';

  @override
  String get item_cookie => 'biscoitos';

  @override
  String get item_fish => 'peixes';

  @override
  String get item_chick => 'pintinhos';

  @override
  String get item_ladybug => 'joaninhas';

  @override
  String get item_blossom => 'flores';

  @override
  String get item_star => 'estrelas';

  @override
  String get item_balloon => 'balões';
}
