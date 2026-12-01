// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Streak';

  @override
  String get navToday => 'Hoje';

  @override
  String get navStats => 'Estatísticas';

  @override
  String get navSettings => 'Configurações';

  @override
  String get greetingMorning => 'Bom dia';

  @override
  String get greetingAfternoon => 'Boa tarde';

  @override
  String get greetingEvening => 'Boa noite';

  @override
  String get greetingNight => 'Boa noite';

  @override
  String todayProgress(int done, int total) {
    return '$done de $total concluídos';
  }

  @override
  String get todayAllDone => 'Dia perfeito! 🎉';

  @override
  String get todayKeepGoing => 'Continue assim, você está indo muito bem.';

  @override
  String get todayStart => 'Toda sequência começa com o primeiro passo.';

  @override
  String get todayNothingScheduled => 'Nada programado para este dia.';

  @override
  String get restDay => 'Dia de descanso';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sequência de $count dias',
      one: 'Sequência de 1 dia',
      zero: 'Ainda sem sequência',
    );
    return '$_temp0';
  }

  @override
  String goalProgress(int count, int goal) {
    return '$count/$goal hoje';
  }

  @override
  String markDone(String name) {
    return 'Marcar $name como feito';
  }

  @override
  String get emptyTitle => 'Plante seu primeiro hábito';

  @override
  String get emptyBody =>
      'Pequenas ações diárias geram grandes resultados. Comece com um só.';

  @override
  String get addHabit => 'Adicionar hábito';

  @override
  String get newHabit => 'Novo hábito';

  @override
  String get editHabit => 'Editar hábito';

  @override
  String get habitName => 'Nome';

  @override
  String get habitNameHint => 'ex.: Ler 10 páginas';

  @override
  String get nameRequired => 'Dê um nome ao seu hábito';

  @override
  String get templates => 'Comece rápido';

  @override
  String get icon => 'Ícone';

  @override
  String get color => 'Cor';

  @override
  String get lockedColor => 'Cor Premium';

  @override
  String get frequency => 'Frequência';

  @override
  String get everyDay => 'Todos os dias';

  @override
  String get specificDays => 'Dias específicos';

  @override
  String get pickAtLeastOneDay => 'Escolha pelo menos um dia';

  @override
  String get dailyGoal => 'Meta diária';

  @override
  String timesPerDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vezes por dia',
      one: 'Uma vez por dia',
    );
    return '$_temp0';
  }

  @override
  String get reminder => 'Lembrete';

  @override
  String get reminderOff => 'Desligado';

  @override
  String get deleteHabit => 'Excluir hábito';

  @override
  String get deleteConfirm => 'Isso exclui o hábito e todo o histórico dele.';

  @override
  String get archive => 'Arquivar';

  @override
  String get unarchive => 'Restaurar';

  @override
  String get archived => 'Hábitos arquivados';

  @override
  String get archivedEmpty => 'Nenhum hábito arquivado.';

  @override
  String get details => 'Detalhes';

  @override
  String get habitsSection => 'Hábitos';

  @override
  String get reorderHabits => 'Reordenar hábitos';

  @override
  String get reorderHint => 'Arraste para mudar a ordem na tela Hoje.';

  @override
  String get limitTitle => 'Você atingiu o limite grátis';

  @override
  String limitBody(int limit) {
    return 'O plano grátis inclui $limit hábitos ativos. Seja Premium para ter hábitos ilimitados ou assista a um anúncio curto para liberar mais uma vaga.';
  }

  @override
  String get limitPremium => 'Quero ilimitado';

  @override
  String get limitWatchAd => 'Ver anúncio: +1 vaga';

  @override
  String get slotUnlocked => 'Nova vaga liberada!';

  @override
  String get currentStreak => 'Sequência atual';

  @override
  String get bestStreak => 'Melhor sequência';

  @override
  String get successRate => 'Sucesso em 30 dias';

  @override
  String get totalDone => 'Total concluído';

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
  String get history => 'Histórico';

  @override
  String get bestDays => 'Seus melhores dias';

  @override
  String get less => 'Menos';

  @override
  String get more => 'Mais';

  @override
  String get statsTitle => 'Estatísticas';

  @override
  String get lastSevenDays => 'Últimos 7 dias';

  @override
  String get consistency => 'Mais constantes';

  @override
  String get statToday => 'Hoje';

  @override
  String get statWeek => 'Esta semana';

  @override
  String get statLongest => 'Maior sequência';

  @override
  String get statTotal => 'Concluídos';

  @override
  String get trendTitle => 'Tendência de 30 dias';

  @override
  String get unlockStats => 'Desbloqueie estatísticas detalhadas com o Premium';

  @override
  String milestone(int count) {
    return '🔥 Sequência de $count dias! Continue assim!';
  }

  @override
  String get dayComplete => 'Tudo feito por hoje! 🎉';

  @override
  String get undo => 'Desfazer';

  @override
  String get progressReset => 'Progresso zerado';

  @override
  String get reminderBody => 'Hora do seu hábito. Mantenha a sequência viva!';

  @override
  String get eveningTitle => 'Não quebre sua sequência 🔥';

  @override
  String eveningBodyToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Você ainda tem $count hábitos pendentes hoje.',
      one: 'Você ainda tem 1 hábito pendente hoje.',
      zero: 'Você ainda tem hábitos pendentes hoje.',
    );
    return '$_temp0';
  }

  @override
  String get eveningBodyGeneric =>
      'Tire um minutinho para marcar os hábitos de hoje.';

  @override
  String get eveningReminder => 'Lembrete da noite';

  @override
  String get eveningReminderSub => 'Um toque se ainda houver hábitos pendentes';

  @override
  String get onboarding1Title => 'Crie hábitos que duram';

  @override
  String get onboarding1Body =>
      'Marque seus hábitos diários em segundos e veja suas sequências crescerem.';

  @override
  String get onboarding2Title => 'Não perca nenhum dia';

  @override
  String get onboarding2Body =>
      'Lembretes inteligentes avisam você na hora certa, e só quando importa.';

  @override
  String get onboarding3Title => 'Veja o quanto você evoluiu';

  @override
  String get onboarding3Body =>
      'Estatísticas e mapas de calor lindos transformam seu progresso em motivação.';

  @override
  String get paywallF1 => 'Hábitos ilimitados';

  @override
  String get paywallF2 => 'Sem anúncios, nunca';

  @override
  String get paywallF3 => 'Estatísticas e tendências detalhadas';

  @override
  String get paywallF4 => 'Todas as cores liberadas';

  @override
  String get tplWater => 'Beber água';

  @override
  String get tplRead => 'Ler 10 páginas';

  @override
  String get tplWalk => 'Caminhar 30 minutos';

  @override
  String get tplMeditate => 'Meditar';

  @override
  String get tplWakeUp => 'Acordar cedo';

  @override
  String get tplStretch => 'Alongar';

  @override
  String get tplJournal => 'Escrever no diário';

  @override
  String get tplNoPhone => 'Sem celular antes de dormir';

  @override
  String get tplVitamins => 'Tomar vitaminas';

  @override
  String get tplLanguage => 'Praticar um idioma';

  @override
  String get reminderBlocked => 'As notificações deste app estão bloqueadas';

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
  String get discardHabitTitle => 'Descartar este hábito?';

  @override
  String get discardChangesTitle => 'Descartar as alterações?';

  @override
  String get discardBody => 'O que você digitou não será salvo.';

  @override
  String get discard => 'Descartar';

  @override
  String get keepEditing => 'Continuar editando';

  @override
  String get habitDeleted => 'Hábito excluído';

  @override
  String get habitArchived => 'Hábito arquivado';

  @override
  String get backToToday => 'Voltar para hoje';
}
