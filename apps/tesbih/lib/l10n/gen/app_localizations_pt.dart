// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Tasbih';

  @override
  String get navCounter => 'Tasbih';

  @override
  String get navDhikr => 'Dhikr';

  @override
  String get navStats => 'Estatísticas';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get today => 'Hoje';

  @override
  String get yesterday => 'Ontem';

  @override
  String todayOfGoal(String count, String goal) {
    return '$count / $goal';
  }

  @override
  String streakChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias seguidos',
      one: '1 dia seguido',
    );
    return '$_temp0';
  }

  @override
  String ramadanDay(int day) {
    return 'Ramadã · dia $day';
  }

  @override
  String get changeDhikr => 'Trocar de dhikr';

  @override
  String get chooseDhikr => 'Escolha um dhikr';

  @override
  String get tapHint => 'Toque em qualquer lugar aqui para contar';

  @override
  String get tapAreaLabel => 'Contar';

  @override
  String roundLabel(int round) {
    return 'Volta $round';
  }

  @override
  String get targetReached => 'Meta alcançada · Que Allah aceite';

  @override
  String get undoTooltip => 'Desfazer a última contagem';

  @override
  String get reset => 'Zerar';

  @override
  String resetTitle(String name) {
    return 'Zerar $name?';
  }

  @override
  String get resetBody =>
      'O que você contou hoje continua nas suas estatísticas.';

  @override
  String targetChip(String target) {
    return 'Meta $target';
  }

  @override
  String get targetTitle => 'Meta';

  @override
  String get targetBody =>
      'Ao chegar à meta, uma volta se completa, e a contagem segue na próxima.';

  @override
  String get endless => 'Sem meta';

  @override
  String get endlessBody => 'Conta sem parar, em voltas de 33.';

  @override
  String get customTarget => 'Outra';

  @override
  String get customTargetHint => 'De 1 a 9999';

  @override
  String get numberTooLow => 'Precisa ser pelo menos 1';

  @override
  String numberTooHigh(String max) {
    return 'No máximo $max';
  }

  @override
  String get guidedShort => 'Após a oração';

  @override
  String get guidedTitle => 'Tasbihat após a oração';

  @override
  String get guidedSubtitle =>
      'Subhanallah, Alhamdulillah e Allahu Akbar, 33 vezes cada, e depois as palavras finais';

  @override
  String guidedStep(int step, int steps) {
    return '$step de $steps';
  }

  @override
  String get guidedClosing => 'Para completar as cem';

  @override
  String get guidedAccept => 'Que Allah aceite';

  @override
  String get guidedAgain => 'Recomeçar';

  @override
  String get dhikrTitle => 'Dhikr';

  @override
  String get presetsSection => 'Dhikr';

  @override
  String get customSection => 'Os seus';

  @override
  String get counting => 'Contando';

  @override
  String countToday(String count) {
    return '$count hoje';
  }

  @override
  String get ramadanTitle => 'Dhikr do Ramadã';

  @override
  String get ramadanBody =>
      'Uma súplica para as noites do Ramadã, especialmente a Noite do Decreto (Laylat al-Qadr).';

  @override
  String get countThis => 'Contar';

  @override
  String get addCustom => 'Adicione seu próprio dhikr';

  @override
  String customFreeLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restam $count dhikr próprios grátis',
      one: 'Resta 1 dhikr próprio grátis',
      zero: 'Não há mais dhikr próprios grátis',
    );
    return '$_temp0';
  }

  @override
  String get customEmptyBody =>
      'Adicione um dhikr seu: um nome, o texto em árabe se quiser, e uma meta.';

  @override
  String get newDhikr => 'Novo dhikr';

  @override
  String get editDhikr => 'Editar dhikr';

  @override
  String get dhikrName => 'Nome';

  @override
  String get dhikrNameHint => 'ex.: Ya Latif';

  @override
  String get dhikrArabic => 'Árabe (opcional)';

  @override
  String get dhikrArabicHint => 'Texto em árabe';

  @override
  String get deleteDhikr => 'Excluir dhikr';

  @override
  String deleteDhikrTitle(String name) {
    return 'Excluir “$name”?';
  }

  @override
  String get deleteDhikrBody =>
      'O que você contou continua nas suas estatísticas.';

  @override
  String dhikrAdded(String name) {
    return '$name adicionado';
  }

  @override
  String get dhikrDeleted => 'Dhikr excluído';

  @override
  String get undo => 'Desfazer';

  @override
  String get statsTitle => 'Estatísticas';

  @override
  String goalLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count para sua meta diária',
      one: 'Falta 1 para sua meta diária',
    );
    return '$_temp0';
  }

  @override
  String get goalReached => 'Meta diária alcançada';

  @override
  String get goalReachedToast => 'Meta diária alcançada · Que Allah aceite';

  @override
  String get streakTile => 'Dias seguidos';

  @override
  String get bestStreakTile => 'Melhor sequência';

  @override
  String get lifetimeTile => 'No total';

  @override
  String get rangeTotal => 'Total';

  @override
  String get dailyAverage => 'Média por dia';

  @override
  String get activeDays => 'Dias com dhikr';

  @override
  String get bestDay => 'Melhor dia';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get rangeWeek => '7 dias';

  @override
  String get rangeMonth => '30 dias';

  @override
  String get chartLegend => 'Linha tracejada: sua meta diária';

  @override
  String get byDhikr => 'Por dhikr';

  @override
  String get otherDhikr => 'Dhikr excluído';

  @override
  String get history => 'Histórico';

  @override
  String get historyLockedTitle => 'Todo o histórico está no Premium';

  @override
  String historyLockedBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'A versão grátis mostra os últimos $days dias.',
      one: 'A versão grátis mostra só hoje.',
    );
    return '$_temp0';
  }

  @override
  String get rangeLockedBody => 'As estatísticas de 30 dias vêm com o Premium.';

  @override
  String get emptyStatsTitle => 'Nada contado ainda';

  @override
  String get emptyStatsBody =>
      'Seus dias, sua sequência e seus totais aparecem aqui assim que você começar a contar.';

  @override
  String get themesTitle => 'Temas do tasbih';

  @override
  String get themesBody => 'Claro e escuro seguem o seu celular.';

  @override
  String get themesPremiumNote => 'Os temas de contas vêm com o Premium.';

  @override
  String get themeInUse => 'Em uso';

  @override
  String get paletteClassic => 'Ouro rosé';

  @override
  String get paletteOlive => 'Madeira de oliveira';

  @override
  String get paletteNight => 'Noite';

  @override
  String get paletteRose => 'Rosa';

  @override
  String get paletteEmerald => 'Esmeralda';

  @override
  String get tesbihSection => 'Tasbih';

  @override
  String get dailyGoal => 'Meta diária';

  @override
  String get dailyGoalSub => 'O anel do contador vai se enchendo até ela';

  @override
  String get goalBody => 'Toda contagem soma, seja qual for o dhikr.';

  @override
  String get themeSetting => 'Tema do tasbih';

  @override
  String get clickSound => 'Som de clique';

  @override
  String get clickSoundSub => 'Um clique suave a cada contagem';

  @override
  String get reminder => 'Lembrete diário';

  @override
  String reminderSub(String time) {
    return 'Todos os dias às $time';
  }

  @override
  String get reminderTime => 'Horário do lembrete';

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
  String get reminderTitle => 'Tasbih';

  @override
  String get reminderBody => 'Seu dhikr de hoje está esperando por você';

  @override
  String get onboarding1Title => 'Conte seu dhikr com calma';

  @override
  String get onboarding1Body =>
      'Toque em qualquer lugar da metade de baixo: uma vibração leve a cada contagem e uma mais firme no fim de cada volta.';

  @override
  String get onboarding2Title => 'Tasbihat após a oração';

  @override
  String get onboarding2Body =>
      '33 Subhanallah, 33 Alhamdulillah, 33 Allahu Akbar: avança sozinho.';

  @override
  String get onboarding3Title => 'Um pouco todo dia';

  @override
  String get onboarding3Body =>
      'Uma meta diária, sua sequência e, se quiser, um lembrete gentil.';

  @override
  String get paywallF1 =>
      'Temas de contas: madeira de oliveira, noite, rosa, esmeralda';

  @override
  String get paywallF2 => 'Dhikr próprios ilimitados';

  @override
  String get paywallF3 => 'Todo o histórico e estatísticas de 30 dias';

  @override
  String get paywallF4 => 'Sem anúncios';

  @override
  String get dhikrSubhanallah => 'Subhanallah';

  @override
  String get dhikrSubhanallahMeaning => 'Glorificado seja Allah';

  @override
  String get dhikrAlhamdulillah => 'Alhamdulillah';

  @override
  String get dhikrAlhamdulillahMeaning => 'Louvado seja Allah';

  @override
  String get dhikrAllahuakbar => 'Allahu Akbar';

  @override
  String get dhikrAllahuakbarMeaning => 'Allah é o Maior';

  @override
  String get dhikrTahlil => 'La ilaha illallah';

  @override
  String get dhikrTahlilMeaning => 'Não há deus além de Allah';

  @override
  String get dhikrIstighfar => 'Astaghfirullah';

  @override
  String get dhikrIstighfarMeaning => 'Peço perdão a Allah';

  @override
  String get dhikrSalawat => 'Allahumma salli ala sayyidina Muhammad';

  @override
  String get dhikrSalawatMeaning => 'Ó Allah, abençoa o nosso senhor Muhammad';

  @override
  String get dhikrHawqala => 'La hawla wa la quwwata illa billah';

  @override
  String get dhikrHawqalaMeaning => 'Não há poder nem força senão em Allah';

  @override
  String get dhikrBihamdihi => 'Subhanallahi wa bihamdihi';

  @override
  String get dhikrBihamdihiMeaning => 'Glorificado seja Allah, e louvado seja';

  @override
  String get dhikrAzim => 'Subhanallahil Azim';

  @override
  String get dhikrAzimMeaning => 'Glorificado seja Allah, o Magnífico';

  @override
  String get dhikrHasbunallah => 'Hasbunallahu wa ni\'mal wakil';

  @override
  String get dhikrHasbunallahMeaning =>
      'Allah nos basta, e que excelente Protetor é Ele';

  @override
  String get dhikrRahman => 'Ya Rahman, ya Rahim';

  @override
  String get dhikrRahmanMeaning => 'Ó Clemente, ó Misericordioso';

  @override
  String get dhikrAfw => 'Allahumma innaka afuwwun tuhibbul afwa fa\'fu anni';

  @override
  String get dhikrAfwMeaning =>
      'Ó Allah, Tu és Perdoador e amas o perdão, então perdoa-me';

  @override
  String get closingTehlil =>
      'La ilaha illallahu wahdahu la sharika lah, lahul mulku wa lahul hamdu wa huwa ala kulli shay\'in qadir';

  @override
  String get closingTehlilMeaning =>
      'Não há deus além de Allah, Único, sem parceiros. D\'Ele é o reino e d\'Ele é o louvor, e Ele tem poder sobre todas as coisas.';
}
