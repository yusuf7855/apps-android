// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Drift';

  @override
  String get navTonight => 'Esta noite';

  @override
  String get navHistory => 'Histórico';

  @override
  String get navInsights => 'Análises';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get greetingMorning => 'Bom dia';

  @override
  String get greetingAfternoon => 'Boa tarde';

  @override
  String get greetingEvening => 'Boa noite';

  @override
  String get greetingNight => 'Olá, coruja';

  @override
  String get titleAsleep => 'Durma bem';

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
  String hoursValue(String value) {
    return '$value h';
  }

  @override
  String nights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noites',
      one: '1 noite',
    );
    return '$_temp0';
  }

  @override
  String get qualityTerrible => 'Péssima';

  @override
  String get qualityPoor => 'Ruim';

  @override
  String get qualityOkay => 'Mais ou menos';

  @override
  String get qualityGood => 'Boa';

  @override
  String get qualityGreat => 'Ótima';

  @override
  String get tagCaffeine => 'Cafeína tarde';

  @override
  String get tagScreen => 'Tela na cama';

  @override
  String get tagExercise => 'Exercício';

  @override
  String get tagAlcohol => 'Álcool';

  @override
  String get tagStress => 'Estresse';

  @override
  String get tagNap => 'Cochilo';

  @override
  String get tagNoise => 'Barulho';

  @override
  String get targetBedtime => 'Hora de dormir';

  @override
  String get targetWake => 'Hora de acordar';

  @override
  String bedtimeIn(String duration) {
    return 'Hora de dormir em $duration';
  }

  @override
  String get bedtimeNow => 'Hora de dormir 🌙';

  @override
  String get pastBedtime =>
      'Já passou da sua hora de dormir. Hora de relaxar 🌙';

  @override
  String get goingToBed => 'Vou dormir';

  @override
  String get logPastNight => 'Registrar uma noite passada';

  @override
  String get sleepWellToast => 'Durma bem 🌙 De manhã, toque em “Acordei”.';

  @override
  String asleepSince(String time) {
    return 'Dormindo desde $time';
  }

  @override
  String percentOfGoal(String percent) {
    return '$percent da sua meta';
  }

  @override
  String get wentToBed => 'Deitou às';

  @override
  String get goalWakeUp => 'Meta atingida às';

  @override
  String get wokeUp => 'Acordei';

  @override
  String get tooShortTitle => 'Foi rápido';

  @override
  String tooShortBody(int minutes) {
    return 'Menos de $minutes minutos desde que você deitou. Descartar esta noite?';
  }

  @override
  String get forgotWakeTitle => 'Quando você acordou?';

  @override
  String get goodMorning => 'Bom dia! Você dormiu';

  @override
  String get goalReached => 'Meta atingida';

  @override
  String underGoal(String duration) {
    return '$duration abaixo da sua meta';
  }

  @override
  String get howDidYouSleep => 'Como você dormiu?';

  @override
  String get tagsQuestion => 'Algo que pode ter influenciado?';

  @override
  String get tagsTitle => 'Etiquetas';

  @override
  String get noteHint => 'Adicionar uma nota…';

  @override
  String get notePrivate => 'Privado: seu diário de sono fica neste aparelho';

  @override
  String get done => 'Pronto';

  @override
  String goalStreakToast(int nights) {
    return '$nights noites seguidas na meta! 🎉';
  }

  @override
  String get lastNight => 'Ontem à noite';

  @override
  String get thisWeek => 'Esta semana';

  @override
  String goalLine(String duration) {
    return 'Sua meta: $duration por noite';
  }

  @override
  String get logLastNight => 'Registrar a última noite';

  @override
  String get logLastNightBody =>
      'Esqueceu de tocar? Adicione em poucos segundos.';

  @override
  String get streakTooltip => 'Noites registradas seguidas';

  @override
  String get newNightTitle => 'Registrar uma noite';

  @override
  String get editNightTitle => 'Editar noite';

  @override
  String get editBedtimeTitle => 'Quando você foi deitar?';

  @override
  String get wokeUpOn => 'Acordou em';

  @override
  String get previousDay => 'Dia anterior';

  @override
  String get nextDay => 'Próximo dia';

  @override
  String get bedtime => 'Deitar';

  @override
  String get wakeUp => 'Acordar';

  @override
  String asleepFor(String duration) {
    return 'Dormindo há $duration';
  }

  @override
  String get errorFuture => 'Noites não podem estar no futuro.';

  @override
  String errorTooShort(int minutes) {
    return 'Uma noite precisa de pelo menos $minutes minutos.';
  }

  @override
  String errorTooLong(int hours) {
    return 'São mais de $hours horas. Confira os horários.';
  }

  @override
  String get errorOverlap => 'Sobrepõe outra noite.';

  @override
  String get deleteNight => 'Excluir noite';

  @override
  String get discardChangesTitle => 'Descartar as alterações?';

  @override
  String get discardBody => 'O que você digitou não será salvo.';

  @override
  String get discard => 'Descartar';

  @override
  String get keepEditing => 'Continuar editando';

  @override
  String get discardNewNightTitle => 'Descartar esta noite?';

  @override
  String get deleteNightTitle => 'Excluir esta noite?';

  @override
  String get deleteNightBody =>
      'Os horários, a avaliação, as etiquetas e a nota serão removidos.';

  @override
  String get discardNight => 'Descartar noite';

  @override
  String get nightSaved => 'Noite salva';

  @override
  String get nightUpdated => 'Noite atualizada';

  @override
  String get nightDeleted => 'Noite excluída';

  @override
  String get nightDiscarded => 'Noite descartada';

  @override
  String get undo => 'Desfazer';

  @override
  String get historyTitle => 'Histórico';

  @override
  String get logNight => 'Registrar uma noite';

  @override
  String get nightsTitle => 'Noites';

  @override
  String weekSummary(String average, int met, int days) {
    return 'Média $average · meta em $met de $days';
  }

  @override
  String get emptyHistoryTitle => 'Nenhuma noite ainda';

  @override
  String get emptyHistoryBody =>
      'Toque em “Vou dormir” hoje à noite ou registre uma noite passada.';

  @override
  String get insightsTitle => 'Análises';

  @override
  String get rangeWeek => '7 dias';

  @override
  String get rangeMonth => '30 dias';

  @override
  String get rangeQuarter => '90 dias';

  @override
  String get statAverage => 'Sono médio';

  @override
  String get statQuality => 'Qualidade média';

  @override
  String get statConsistency => 'Regularidade ao deitar';

  @override
  String get statDebt => 'Dívida de sono';

  @override
  String get statStreak => 'Registradas seguidas';

  @override
  String get statGoalMet => 'Noites na meta';

  @override
  String plusMinusMinutes(int minutes) {
    return '± $minutes min';
  }

  @override
  String get durationTitle => 'Sono por noite';

  @override
  String get windowTitle => 'Deitar e acordar';

  @override
  String usuallyBedWake(String bedtime, String wake) {
    return 'Geralmente $bedtime → $wake';
  }

  @override
  String get affectsTitle => 'O que afeta seu sono';

  @override
  String affectsSubtitle(int days) {
    return 'Suas noites com e sem cada etiqueta (últimos $days dias)';
  }

  @override
  String get affectsEmpty =>
      'Adicione etiquetas a mais algumas noites para ver padrões aqui.';

  @override
  String get affectsWorse => 'Noites piores com';

  @override
  String get affectsBetter => 'Noites melhores com';

  @override
  String get affectsLockedTitle => 'Veja o que afeta seu sono';

  @override
  String get affectsLockedBody =>
      'Descubra quais hábitos acompanham suas melhores e piores noites.';

  @override
  String qualityWithWithout(String withValue, String withoutValue) {
    return 'Qualidade $withValue com · $withoutValue sem';
  }

  @override
  String durationWithWithout(String withValue, String withoutValue) {
    return '$withValue com · $withoutValue sem';
  }

  @override
  String get unlock => 'Desbloquear';

  @override
  String get emptyInsightsTitle => 'Nenhuma noite ainda';

  @override
  String get emptyInsightsBody =>
      'Registre algumas noites e seus padrões aparecerão aqui.';

  @override
  String get disclaimer =>
      'Drift é um diário de sono, não um dispositivo médico. Não diagnostica nem trata nada. Se o seu sono preocupa você, converse com um médico.';

  @override
  String get sleepSection => 'Sono';

  @override
  String get sleepGoal => 'Meta de sono';

  @override
  String get sleepGoalSub => 'Quanto você gostaria de dormir por noite';

  @override
  String get goalHint => 'A maioria dos adultos se sente melhor com 7–9 horas.';

  @override
  String get less => 'Menos';

  @override
  String get more => 'Mais';

  @override
  String get bedtimeReminder => 'Lembrete de dormir';

  @override
  String bedtimeReminderSub(int minutes, String time) {
    return '$minutes min antes de dormir ($time)';
  }

  @override
  String bedtimeReminderAtSub(String time) {
    return 'Na hora de dormir ($time)';
  }

  @override
  String get reminderLead => 'Lembrar';

  @override
  String leadMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get atBedtime => 'Na hora de dormir';

  @override
  String leadBefore(int minutes) {
    return '$minutes min antes';
  }

  @override
  String get morningNudge => 'Lembrete da manhã';

  @override
  String morningNudgeSub(String time) {
    return 'Às $time se a última noite não foi registrada';
  }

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
  String get notMedicalTitle => 'Não é um dispositivo médico';

  @override
  String get notMedicalBody =>
      'Drift é um diário. Se o seu sono preocupa você, converse com um médico.';

  @override
  String bedtimeTitle(int minutes) {
    return 'Hora de dormir em $minutes min 🌙';
  }

  @override
  String get bedtimeNowTitle => 'Hora de dormir 🌙';

  @override
  String bedtimeAt(String time) {
    return 'Luzes apagadas às $time.';
  }

  @override
  String get bedtimeBody1 => 'Hora de relaxar e largar o celular.';

  @override
  String get bedtimeBody2 => 'Diminua as luzes e fique confortável.';

  @override
  String get bedtimeBody3 =>
      'Uma noite tranquila começa com um fim de dia calmo.';

  @override
  String get morningTitle => 'Bom dia ☀️';

  @override
  String get morningBody1 =>
      'Como você dormiu? Registre a última noite em segundos.';

  @override
  String get morningBody2 =>
      'Toque para adicionar a última noite ao seu diário de sono.';

  @override
  String get onboarding1Title => 'Acompanhe seu sono com dois toques';

  @override
  String get onboarding1Body =>
      '“Vou dormir” à noite, “Acordei” de manhã. Avalie a noite e adicione o que influenciou.';

  @override
  String get onboarding2Title => 'Veja seus padrões';

  @override
  String get onboarding2Body =>
      'Gráficos semanais, sua meta, regularidade, dívida de sono e o que afeta suas noites.';

  @override
  String get onboarding3Title => 'Um lembrete gentil para dormir';

  @override
  String get onboarding3Body =>
      'Um aviso para relaxar antes de deitar. Seu diário de sono fica no seu aparelho.';

  @override
  String get paywallF1 => 'O que afeta seu sono';

  @override
  String get paywallF2 => 'Análises de 30 e 90 dias';

  @override
  String get paywallF3 => 'Horários ao longo dos meses';

  @override
  String get paywallF4 => 'Sem anúncios';
}
