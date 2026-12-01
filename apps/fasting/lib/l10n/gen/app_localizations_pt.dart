// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Window';

  @override
  String get navTimer => 'Timer';

  @override
  String get navHistory => 'Histórico';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get titleFasting => 'Você está em jejum';

  @override
  String get titleEating => 'Janela de alimentação';

  @override
  String get titleReady => 'Vamos jejuar?';

  @override
  String get changePlan => 'Mudar plano';

  @override
  String get elapsed => 'Decorrido';

  @override
  String get eatingWindow => 'Janela de alimentação';

  @override
  String get yourPlan => 'Seu plano';

  @override
  String get timeToFast => 'Hora do jejum';

  @override
  String get readyWhenYouAre => 'Comece quando quiser';

  @override
  String nextFastAt(String time) {
    return 'Próximo jejum às $time';
  }

  @override
  String percentOfGoal(String percent) {
    return '$percent da meta';
  }

  @override
  String get goalReached => 'Meta alcançada! 🎉';

  @override
  String get started => 'Início';

  @override
  String get goal => 'Meta';

  @override
  String get left => 'Faltam';

  @override
  String get extra => 'Extra';

  @override
  String get plan => 'Plano';

  @override
  String get eating => 'Comer';

  @override
  String get streak => 'Sequência';

  @override
  String get startFast => 'Começar jejum';

  @override
  String get endFast => 'Encerrar jejum';

  @override
  String get editStart => 'Editar horário de início';

  @override
  String fastStartedToast(String time) {
    return 'Jejum iniciado. Meta às $time';
  }

  @override
  String fastCompleteToast(String duration) {
    return 'Jejum concluído: $duration. Mandou bem! 🎉';
  }

  @override
  String fastEndedToast(String duration) {
    return 'Jejum encerrado após $duration';
  }

  @override
  String goalReachedToast(String goal) {
    return 'Você alcançou sua meta de $goal! 🎉';
  }

  @override
  String get endEarlyTitle => 'Encerrar o jejum antes?';

  @override
  String endEarlyBody(String elapsed, String goal) {
    return 'Você jejuou $elapsed da sua meta de $goal. Ele será salvo como não concluído.';
  }

  @override
  String get stagesTitle => 'Etapas do jejum';

  @override
  String stageRange(int from, int to) {
    return '$from–$to h';
  }

  @override
  String stageFrom(int from) {
    return '$from h+';
  }

  @override
  String get stageNow => 'Agora';

  @override
  String get stageDigestingTitle => 'Digestão';

  @override
  String get stageDigestingBody =>
      'Seu corpo ainda está cuidando da última refeição.';

  @override
  String get stageSettlingTitle => 'Adaptação';

  @override
  String get stageSettlingBody =>
      'A digestão desacelera. A fome pode vir em ondas; água, chá ou café puro podem ajudar.';

  @override
  String get stageFastingTitle => 'Jejum';

  @override
  String get stageFastingBody =>
      'Muitas pessoas sentem a fome diminuir por volta deste momento. Continue bebendo água.';

  @override
  String get stageDeepTitle => 'Jejum profundo';

  @override
  String get stageDeepBody =>
      'Você passou da marca clássica de 16 horas. Ouça seu corpo.';

  @override
  String get stageExtendedTitle => 'Jejum prolongado';

  @override
  String get stageExtendedBody =>
      'Jejuns longos não são para todos. Pare se não se sentir bem.';

  @override
  String get disclaimer =>
      'Apenas informativo, não é aconselhamento médico. Fale com um médico antes de jejuar se você estiver grávida ou amamentando, tiver diabetes ou outra condição de saúde, tomar medicamentos ou tiver histórico de transtornos alimentares.';

  @override
  String get choosePlan => 'Escolha seu plano';

  @override
  String get planGentle => 'Começo leve';

  @override
  String get planEasy => 'Fácil';

  @override
  String get planPopular => 'Mais popular';

  @override
  String get planIntermediate => 'Intermediário';

  @override
  String get planAdvanced => 'Avançado';

  @override
  String get planOmad => 'Uma refeição por dia';

  @override
  String get planCustom => 'Personalizado';

  @override
  String get planCustomDesc => 'Seus próprios horários';

  @override
  String get customPlanTitle => 'Plano personalizado';

  @override
  String get usePlan => 'Usar este plano';

  @override
  String planChangedToast(String plan) {
    return 'Plano alterado para $plan';
  }

  @override
  String fastHoursLabel(int hours) {
    return '$hours h de jejum';
  }

  @override
  String eatHoursLabel(int hours) {
    return '$hours h para comer';
  }

  @override
  String get editStartTitle => 'Editar horário de início';

  @override
  String get editFastTitle => 'Editar jejum';

  @override
  String get start => 'Início';

  @override
  String get end => 'Fim';

  @override
  String durationOfGoal(String duration, String goal) {
    return '$duration de $goal';
  }

  @override
  String get completed => 'Concluído';

  @override
  String get notCompleted => 'Não concluído';

  @override
  String get errorEndBeforeStart => 'O fim precisa ser depois do início.';

  @override
  String get errorFuture => 'Os horários não podem estar no futuro.';

  @override
  String get errorOverlap => 'Isso se sobrepõe a outro jejum.';

  @override
  String get deleteFast => 'Excluir jejum';

  @override
  String get discardFast => 'Descartar este jejum';

  @override
  String get deleteFastTitle => 'Excluir este jejum?';

  @override
  String get deleteFastBody => 'Ele será removido do seu histórico.';

  @override
  String get discardFastBody => 'O timer para e este jejum não é salvo.';

  @override
  String get fastDeleted => 'Jejum excluído';

  @override
  String get fastUpdated => 'Jejum atualizado';

  @override
  String get undo => 'Desfazer';

  @override
  String get historyTitle => 'Histórico';

  @override
  String get rangeWeek => '7 dias';

  @override
  String get rangeMonth => '30 dias';

  @override
  String get rangeQuarter => '90 dias';

  @override
  String get rangeAll => 'Tudo';

  @override
  String get statStreak => 'Sequência atual';

  @override
  String get statLongest => 'Jejum mais longo';

  @override
  String get statAverage => 'Jejum médio';

  @override
  String get statSuccess => 'Metas alcançadas';

  @override
  String get lastSevenDays => 'Últimos 7 dias';

  @override
  String get lastThirtyDays => 'Últimos 30 dias';

  @override
  String get fastsTitle => 'Seus jejuns';

  @override
  String get emptyHistoryTitle => 'Nenhum jejum ainda';

  @override
  String get emptyHistoryBody =>
      'Conclua seu primeiro jejum e ele aparecerá aqui.';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String hoursShort(int hours) {
    return '$hours h';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String durationHm(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String hoursValue(String hours) {
    return '$hours h';
  }

  @override
  String get fastingSection => 'Jejum';

  @override
  String get notifyComplete => 'Aviso de jejum concluído';

  @override
  String get notifyCompleteSub => 'Quando você alcançar sua meta';

  @override
  String get notifyHalfway => 'Incentivo no meio do caminho';

  @override
  String get notifyHalfwaySub => 'Um empurrãozinho no meio do jejum';

  @override
  String get notifyStart => 'Lembrete para jejuar';

  @override
  String get notifyStartSub => 'Quando sua janela de alimentação terminar';

  @override
  String get notifCompleteTitle => 'Jejum concluído 🎉';

  @override
  String notifCompleteBody(String goal) {
    return 'Você alcançou sua meta de $goal. Encerre o jejum quando quiser.';
  }

  @override
  String get notifHalfwayTitle => 'Metade do caminho 💪';

  @override
  String notifHalfwayBody(String done, String left) {
    return 'Já foram $done, faltam $left. Você consegue.';
  }

  @override
  String get notifStartTitle => 'Hora de começar seu jejum';

  @override
  String notifStartBody(String plan) {
    return 'Sua janela de alimentação $plan terminou. Toque para iniciar o timer.';
  }

  @override
  String get onboarding1Title => 'Jejum descomplicado';

  @override
  String get onboarding1Body =>
      'Comece um jejum com um toque e veja seu anel de progresso se encher.';

  @override
  String get onboarding2Title => 'Encontre sua janela';

  @override
  String get onboarding2Body =>
      '13:11, 16:8, 18:6 ou uma refeição por dia. Troque de plano quando quiser.';

  @override
  String get onboarding3Title => 'Lembretes gentis';

  @override
  String get onboarding3Body =>
      'Avisamos quando seu jejum for concluído. Seus dados ficam no seu aparelho.';

  @override
  String get paywallF1 => 'Todos os planos: 18:6, 20:4 e OMAD';

  @override
  String get paywallF2 => 'Horários de jejum personalizados';

  @override
  String get paywallF3 => 'Histórico e estatísticas completos';

  @override
  String get paywallF4 => 'Sem anúncios';

  @override
  String get reminderBlocked => 'As notificações deste app estão bloqueadas';

  @override
  String get reminderNeedsPermission =>
      'Os avisos de jejum precisam de notificações. Permita quando o celular perguntar.';

  @override
  String get notificationsOffTitle => 'Notificações desativadas';

  @override
  String notificationsOffAndroid(String app) {
    return 'Seu celular não vai perguntar de novo. Para receber os avisos de jejum, permita as notificações em Configurações › Apps › $app › Notificações.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Seu celular não vai perguntar de novo. Para receber os avisos de jejum, permita as notificações em Ajustes › $app › Notificações.';
  }

  @override
  String fastStartedNoAlerts(String time) {
    return 'Jejum iniciado. As notificações estão desativadas, então não haverá aviso às $time.';
  }
}
