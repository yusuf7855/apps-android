// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Drop';

  @override
  String get navToday => 'Hoje';

  @override
  String get navHistory => 'Histórico';

  @override
  String get navSettings => 'Configurações';

  @override
  String get headline => 'Hidrate-se';

  @override
  String ofGoal(String goal) {
    return 'de $goal';
  }

  @override
  String remaining(String amount) {
    return 'Faltam $amount';
  }

  @override
  String get goalReached => 'Meta batida! 🎉';

  @override
  String get goalReachedToast => 'Meta diária batida! Seu corpo agradece 💧';

  @override
  String get quickAdd => 'Adicionar rápido';

  @override
  String get custom => 'Personalizar';

  @override
  String get todayLog => 'Registro de hoje';

  @override
  String get emptyLog =>
      'Nada registrado hoje ainda. Comece com um copo de água!';

  @override
  String get entryDeleted => 'Registro excluído';

  @override
  String get undo => 'Desfazer';

  @override
  String addAmount(String amount) {
    return 'Adicionar $amount';
  }

  @override
  String get drink => 'Bebida';

  @override
  String get drinkWater => 'Água';

  @override
  String get drinkTea => 'Chá';

  @override
  String get drinkCoffee => 'Café';

  @override
  String get drinkJuice => 'Suco';

  @override
  String get drinkMilk => 'Leite';

  @override
  String get drinkSparkling => 'Água com gás';

  @override
  String get lockedDrink => 'Bebida Premium';

  @override
  String get unlockDrinks => 'Veja um anúncio: todas as bebidas por 24 h';

  @override
  String get drinksUnlocked => 'Todas as bebidas liberadas por 24 horas!';

  @override
  String get cupSizeTitle => 'Tamanho do copo';

  @override
  String get cupSizeHint =>
      'Escolha quanto este botão de adição rápida registra.';

  @override
  String get cupSizesReset => 'Restaurar tamanhos padrão';

  @override
  String get editEntry => 'Editar registro';

  @override
  String get entryTime => 'Horário';

  @override
  String get entryUpdated => 'Registro atualizado';

  @override
  String get historyTitle => 'Histórico';

  @override
  String get lastSevenDays => 'Últimos 7 dias';

  @override
  String get average => 'Média diária';

  @override
  String get goalDays => 'Dias com meta (30 d)';

  @override
  String get streak => 'Sequência de metas';

  @override
  String get bestDay => 'Melhor dia';

  @override
  String get trendTitle => 'Tendência de 30 dias';

  @override
  String get unlockStats => 'Desbloqueie o histórico completo com o Premium';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
      zero: '0 dias',
    );
    return '$_temp0';
  }

  @override
  String get hydrationSection => 'Hidratação';

  @override
  String get dailyGoal => 'Meta diária';

  @override
  String get unit => 'Unidade';

  @override
  String get reminders => 'Lembretes';

  @override
  String remindersSub(int hours, String start, String end) {
    return 'A cada $hours h, $start–$end';
  }

  @override
  String get interval => 'Intervalo';

  @override
  String everyHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A cada $count horas',
      one: 'A cada hora',
    );
    return '$_temp0';
  }

  @override
  String get startTime => 'Início';

  @override
  String get endTime => 'Fim';

  @override
  String get goalCalcTitle => 'Personalize sua meta';

  @override
  String get goalCalcBody =>
      'Informe seu peso e sugerimos uma meta diária saudável.';

  @override
  String get weight => 'Peso';

  @override
  String get active => 'Faço exercícios regularmente';

  @override
  String suggested(String amount) {
    return 'Sugestão: $amount';
  }

  @override
  String get useGoal => 'Usar esta meta';

  @override
  String get setGoal => 'Definir meta';

  @override
  String get reminderTitle => 'Drop 💧';

  @override
  String get reminder1 => 'Hora de um copo de água.';

  @override
  String get reminder2 => 'Seu corpo agradece. Tome uns goles!';

  @override
  String get reminder3 => 'Mais foco: a água ajuda você a se concentrar.';

  @override
  String reminderRemaining(String amount) {
    return 'Faltam $amount para a meta de hoje.';
  }

  @override
  String get onboarding1Title => 'Beba mais, sinta-se melhor';

  @override
  String get onboarding1Body =>
      'Se hidratar melhora sua energia, seu foco e seu humor. O Drop deixa tudo mais fácil.';

  @override
  String get onboarding2Title => 'Registre com um toque';

  @override
  String get onboarding2Body =>
      'Adicione seu copo ou garrafa de sempre e veja a onda subir.';

  @override
  String get onboarding3Title => 'Lembretes gentis';

  @override
  String get onboarding3Body =>
      'Receba um toque amigável ao longo do dia — nunca depois de bater a meta.';

  @override
  String get paywallF1 => 'Todos os tipos de bebida';

  @override
  String get paywallF2 => 'Sem anúncios';

  @override
  String get paywallF3 => 'Histórico completo e tendências';

  @override
  String get paywallF4 => 'Apoie um desenvolvedor independente';

  @override
  String get quickAddHint => 'Toque e segure um copo para mudar o tamanho';

  @override
  String get paywallF5 => 'Seus próprios tamanhos de copo';

  @override
  String get reminderBlocked => 'As notificações deste app estão bloqueadas';

  @override
  String get reminderNeedsPermission =>
      'Os lembretes precisam de notificações. Permita quando o celular perguntar.';

  @override
  String get notificationsOffTitle => 'Notificações desativadas';

  @override
  String notificationsOffAndroid(String app) {
    return 'Seu celular não vai perguntar de novo. Para receber lembretes, permita as notificações em Configurações › Apps › $app › Notificações.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Seu celular não vai perguntar de novo. Para receber lembretes, permita as notificações em Ajustes › $app › Notificações.';
  }

  @override
  String get reminderWindowInvalid => 'O início precisa ser antes do fim.';

  @override
  String get entryTimeFuture => 'Esse horário ainda não chegou.';
}
