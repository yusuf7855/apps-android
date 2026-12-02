// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Hue';

  @override
  String get navToday => 'Hoje';

  @override
  String get navCalendar => 'Calendário';

  @override
  String get navInsights => 'Análises';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get moodAwful => 'Péssimo';

  @override
  String get moodBad => 'Mal';

  @override
  String get moodOkay => 'Ok';

  @override
  String get moodGood => 'Bem';

  @override
  String get moodGreat => 'Ótimo';

  @override
  String get greetingMorning => 'Bom dia';

  @override
  String get greetingAfternoon => 'Boa tarde';

  @override
  String get greetingEvening => 'Boa noite';

  @override
  String get greetingNight => 'Olá, coruja';

  @override
  String get howAreYou => 'Como você está se sentindo?';

  @override
  String get tapToCheckIn => 'Toque em um rosto para registrar';

  @override
  String get reactionGreat => 'Que demais! ✨';

  @override
  String get reactionGood => 'Que bom ouvir isso 🙂';

  @override
  String get reactionOkay => 'Que bom que você registrou';

  @override
  String get reactionLow => 'Valeu por compartilhar. Seja gentil com você 💛';

  @override
  String savedAt(String time) {
    return 'Salvo às $time';
  }

  @override
  String get whatsUp => 'O que você fez?';

  @override
  String get noteHint => 'Adicionar uma nota…';

  @override
  String get notePrivate => 'Privado: seu diário fica neste aparelho';

  @override
  String get done => 'Pronto';

  @override
  String get thisWeek => 'Esta semana';

  @override
  String get todayTitle => 'Hoje';

  @override
  String averageValue(String value) {
    return 'média $value';
  }

  @override
  String get noEntriesToday => 'Seus registros de hoje aparecem aqui.';

  @override
  String get streakTooltip => 'Sequência de registros';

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
  String milestoneToast(int days) {
    return 'Sequência de $days dias! 🎉';
  }

  @override
  String milestoneGentle(int days) {
    return '$days dias registrando. Seja gentil com você hoje 💛';
  }

  @override
  String get entrySaved => 'Registro salvo';

  @override
  String get entryUpdated => 'Registro atualizado';

  @override
  String get entryDeleted => 'Registro excluído';

  @override
  String get undo => 'Desfazer';

  @override
  String get newEntryTitle => 'Novo registro';

  @override
  String get editEntryTitle => 'Editar registro';

  @override
  String get time => 'Hora';

  @override
  String get errorFuture => 'Registros não podem estar no futuro.';

  @override
  String get tagsTitle => 'Atividades';

  @override
  String get deleteEntry => 'Excluir registro';

  @override
  String get discardEntryTitle => 'Descartar este registro?';

  @override
  String get discardChangesTitle => 'Descartar as alterações?';

  @override
  String get discardBody => 'O que você digitou não será salvo.';

  @override
  String get discard => 'Descartar';

  @override
  String get keepEditing => 'Continuar editando';

  @override
  String get tagSleep => 'Dormi bem';

  @override
  String get tagExercise => 'Exercício';

  @override
  String get tagNature => 'Natureza';

  @override
  String get tagFriends => 'Amigos';

  @override
  String get tagFamily => 'Família';

  @override
  String get tagLove => 'Amor';

  @override
  String get tagWork => 'Trabalho';

  @override
  String get tagReading => 'Leitura';

  @override
  String get tagRest => 'Descanso';

  @override
  String get tagFood => 'Comida boa';

  @override
  String get tagMusic => 'Música';

  @override
  String get tagCreative => 'Criatividade';

  @override
  String get tagSelfcare => 'Autocuidado';

  @override
  String get tagUnwell => 'Indisposição';

  @override
  String get newTag => 'Nova';

  @override
  String get newTagTitle => 'Nova atividade';

  @override
  String get tagNameHint => 'Nome, ex.: Yoga';

  @override
  String get createTag => 'Adicionar atividade';

  @override
  String tagCreated(String name) {
    return '$name adicionada';
  }

  @override
  String get manageTags => 'Atividades';

  @override
  String get manageTagsSub => 'Oculte as prontas, adicione ou remova as suas';

  @override
  String get yourTags => 'Suas atividades';

  @override
  String get noCustomTags => 'Você ainda não adicionou nenhuma.';

  @override
  String get builtInTags => 'Prontas';

  @override
  String freeTagsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mais $count atividades próprias grátis',
      one: 'Mais 1 atividade própria grátis',
      zero: 'Acabaram as atividades próprias grátis. Ilimitadas no Premium.',
    );
    return '$_temp0';
  }

  @override
  String deleteTagTitle(String name) {
    return 'Excluir “$name”?';
  }

  @override
  String get deleteTagBody =>
      'Ela some dos seus registros. Seus humores e notas continuam.';

  @override
  String get tagDeleted => 'Atividade excluída';

  @override
  String get calendarTitle => 'Calendário';

  @override
  String get viewMonth => 'Mês';

  @override
  String get viewYear => 'Ano';

  @override
  String get previousMonth => 'Anterior';

  @override
  String get nextMonth => 'Próximo';

  @override
  String get monthEntriesTitle => 'Registros deste mês';

  @override
  String get noEntriesMonth => 'Nenhum registro neste mês.';

  @override
  String get monthAverage => 'Média do mês';

  @override
  String get daysLogged => 'Dias registrados';

  @override
  String daysLoggedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias registrados',
      one: '1 dia registrado',
    );
    return '$_temp0';
  }

  @override
  String get lockedMonthTitle => 'Veja todos os meses em cores';

  @override
  String get lockedMonthBody =>
      'Seus registros estão seguros e listados abaixo. O Premium mostra todos no calendário.';

  @override
  String get lockedYearBody => 'O Premium mostra seu ano inteiro em pixels.';

  @override
  String get unlock => 'Desbloquear';

  @override
  String get dayEmpty => 'Nada registrado neste dia.';

  @override
  String checkIns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros',
      one: '1 registro',
    );
    return '$_temp0';
  }

  @override
  String get addForDay => 'Adicionar registro';

  @override
  String get insightsTitle => 'Análises';

  @override
  String get rangeMonth => '30 dias';

  @override
  String get rangeQuarter => '90 dias';

  @override
  String get rangeYear => 'Ano';

  @override
  String get statStreak => 'Sequência atual';

  @override
  String get statBestStreak => 'Melhor sequência';

  @override
  String get statCheckIns => 'Registros';

  @override
  String get statAverage => 'Humor médio';

  @override
  String get trendTitle => 'Seu humor ao longo do tempo';

  @override
  String get weekdayTitle => 'Por dia da semana';

  @override
  String get distributionTitle => 'Mistura de humores';

  @override
  String get liftsTitle => 'O que melhora seu humor';

  @override
  String get liftsSubtitle => 'Seu humor médio com e sem cada atividade';

  @override
  String get liftsEmpty =>
      'Adicione atividades a mais alguns registros para ver padrões.';

  @override
  String get lowsTitle => 'Comum em dias difíceis';

  @override
  String get liftsLockedTitle => 'Descubra o que melhora seu humor';

  @override
  String get liftsLockedBody =>
      'Veja quais atividades acompanham seus melhores dias.';

  @override
  String withVsWithout(String withValue, String withoutValue) {
    return '$withValue com · $withoutValue sem';
  }

  @override
  String get emptyInsightsTitle => 'Nenhum registro ainda';

  @override
  String get emptyInsightsBody =>
      'Registre alguns dias e seus padrões aparecerão aqui.';

  @override
  String get disclaimer =>
      'O Hue é um diário pessoal, não uma ferramenta médica ou de saúde mental. Se estiver passando por um momento difícil, converse com alguém de confiança ou com um profissional de saúde.';

  @override
  String get journalSection => 'Diário';

  @override
  String get reminder => 'Lembrete diário';

  @override
  String reminderSub(String time) {
    return 'Um lembrete gentil às $time';
  }

  @override
  String get reminderTime => 'Horário do lembrete';

  @override
  String get reminderBlocked => 'As notificações deste app estão desativadas';

  @override
  String get reminderNeedsPermission =>
      'O lembrete precisa de notificações. Permita quando o celular perguntar.';

  @override
  String get notificationsOffTitle => 'Notificações desativadas';

  @override
  String notificationsOffAndroid(String app) {
    return 'Seu celular não vai perguntar de novo. Para receber o lembrete, permita as notificações em Configurações › Apps › $app › Notificações.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Seu celular não vai perguntar de novo. Para receber o lembrete, permita as notificações em Ajustes › $app › Notificações.';
  }

  @override
  String get notMedicalTitle => 'Não é uma ferramenta médica';

  @override
  String get notMedicalBody =>
      'Se estiver passando por um momento difícil, converse com alguém de confiança ou com um profissional.';

  @override
  String get reminderTitle => 'Como você está? 🌤️';

  @override
  String get reminderBody1 => 'Tire dez segundos para ver como você está.';

  @override
  String get reminderBody2 => 'Um registro rápido mantém sua sequência.';

  @override
  String get reminderBody3 => 'Como foi seu dia? Adicione ao seu diário.';

  @override
  String get onboarding1Title => 'Perceba como você se sente';

  @override
  String get onboarding1Body =>
      'Registre com um toque. Adicione o que fez e uma nota, se quiser.';

  @override
  String get onboarding2Title => 'Veja seus padrões';

  @override
  String get onboarding2Body =>
      'Seus dias em cores, gráficos semanais e o que melhora seu humor.';

  @override
  String get onboarding3Title => 'Privado de verdade';

  @override
  String get onboarding3Body =>
      'Seu diário fica no seu aparelho. Um lembrete diário gentil ajuda você a continuar.';

  @override
  String get paywallF1 => 'Todo o histórico em cores + ano em pixels';

  @override
  String get paywallF2 => 'O que melhora seu humor';

  @override
  String get paywallF3 => 'Tendências de 90 dias e do ano';

  @override
  String get paywallF4 => 'Atividades próprias ilimitadas';

  @override
  String get paywallF5 => 'Sem anúncios';
}
