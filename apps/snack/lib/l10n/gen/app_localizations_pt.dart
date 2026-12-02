// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Nham Nham';

  @override
  String get play => 'Jogar';

  @override
  String get worldMeadow => 'Campo Ensolarado';

  @override
  String get worldClouds => 'Nuvens de Açúcar';

  @override
  String get worldBeach => 'Praia Ensolarada';

  @override
  String levelN(int n) {
    return 'Nível $n';
  }

  @override
  String starsOf(int count) {
    return '$count de 3 estrelas';
  }

  @override
  String totalStars(int count) {
    return '$count estrelas';
  }

  @override
  String get win3 => 'Delicioso!';

  @override
  String get win2 => 'Que gostoso!';

  @override
  String get win1 => 'Nham!';

  @override
  String get oops => 'Opa!';

  @override
  String get tryAgain => 'Tentar de novo';

  @override
  String get next => 'Próximo';

  @override
  String get again => 'De novo';

  @override
  String get map => 'Mapa';

  @override
  String get back => 'Voltar';

  @override
  String get locked => 'Bloqueado';

  @override
  String get askGrownUp => 'Peça ajuda a um adulto';

  @override
  String get parentsTitle => 'Para os pais';

  @override
  String get gateTitle => 'Peça ajuda a um adulto';

  @override
  String gateBody(String numbers) {
    return 'Digite estes números: $numbers';
  }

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
  String get unlockTitle => 'Desbloquear todos os mundos';

  @override
  String get unlockBody =>
      'Nuvens de Açúcar e Praia Ensolarada: mais 24 níveis com balões, gangorras, nuvens que sopram e bolhas de sabão. Compra única: sem assinatura, sem anúncios.';

  @override
  String unlockCta(String price) {
    return 'Desbloquear por $price';
  }

  @override
  String get unlocked => 'Todos os mundos estão desbloqueados. Obrigado!';

  @override
  String get restore => 'Restaurar compra';

  @override
  String get sound => 'Efeitos sonoros';

  @override
  String get language => 'Idioma';

  @override
  String get systemLanguage => 'Idioma do telefone';

  @override
  String get backup => 'Levar o progresso para um telefone novo';

  @override
  String get privacy => 'Política de privacidade';

  @override
  String get terms => 'Termos de uso';

  @override
  String get noAdsNote =>
      'Sem anúncios. Sem rastreamento. Sem contas. Feito com carinho para os pequenos.';

  @override
  String get credits => 'Créditos';

  @override
  String get creditsBody =>
      'Arte 3D: Microsoft Fluent Emoji (licença MIT). Fonte: Baloo 2 (SIL Open Font License). Os amigos, os cenários, os sons e a física foram feitos para este jogo.';

  @override
  String get aboutGame =>
      'Um quebra-cabeça de física tranquilo para 4 a 8 anos: corte cipós, estoure balões e bolhas, tire tábuas e faça as nuvens soprarem para o lanche chegar a um amigo com fome. Sem tempo, sem vidas: toda tentativa vale.';
}
