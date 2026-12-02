// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get navToday => 'Hoje';

  @override
  String get navTimes => 'Horários';

  @override
  String get navVerses => 'Versículos';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get onboarding1Title => 'Horários de oração sempre com você';

  @override
  String get onboarding1Body =>
      'Calculados no seu celular com o método da sua comunidade — Liga Mundial Muçulmana, Diyanet, Kemenag e outros. Funciona offline, em qualquer lugar.';

  @override
  String get onboarding2Title => 'Não perca nenhuma oração';

  @override
  String get onboarding2Body =>
      'Uma notificação suave na hora, um lembrete antes se quiser e, todo dia, um versículo do Alcorão.';

  @override
  String get onboarding3Title => 'Um versículo por dia';

  @override
  String get onboarding3Body =>
      'Toda manhã, um versículo diferente do Alcorão na tela de bloqueio, em árabe e com o significado — e no Ramadã, um para cada dia do mês.';

  @override
  String get paywallF1 => 'Versículos favoritos ilimitados';

  @override
  String get paywallF2 => 'Até três versículos por dia';

  @override
  String get paywallF3 => 'Sem anúncios';

  @override
  String get paywallF4 =>
      'Apoie um app independente — os horários de oração continuam grátis para sempre';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Nascer do sol';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get imsakLabel => 'Imsak';

  @override
  String get iftarLabel => 'Iftar';

  @override
  String get hijriMonths =>
      'Muharram|Safar|Rabi al-Awwal|Rabi al-Thani|Jumada al-Ula|Jumada al-Thani|Rajab|Shaban|Ramadã|Shawwal|Dhu al-Qada|Dhu al-Hijja';

  @override
  String hijriDate(int day, String month, int year) {
    return '$day de $month de $year';
  }

  @override
  String get compassPoints => 'N|NE|L|SE|S|SO|O|NO';

  @override
  String nextPrayerIn(String prayer) {
    return '$prayer em';
  }

  @override
  String get iftarIn => 'Iftar em';

  @override
  String get imsakIn => 'Imsak em';

  @override
  String atTime(String time) {
    return 'às $time';
  }

  @override
  String get changeCity => 'Trocar cidade';

  @override
  String get nowBadge => 'agora';

  @override
  String get notifyOn => 'Notificação ativada';

  @override
  String get notifyOff => 'Notificação desativada';

  @override
  String notifyOnToast(String prayer) {
    return '$prayer: você será avisado';
  }

  @override
  String notifyOffToast(String prayer) {
    return '$prayer: sem notificação';
  }

  @override
  String get monthlyTimes => 'Horários do mês';

  @override
  String get highLatitudeNote => 'Nesta época, Fajr e Isha são estimativas';

  @override
  String get highLatitudeTitle => 'Horários em latitudes altas';

  @override
  String get highLatitudeBody =>
      'Aqui, perto do auge do verão, o céu nunca fica totalmente escuro, então Fajr e Isha não podem ser determinados pelo crepúsculo. Eles são estimados com uma regra para latitudes altas (Ajustes). Se a sua mesquita publica o próprio horário, siga-o — em Ajustes você pode mover cada horário alguns minutos.';

  @override
  String get verseOfTheDay => 'Versículo do dia';

  @override
  String ramadanVerseTitle(int day) {
    return 'Versículo do $dayº dia do Ramadã';
  }

  @override
  String get qiblaTitle => 'Qibla';

  @override
  String qiblaSummary(int degrees, String direction, String km) {
    return '$degrees° $direction · $km km até a Caaba';
  }

  @override
  String qiblaDistance(String km) {
    return '$km km até a Caaba';
  }

  @override
  String get qiblaHowTo =>
      'O ângulo é medido no sentido horário a partir do norte geográfico. Este aparelho não tem bússola: encontre o norte com uma bússola (ou pelo sol) e vire-se para esse ângulo.';

  @override
  String get notifPromptTitle => 'Quer ser avisado na hora da oração?';

  @override
  String notifPromptBody(String city) {
    return 'Uma notificação quando começa cada oração em $city e um versículo de manhã. Dá para mudar cada uma em Ajustes.';
  }

  @override
  String get notifPromptAction => 'Ativar notificações';

  @override
  String get notifDeniedToast =>
      'As notificações estão desativadas. Você pode ativá-las nos ajustes do celular.';

  @override
  String get notNow => 'Agora não';

  @override
  String get exactTitle => 'Na hora exata, sempre';

  @override
  String get exactBody =>
      'O Android pode atrasar as notificações alguns minutos para economizar bateria. Permita \"Alarmes e lembretes\" para os horários chegarem pontualmente.';

  @override
  String get exactAction => 'Permitir';

  @override
  String ramadanDay(int day) {
    return '$dayº dia do Ramadã';
  }

  @override
  String get ramadanEve => 'O Ramadã começa amanhã — primeiro suhur esta noite';

  @override
  String ramadanInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ramadã em $days dias',
      one: 'O Ramadã é amanhã',
    );
    return '$_temp0';
  }

  @override
  String ramadanStarts(String date) {
    return 'Primeiro dia de jejum: $date. Suhur na noite anterior.';
  }

  @override
  String get ramadanApproximate =>
      'Data prevista — pode mudar um dia quando for anunciada';

  @override
  String get qadrTonight => 'Esta noite é Laylat al-Qadr';

  @override
  String get qadrNight => 'Esta noite: Laylat al-Qadr';

  @override
  String get iftarDuaTitle => 'Súplica para quebrar o jejum';

  @override
  String get iftarDuaTransliteration =>
      'Allāhumma laka ṣumtu wa bika āmantu wa ʿalayka tawakkaltu wa ʿalā rizqika afṭartu.';

  @override
  String get iftarDuaMeaning =>
      'Ó Allah, por Ti jejuei, em Ti creio, em Ti confio e com o Teu sustento quebro o meu jejum.';

  @override
  String get eidTitle => 'Eid Mubarak';

  @override
  String get eidBody =>
      'Que Allah aceite seu jejum e suas orações. Um Eid abençoado para você e quem você ama.';

  @override
  String get imsakiyeTitle => 'Imsakiye';

  @override
  String imsakiyeYear(int year) {
    return 'Ramadã $year';
  }

  @override
  String get thisMonth => 'Mês';

  @override
  String imsakiyeSummary(String start, String eid) {
    return 'Primeiro jejum $start · Eid $eid';
  }

  @override
  String get imsakiyeFooter =>
      'Pare de comer no horário do imsak e quebre o jejum no iftar. Os horários seguem seu método de cálculo e seus ajustes.';

  @override
  String get colDay => 'Dia';

  @override
  String get colHijri => 'Hégira';

  @override
  String get colSunrise => 'Nascer';

  @override
  String get setupTitle => 'Onde você reza?';

  @override
  String get setupBody =>
      'Escolha sua cidade para ver os horários de oração. Eles são calculados no seu celular — sem conta, sem rastrear sua localização.';

  @override
  String get cityPickerTitle => 'Escolha sua cidade';

  @override
  String get citySearchHint => 'Busque uma cidade ou bairro';

  @override
  String get useMyLocation => 'Usar minha localização';

  @override
  String get useMyLocationHint =>
      'Uma vez, de forma aproximada — só para achar sua cidade';

  @override
  String get recentCities => 'Recentes';

  @override
  String get popularCities => 'Maiores cidades';

  @override
  String get searchResults => 'Resultados';

  @override
  String noCityFound(String query) {
    return 'Nenhum lugar chamado \"$query\". Tente uma cidade grande próxima.';
  }

  @override
  String get locationDenied =>
      'Tente de novo ou escolha sua cidade na lista abaixo.';

  @override
  String get locationOffTitle => 'A localização está desligada';

  @override
  String get locationDisabledBody =>
      'A localização está desligada neste celular. Ative nos ajustes ou simplesmente escolha sua cidade na lista.';

  @override
  String get locationDeniedForeverBody =>
      'O acesso à localização está desativado para este app. Você pode permitir nos ajustes ou simplesmente escolher sua cidade na lista.';

  @override
  String get locationFailed =>
      'Seu celular não conseguiu obter a localização agora. Escolha sua cidade na lista — leva só um instante.';

  @override
  String get openSettings => 'Abrir ajustes';

  @override
  String get versesTitle => 'Versículos';

  @override
  String get favoritesTab => 'Salvos';

  @override
  String get allVersesTab => 'Todos';

  @override
  String favoritesCount(int count, int max) {
    return '$count de $max salvos';
  }

  @override
  String get favoritesUnlimited => 'Ilimitados';

  @override
  String get favoritesEmptyTitle => 'Nenhum versículo salvo ainda';

  @override
  String get favoritesEmptyBody =>
      'Toque no coração de um versículo para guardá-lo aqui.';

  @override
  String favoritesLimit(int max) {
    return 'Você pode salvar $max versículos de graça.';
  }

  @override
  String get themeAll => 'Todos';

  @override
  String get themeMercy => 'Misericórdia';

  @override
  String get themeHope => 'Esperança';

  @override
  String get themePatience => 'Paciência';

  @override
  String get themeGratitude => 'Gratidão';

  @override
  String get themeDua => 'Súplica';

  @override
  String get themeRemembrance => 'Lembrança de Allah';

  @override
  String get themePrayer => 'Oração';

  @override
  String get themeTrust => 'Confiança';

  @override
  String get themeForgiveness => 'Perdão';

  @override
  String get themeCharacter => 'Bom caráter';

  @override
  String get themeFamily => 'Família';

  @override
  String get themeQuran => 'O Alcorão';

  @override
  String relatedVerses(String theme) {
    return 'Mais versículos: $theme';
  }

  @override
  String get verseTitle => 'Versículo';

  @override
  String get verseFavorite => 'Salvar';

  @override
  String get verseUnfavorite => 'Remover dos salvos';

  @override
  String get verseSaved => 'Salvo';

  @override
  String get verseCopy => 'Copiar';

  @override
  String get verseCopied => 'Copiado';

  @override
  String get verseShare => 'Compartilhar';

  @override
  String get verseSourceNote =>
      'Árabe: texto corânico Tanzil (uthmani, tanzil.net, CC BY 3.0). Traduções: Elmalılı Hamdi Yazır (turco), M. M. Pickthall (inglês), Kemenag RI (indonésio).';

  @override
  String shareSources(String translator) {
    return 'Árabe: Tanzil.net · Tradução: $translator';
  }

  @override
  String get translatorYazir => 'Elmalılı Hamdi Yazır';

  @override
  String get translatorPickthall => 'M. M. Pickthall';

  @override
  String get translatorKemenag => 'Kemenag RI';

  @override
  String get settingsTimes => 'Horários de oração';

  @override
  String get settingsCity => 'Cidade';

  @override
  String get settingsCityNone => 'Não escolhida';

  @override
  String get settingsMethod => 'Método de cálculo';

  @override
  String get methodHint =>
      'Ângulos do Fajr / Isha. Escolha o que sua mesquita ou comunidade segue.';

  @override
  String get settingsAsr => 'Asr';

  @override
  String get madhabStandard => 'Padrão (shafi\'i, maliki, hanbali)';

  @override
  String get madhabHanafi => 'Hanafi (Asr mais tarde)';

  @override
  String get settingsHighLatitude => 'Regra de latitudes altas';

  @override
  String get highLatAuto => 'Automática';

  @override
  String get highLatMiddle => 'Meio da noite';

  @override
  String get highLatSeventh => 'Um sétimo da noite';

  @override
  String get highLatAngle => 'Ângulo do crepúsculo';

  @override
  String get settingsAdjustments => 'Ajuste de minutos';

  @override
  String get settingsAdjustmentsNone => 'Nenhum';

  @override
  String get adjustmentsHint =>
      'Mova um horário em até 10 minutos, por exemplo para coincidir com sua mesquita. As notificações acompanham.';

  @override
  String get adjustLess => 'Um minuto antes';

  @override
  String get adjustMore => 'Um minuto depois';

  @override
  String get adjustReset => 'Redefinir tudo';

  @override
  String get settingsHijri => 'Data da Hégira';

  @override
  String get hijriHint =>
      'A data segue o calendário Umm al-Qura. Se no seu país a lua é avistada um dia antes ou depois, ajuste aqui.';

  @override
  String get hijriNoAdjustment => 'Umm al-Qura';

  @override
  String hijriDays(String days) {
    return '$days dias';
  }

  @override
  String get settingsMeal => 'Idioma da tradução';

  @override
  String get mealHint => 'O árabe sempre aparece; escolha a tradução embaixo.';

  @override
  String get mealTr => 'Türkçe';

  @override
  String get mealEn => 'English';

  @override
  String get mealId => 'Bahasa Indonesia';

  @override
  String get settingsMore => 'Mais';

  @override
  String get settingsNotifications => 'Notificações';

  @override
  String get settingsNotificationsSubtitle =>
      'Horários, lembretes, versículo do dia, Ramadã';

  @override
  String get sourcesTitle => 'Fontes e licenças';

  @override
  String get sourcesSubtitle => 'Texto do Alcorão, traduções, cidades, cálculo';

  @override
  String get methodDiyanet => 'Diyanet (Turquia)';

  @override
  String get methodMwl => 'Liga Mundial Muçulmana';

  @override
  String get methodIsna => 'ISNA (América do Norte)';

  @override
  String get methodEgypt => 'Autoridade Geral Egípcia de Topografia';

  @override
  String get methodKarachi => 'Karachi (Ciências Islâmicas)';

  @override
  String get methodUmmAlQura => 'Umm al-Qura (Meca)';

  @override
  String get methodKemenag => 'Kemenag (Indonésia)';

  @override
  String get methodSingapore => 'MUIS / JAKIM (Singapura, Malásia)';

  @override
  String get methodUoif => 'UOIF (França, 12°)';

  @override
  String get methodMoonsighting => 'Moonsighting Committee';

  @override
  String get methodDubai => 'Dubai (EAU)';

  @override
  String get methodQatar => 'Catar';

  @override
  String get methodKuwait => 'Kuwait';

  @override
  String get methodGulf => 'Região do Golfo';

  @override
  String get methodJordan => 'Jordânia';

  @override
  String get methodMorocco => 'Marrocos';

  @override
  String get methodTunisia => 'Tunísia';

  @override
  String get methodAlgeria => 'Argélia';

  @override
  String get methodRussia => 'Rússia (DUM)';

  @override
  String get methodPortugal => 'Portugal (CIL)';

  @override
  String get methodTehran => 'Teerã (Geofísica)';

  @override
  String get notifPrayerTimes => 'Horários de oração';

  @override
  String get notifBefore => 'Antes';

  @override
  String get notifBeforeNone => 'Sem lembrete';

  @override
  String minutesBefore(int minutes) {
    return '$minutes min antes';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get notifSound => 'Som';

  @override
  String get notifSoundHint => 'Na hora da oração';

  @override
  String get soundSystem => 'Som do celular';

  @override
  String get soundChime => 'Sino suave';

  @override
  String get soundSilent => 'Silencioso';

  @override
  String get notifVerse => 'Versículo diário';

  @override
  String get notifVerseDaily => 'Versículo do dia';

  @override
  String get notifVerseHint => 'Árabe e tradução, toque para ler';

  @override
  String notifVerseSlot(int number) {
    return 'Versículo $number';
  }

  @override
  String get notifVerseExtra => 'Mais um versículo';

  @override
  String get notifRamadan => 'Ramadã';

  @override
  String get notifSahur => 'Alarme do suhur';

  @override
  String notifSahurHint(int minutes) {
    return '$minutes minutos antes do imsak';
  }

  @override
  String get notifSahurBefore => 'Com quanta antecedência';

  @override
  String get notifIftar => 'Iftar';

  @override
  String get notifIftarHint => 'Na hora de quebrar o jejum';

  @override
  String get notifEid => 'Votos de Eid';

  @override
  String get notifOffBanner =>
      'As notificações deste app estão desativadas, então nada vai chegar.';

  @override
  String notifUntil(String date) {
    return 'Notificações programadas até $date.';
  }

  @override
  String get notifIosHint =>
      'O iPhone guarda um número limitado com antecedência; abra o app de vez em quando para elas continuarem.';

  @override
  String notifPrayerTitle(String prayer, String city, String time) {
    return '$prayer — $city $time';
  }

  @override
  String get notifBodyFajr => 'É hora da oração da alvorada.';

  @override
  String get notifBodySunrise => 'O sol nasceu; o tempo do Fajr terminou.';

  @override
  String get notifBodyPrayer => 'É hora de rezar.';

  @override
  String notifPreAlertTitle(String prayer, int minutes) {
    return '$prayer em $minutes min';
  }

  @override
  String notifPreAlertBody(String city, String time) {
    return '$city · $time';
  }

  @override
  String get notifSahurTitle => 'Hora do suhur';

  @override
  String notifSahurBody(int minutes, String time, String city) {
    return 'Faltam $minutes minutos para o jejum começar às $time ($city).';
  }

  @override
  String notifIftarTitle(String city, String time) {
    return 'Iftar — $city $time';
  }

  @override
  String get notifIftarBody => 'Que Allah aceite o seu jejum.';

  @override
  String notifVerseTitle(String reference) {
    return 'Versículo do dia · $reference';
  }

  @override
  String get notifRenewTitle => 'Mantenha suas notificações de oração';

  @override
  String notifRenewBody(String until) {
    return 'Estão programadas até $until. Abra o app para programar os próximos dias.';
  }

  @override
  String get channelPrayer => 'Horários de oração';

  @override
  String get channelPrayerDescription => 'Quando começa cada oração';

  @override
  String get channelReminder => 'Lembretes antes da oração';

  @override
  String get channelReminderDescription => 'Alguns minutos antes de uma oração';

  @override
  String get channelRamadan => 'Ramadã';

  @override
  String get channelRamadanDescription => 'Suhur, iftar e Eid';

  @override
  String get channelVerse => 'Versículo diário';

  @override
  String get channelVerseDescription => 'Um versículo do Alcorão por dia';

  @override
  String get srcTanzil => 'Texto do Alcorão — Projeto Tanzil';

  @override
  String get srcTanzilBody =>
      'Texto corânico Tanzil (uthmani), © 2007–2026 Projeto Tanzil, CC BY 3.0. Mostrado como é, nunca alterado.';

  @override
  String get srcMeals => 'Traduções';

  @override
  String get srcMealsBody =>
      'Turco: Elmalılı Hamdi Yazır (domínio público). Inglês: Mohammed Marmaduke Pickthall, 1930 (domínio público). Indonésio: Kementerian Agama Republik Indonesia. Via api.alquran.cloud.';

  @override
  String get srcTimes => 'Astronomia dos horários';

  @override
  String get srcTimesBody =>
      'Adhan (adhan-js da Batoul Apps, MIT; adhan_dart, MIT), conferido com seus horários de referência. O método Diyanet é calculado pelo próprio app.';

  @override
  String get srcDiyanet => 'Tabelas da Diyanet';

  @override
  String get srcDiyanetBody =>
      'O método Diyanet é testado com as tabelas oficiais de 2026 da Presidência de Assuntos Religiosos da Turquia para 25 cidades (±1 minuto).';

  @override
  String get srcHijri => 'Calendário da Hégira';

  @override
  String get srcHijriBody =>
      'Calendário Umm al-Qura (pacote hijri, BSD-2). Datas do Ramadã 1448 conforme o anúncio da Diyanet.';

  @override
  String get srcGeonames => 'Cidades — GeoNames';

  @override
  String get srcGeonamesBody =>
      'Nomes de cidades, coordenadas e fusos horários do GeoNames (geonames.org), sob licença CC BY 4.0.';

  @override
  String get srcFont => 'Fonte árabe — Amiri Quran';

  @override
  String get srcFontBody =>
      '© The Amiri Project Authors, SIL Open Font License 1.1.';

  @override
  String get srcSound => 'Som de notificação';

  @override
  String get srcSoundBody =>
      'O sino suave foi sintetizado para este app; não é gravação de terceiros.';

  @override
  String get srcAllLicenses => 'Todas as licenças de código aberto';

  @override
  String get locating => 'Procurando sua localização…';

  @override
  String get locatingHint => 'Pode levar alguns segundos';

  @override
  String locationFound(String place) {
    return 'Encontrado: $place';
  }

  @override
  String get locationFoundHint => 'Preparando seus horários…';

  @override
  String get locationDeniedTitle => 'A localização não foi permitida';

  @override
  String get locationBlockedTitle => 'Localização desativada para este app';

  @override
  String get locationNotFoundTitle => 'Localização não encontrada';

  @override
  String get pickFromList => 'Escolher na lista';

  @override
  String get browseTurkeyTitle => 'Turquia por província e distrito';

  @override
  String browseTurkeyBody(int count) {
    return '81 províncias · $count distritos';
  }

  @override
  String get provincesTitle => 'Escolha uma província';

  @override
  String get provinceSearchHint => 'Província ou número da placa';

  @override
  String districtCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count distritos',
      one: '1 distrito',
    );
    return '$_temp0';
  }

  @override
  String get districtSearchHint => 'Buscar distrito';

  @override
  String get provinceCentre => 'Capital da província';

  @override
  String get cityCentre => 'Centro da cidade';

  @override
  String get nearbyCities => 'Na sua região';

  @override
  String noDistrictFound(String query) {
    return 'Nada corresponde a \"$query\".';
  }

  @override
  String get qiblaLiveHowTo =>
      'Segure o celular na horizontal e gire devagar até a Caaba chegar à marca de cima. O celular vibra de leve quando você estiver voltado para a qibla.';

  @override
  String qiblaTurnRight(int degrees) {
    return 'Vire $degrees° para a direita';
  }

  @override
  String qiblaTurnLeft(int degrees) {
    return 'Vire $degrees° para a esquerda';
  }

  @override
  String get qiblaAligned => 'Você está voltado para a qibla';

  @override
  String get qiblaWaiting => 'Iniciando a bússola…';

  @override
  String qiblaAngle(int degrees, String direction) {
    return 'Qibla a $degrees° ($direction)';
  }

  @override
  String get qiblaCalibrate =>
      'Calibre a bússola: movimente o celular em forma de 8 algumas vezes.';

  @override
  String get qiblaDisturbed =>
      'Pode haver metal ou ímã por perto (capa, mesa ou carro). Afaste-se um pouco.';

  @override
  String get qiblaHoldFlat => 'Segure o celular na horizontal.';

  @override
  String qiblaDeclination(String degrees) {
    return 'A declinação magnética daqui ($degrees°) é levada em conta.';
  }

  @override
  String get holyThreeMonths => 'Início dos três meses sagrados';

  @override
  String get holyRegaip => 'Noite de Ragaib';

  @override
  String get holyMirac => 'Noite do Miraj';

  @override
  String get holyBerat => 'Noite de Bara\'a';

  @override
  String get holyRamadanStart => 'Primeiro dia do Ramadã';

  @override
  String get holyQadr => 'Noite do Decreto';

  @override
  String get holyEidFitr => 'Eid al-Fitr';

  @override
  String get holyEidAdha => 'Eid al-Adha';

  @override
  String holyHijriNewYear(int year) {
    return 'Ano-Novo islâmico $year';
  }

  @override
  String get holyAshura => 'Dia de Ashura';

  @override
  String get holyMawlid => 'Noite do Mawlid';

  @override
  String holyTonightTitle(String name) {
    return 'Esta noite: $name';
  }

  @override
  String holyTomorrowTitle(String name) {
    return 'Amanhã: $name';
  }

  @override
  String get holyNightBody =>
      'Que seja uma noite abençoada e que suas preces sejam aceitas.';

  @override
  String get holyQadrBody =>
      'Melhor que mil meses. Que suas preces sejam aceitas.';

  @override
  String get holyEidBody => 'Eid Mubarak antecipado!';

  @override
  String get holyRamadanBody =>
      'O primeiro suhur é esta noite. Ramadã Mubarak!';

  @override
  String get holyThreeMonthsBody =>
      'Rajab, Shaaban e Ramadã: que sejam meses abençoados.';

  @override
  String get holyDayBody => 'Que traga muitas bênçãos.';

  @override
  String get fridayTitle => 'Jumu\'ah Mubarak';

  @override
  String fridayBody(String time, String city) {
    return 'O Dhuhr é às $time ($city): um bom momento para se preparar para a oração de sexta.';
  }

  @override
  String get channelHolyDays => 'Dias sagrados e sexta';

  @override
  String get channelHolyDaysDescription =>
      'Noites sagradas, Eids e o lembrete de sexta';

  @override
  String get holyDaysTitle => 'Dias sagrados';

  @override
  String get holyDaysSubtitle => 'Noites sagradas, Eids, Ano-Novo islâmico';

  @override
  String holyIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Em $days dias',
      one: 'Amanhã',
      zero: 'Hoje',
    );
    return '$_temp0';
  }

  @override
  String get holyTonight => 'Esta noite';

  @override
  String holyNightOf(String date) {
    return '$date, à noite';
  }

  @override
  String get holyDaysSource =>
      'Datas segundo o calendário religioso da Presidência de Assuntos Religiosos da Turquia (Diyanet). Os anúncios locais podem variar um dia.';

  @override
  String get holyDaysEmpty =>
      'Isso é tudo no calendário atual. Uma atualização trará o próximo ano.';

  @override
  String get holyDaysNotify => 'Lembrar das noites sagradas e dos Eids';

  @override
  String get holyDaysNotifyHint =>
      'Antes do Maghrib numa noite sagrada; na véspera de um Eid ou dia sagrado';

  @override
  String get fridayNotify => 'Lembrete de sexta-feira';

  @override
  String fridayNotifyHint(int minutes) {
    return 'Às sextas, $minutes minutos antes do Dhuhr';
  }

  @override
  String get holyDaysAll => 'Todos os dias sagrados';
}
