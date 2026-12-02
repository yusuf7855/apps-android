// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Tempo';

  @override
  String get navTimer => 'Foco';

  @override
  String get navHistory => 'Histórico';

  @override
  String get navStats => 'Dados';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get phaseFocus => 'Foco';

  @override
  String get phaseShortBreak => 'Pausa curta';

  @override
  String get phaseLongBreak => 'Pausa longa';

  @override
  String get titleReady => 'Bora focar?';

  @override
  String get titleFocusing => 'Foco total';

  @override
  String get titleOnBreak => 'Hora da pausa';

  @override
  String get titleBreakNext => 'Hora de uma pausa';

  @override
  String get titlePaused => 'Pausado';

  @override
  String get startFocus => 'Começar a focar';

  @override
  String get startBreak => 'Começar a pausa';

  @override
  String get pause => 'Pausar';

  @override
  String get resume => 'Continuar';

  @override
  String get skip => 'Pular';

  @override
  String get stop => 'Encerrar';

  @override
  String get skipBreak => 'Pular a pausa';

  @override
  String get pausedLabel => 'Pausado';

  @override
  String endsAt(String time) {
    return 'Termina às $time';
  }

  @override
  String sessionOfSet(int number, int total) {
    return 'Sessão $number de $total';
  }

  @override
  String setProgress(int done, int total) {
    return '$done de $total feitas';
  }

  @override
  String get setDone => 'Ciclo completo 🎉';

  @override
  String get shortBreakHint => 'Levante, alongue-se, olhe pela janela.';

  @override
  String get longBreakHint =>
      'Ciclo completo. Descanse de verdade, você merece.';

  @override
  String get stopTitle => 'Encerrar esta sessão?';

  @override
  String get skipTitle => 'Ir para a pausa?';

  @override
  String endEarlyBody(String time) {
    return 'Seus $time de foco serão salvos como sessão interrompida.';
  }

  @override
  String get endEarlyNothingBody =>
      'Ainda não deu um minuto, então nada será salvo.';

  @override
  String savedPartial(String time) {
    return '$time de foco salvos';
  }

  @override
  String get focusDoneToast => 'Sessão concluída ✓ Hora de uma pausa.';

  @override
  String focusDoneBreakToast(int minutes) {
    return 'Sessão concluída ✓ Sua pausa de $minutes minutos começou.';
  }

  @override
  String get breakOverToast => 'A pausa acabou. Vamos para a próxima?';

  @override
  String get backToFocusToast => 'De volta ao foco 💪';

  @override
  String get goalReachedToast => 'Meta do dia batida! 🎉';

  @override
  String get awayTitle => 'Enquanto você estava fora';

  @override
  String awayFocusDone(String time, String length) {
    return 'Sessão concluída às $time ($length)';
  }

  @override
  String awayBreakDone(String phase, String time) {
    return '$phase terminou às $time';
  }

  @override
  String get today => 'Hoje';

  @override
  String get yesterday => 'Ontem';

  @override
  String goalProgress(int done, int goal) {
    String _temp0 = intl.Intl.pluralLogic(
      goal,
      locale: localeName,
      other: '$done de $goal sessões',
      one: '$done de 1 sessão',
    );
    return '$_temp0';
  }

  @override
  String toGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count para a meta',
      one: 'Falta 1 para a meta',
    );
    return '$_temp0';
  }

  @override
  String get goalReachedLine => 'Meta do dia batida 🎉';

  @override
  String get focused => 'de foco';

  @override
  String focusedTime(String time) {
    return '$time de foco';
  }

  @override
  String get streakTooltip => 'Dias seguidos batendo a meta';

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
  String sessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessões',
      one: '1 sessão',
      zero: 'Nenhuma sessão',
    );
    return '$_temp0';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String hoursShort(int hours) {
    return '$hours h';
  }

  @override
  String durationHm(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get whatAreYouWorkingOn => 'No que você está trabalhando?';

  @override
  String get noLabel => 'Sem etiqueta';

  @override
  String get addLabel => 'Adicionar etiqueta';

  @override
  String get labelWork => 'Trabalho';

  @override
  String get labelStudy => 'Estudo';

  @override
  String get labelReading => 'Leitura';

  @override
  String get labelWriting => 'Escrita';

  @override
  String get labelCode => 'Código';

  @override
  String get labelCreative => 'Criativo';

  @override
  String get newLabel => 'Nova';

  @override
  String get newLabelTitle => 'Nova etiqueta';

  @override
  String get labelNameHint => 'ex.: TCC, Inglês, Violão';

  @override
  String get createLabel => 'Criar etiqueta';

  @override
  String labelCreated(String name) {
    return 'Etiqueta “$name” adicionada';
  }

  @override
  String get manageLabels => 'Etiquetas';

  @override
  String labelsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Prontas + $count suas',
      one: 'Prontas + 1 sua',
      zero: 'Etiquetas prontas, crie as suas',
    );
    return '$_temp0';
  }

  @override
  String get yourLabels => 'Suas etiquetas';

  @override
  String get builtInLabels => 'Prontas';

  @override
  String get noCustomLabels => 'Você ainda não adicionou nenhuma.';

  @override
  String freeLabelsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mais $count etiquetas próprias grátis',
      one: 'Mais 1 etiqueta própria grátis',
      zero: 'Acabaram as etiquetas próprias grátis. Ilimitadas no Premium.',
    );
    return '$_temp0';
  }

  @override
  String deleteLabelTitle(String name) {
    return 'Excluir “$name”?';
  }

  @override
  String get deleteLabelBody =>
      'As sessões mantêm o tempo e aparecem sem etiqueta.';

  @override
  String get labelDeleted => 'Etiqueta excluída';

  @override
  String get undo => 'Desfazer';

  @override
  String get historyTitle => 'Histórico';

  @override
  String get addSession => 'Adicionar sessão';

  @override
  String get emptyHistoryTitle => 'Nenhuma sessão ainda';

  @override
  String get emptyHistoryBody =>
      'As sessões de foco concluídas aparecem aqui. Focou longe do celular? Adicione à mão.';

  @override
  String get partial => 'Interrompida';

  @override
  String get manualTag => 'Adicionada';

  @override
  String get editSessionTitle => 'Editar sessão';

  @override
  String get newSessionTitle => 'Adicionar sessão';

  @override
  String get newSessionHint => 'Focou longe do celular? Registre aqui.';

  @override
  String get startedAt => 'Começou às';

  @override
  String get lengthLabel => 'Duração';

  @override
  String get less => 'Menos';

  @override
  String get more => 'Mais';

  @override
  String get previousDay => 'Dia anterior';

  @override
  String get nextDay => 'Próximo dia';

  @override
  String get sessionUpdated => 'Sessão atualizada';

  @override
  String get sessionAdded => 'Sessão adicionada';

  @override
  String get sessionDeleted => 'Sessão excluída';

  @override
  String get deleteSession => 'Excluir sessão';

  @override
  String get deleteSessionTitle => 'Excluir esta sessão?';

  @override
  String get deleteSessionBody =>
      'O tempo de foco dela sai das suas estatísticas.';

  @override
  String get errorFuture => 'Isso está no futuro.';

  @override
  String errorTooShort(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Uma sessão tem pelo menos $minutes minutos.',
      one: 'Uma sessão tem pelo menos 1 minuto.',
    );
    return '$_temp0';
  }

  @override
  String errorTooLong(int hours) {
    return 'Uma sessão tem no máximo $hours horas.';
  }

  @override
  String get errorOverlap => 'Ela se sobrepõe a outra sessão.';

  @override
  String get statsTitle => 'Estatísticas';

  @override
  String get rangeWeek => '7 dias';

  @override
  String get rangeMonth => '30 dias';

  @override
  String get rangeQuarter => '90 dias';

  @override
  String get statToday => 'Foco hoje';

  @override
  String get statTodaySessions => 'Sessões hoje';

  @override
  String get statStreak => 'Sequência de metas';

  @override
  String get statGoalDays => 'Dias com meta';

  @override
  String get statTotal => 'Foco total';

  @override
  String get statAverage => 'Média diária';

  @override
  String get chartSessions => 'Sessões por dia';

  @override
  String chartLegend(int goal) {
    return 'Linha tracejada: sua meta de $goal por dia';
  }

  @override
  String chartLegendWeekly(int goal) {
    return 'Médias semanais · linha tracejada: sua meta de $goal por dia';
  }

  @override
  String get byLabelTitle => 'Foco por etiqueta';

  @override
  String get byLabelEmpty => 'Ainda sem foco neste período.';

  @override
  String get bestHoursTitle => 'Seus melhores horários';

  @override
  String bestHoursLine(String from, String to) {
    return 'Você foca mais entre $from e $to.';
  }

  @override
  String get bestHoursEmpty =>
      'Conclua algumas sessões para ver seus melhores horários.';

  @override
  String get bestHoursLockedTitle => 'Descubra seus melhores horários';

  @override
  String get bestHoursLockedBody =>
      'Veja em que horas do dia você mais foca, nos últimos 90 dias.';

  @override
  String get unlock => 'Desbloquear';

  @override
  String get emptyStatsTitle => 'Ainda sem estatísticas';

  @override
  String get emptyStatsBody =>
      'Conclua sua primeira sessão de foco para ver sua semana.';

  @override
  String get timerSection => 'Timer';

  @override
  String get durations => 'Duração das sessões';

  @override
  String get durationsSub => 'Foco · pausa curta · pausa longa (min)';

  @override
  String longBreakNote(int count) {
    return 'A cada $count sessões de foco vem uma pausa longa.';
  }

  @override
  String get resetDurations => 'Voltar para 25 / 5 / 15';

  @override
  String get dailyGoal => 'Meta do dia';

  @override
  String get dailyGoalSub => 'Sessões de foco por dia';

  @override
  String get goalHint =>
      'Quatro sessões são uma ótima manhã de trabalho focado.';

  @override
  String goalAbout(String time) {
    return 'Cerca de $time de foco';
  }

  @override
  String get autoStartBreaks => 'Começar pausas sozinhas';

  @override
  String get autoStartBreaksSub =>
      'A pausa começa assim que uma sessão termina.';

  @override
  String get autoStartFocus => 'Começar o foco sozinho';

  @override
  String get autoStartFocusSub =>
      'A próxima sessão começa no fim da pausa, com o app aberto.';

  @override
  String get alerts => 'Avisos de sessão';

  @override
  String get alertsSub =>
      'Uma notificação quando uma sessão ou pausa termina, mesmo com o app fechado.';

  @override
  String get alertsBlocked => 'As notificações deste app estão desativadas';

  @override
  String get alertsNeedPermission =>
      'Os avisos de sessão precisam de notificações. Permita quando o celular perguntar.';

  @override
  String get notificationsOffTitle => 'Notificações desativadas';

  @override
  String notificationsOffAndroid(String app) {
    return 'Seu celular não vai perguntar de novo. Para receber os avisos de sessão, permita as notificações em Configurações › Apps › $app › Notificações.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Seu celular não vai perguntar de novo. Para receber os avisos de sessão, permita as notificações em Ajustes › $app › Notificações.';
  }

  @override
  String get silentSessionHint =>
      'Notificações desativadas: nenhum aviso quando o tempo acabar.';

  @override
  String get allowNotifications => 'Permitir';

  @override
  String get alertFocusDoneTitle => 'Sessão de foco concluída ✓';

  @override
  String get alertGoalTitle => 'Meta do dia batida! 🎉';

  @override
  String alertProgress(int done, int goal) {
    return '$done de $goal hoje.';
  }

  @override
  String alertSessionsToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessões hoje.',
      one: '1 sessão hoje.',
    );
    return '$_temp0';
  }

  @override
  String alertBreakStarted(int minutes) {
    return 'Sua pausa de $minutes minutos começou.';
  }

  @override
  String alertBreakNext(int minutes) {
    return 'Hora de uma pausa de $minutes minutos.';
  }

  @override
  String alertLongBreakStarted(int minutes) {
    return 'Ciclo completo: aproveite $minutes minutos de pausa.';
  }

  @override
  String alertLongBreakNext(int minutes) {
    return 'Ciclo completo: hora de $minutes minutos de pausa.';
  }

  @override
  String get alertBreakDoneTitle => 'A pausa acabou';

  @override
  String get alertBreakDoneBody => 'Vamos para a próxima sessão de foco?';

  @override
  String get onboarding1Title => 'Foque em blocos curtos';

  @override
  String get onboarding1Body =>
      '25 minutos de foco e depois uma pausa curta. Simples, e funciona.';

  @override
  String get onboarding2Title => 'Veja para onde vai seu tempo';

  @override
  String get onboarding2Body =>
      'Etiquete suas sessões, defina uma meta diária e mantenha sua sequência.';

  @override
  String get onboarding3Title => 'A gente avisa';

  @override
  String get onboarding3Body =>
      'Um aviso suave quando uma sessão ou pausa termina, mesmo com o app fechado.';

  @override
  String get paywallF1 => 'Suas próprias durações de foco e pausa';

  @override
  String get paywallF2 => 'Etiquetas próprias ilimitadas';

  @override
  String get paywallF3 =>
      'Estatísticas de 30 e 90 dias + seus melhores horários';

  @override
  String get paywallF4 => 'Sem anúncios';
}
