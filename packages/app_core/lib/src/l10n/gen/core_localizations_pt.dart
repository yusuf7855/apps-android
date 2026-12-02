// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'core_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class CoreLocalizationsPt extends CoreLocalizations {
  CoreLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get commonContinue => 'Continuar';

  @override
  String get commonGetStarted => 'Vamos começar';

  @override
  String get commonSkip => 'Pular';

  @override
  String get commonClose => 'Fechar';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonSave => 'Salvar';

  @override
  String get commonDelete => 'Excluir';

  @override
  String get commonEdit => 'Editar';

  @override
  String get commonDone => 'Concluído';

  @override
  String get commonOk => 'OK';

  @override
  String get commonRetry => 'Tentar de novo';

  @override
  String get commonOpenSettings => 'Abrir configurações';

  @override
  String get commonCopy => 'Copiar';

  @override
  String get commonShare => 'Compartilhar';

  @override
  String get commonToday => 'Hoje';

  @override
  String get commonYesterday => 'Ontem';

  @override
  String get commonSomethingWentWrong => 'Algo deu errado. Tente de novo.';

  @override
  String get commonNoConnection =>
      'Sem conexão. Verifique sua internet e tente de novo.';

  @override
  String get premiumBadge => 'PRO';

  @override
  String get paywallTitle => 'Desbloqueie o Premium';

  @override
  String get paywallSubtitle =>
      'Tudo ilimitado, sem anúncios e com todos os recursos.';

  @override
  String get paywallMostPopular => 'Mais popular';

  @override
  String get paywallBestValue => 'Melhor custo-benefício';

  @override
  String paywallSavePercent(int percent) {
    return 'Economize $percent%';
  }

  @override
  String get paywallWeekly => 'Semanal';

  @override
  String get paywallMonthly => 'Mensal';

  @override
  String get paywallAnnual => 'Anual';

  @override
  String get paywallLifetime => 'Vitalício';

  @override
  String paywallPerWeek(String price) {
    return '$price / semana';
  }

  @override
  String get paywallOneTime => 'Pagamento único';

  @override
  String get paywallCta => 'Continuar';

  @override
  String get paywallCtaLifetime => 'Desbloquear para sempre';

  @override
  String get paywallRestore => 'Restaurar compras';

  @override
  String get paywallRestored =>
      'Compras restauradas. Que bom ter você de volta!';

  @override
  String get paywallNothingToRestore =>
      'Nenhuma compra anterior foi encontrada nesta conta.';

  @override
  String get paywallFailed => 'Não foi possível concluir a compra.';

  @override
  String get paywallPending => 'Sua compra está aguardando aprovação.';

  @override
  String get paywallUnavailable =>
      'As compras não estão disponíveis no momento.';

  @override
  String get paywallDisclaimer =>
      'As assinaturas são renovadas automaticamente, a menos que sejam canceladas pelo menos 24 horas antes do fim do período. Gerencie ou cancele quando quiser nas configurações da sua conta da loja.';

  @override
  String get paywallTerms => 'Termos de Uso';

  @override
  String get paywallPrivacy => 'Política de Privacidade';

  @override
  String get paywallPremiumActive => 'O Premium está ativo';

  @override
  String get paywallThanks => 'Valeu! O Premium já está desbloqueado.';

  @override
  String get paywallLoading => 'Carregando planos…';

  @override
  String get paywallDebugNote =>
      'Modo de teste: nenhuma cobrança real será feita.';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsPremiumTitle => 'Seja Premium';

  @override
  String get settingsPremiumSubtitle => 'Remova os anúncios e desbloqueie tudo';

  @override
  String get settingsPremiumActiveSubtitle => 'Obrigado pelo seu apoio!';

  @override
  String get settingsAppearance => 'Aparência';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Escuro';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageSystem => 'Padrão do sistema';

  @override
  String get settingsHaptics => 'Vibração ao tocar';

  @override
  String get settingsData => 'Dados';

  @override
  String get settingsBackup => 'Backup e restauração';

  @override
  String get settingsBackupSubtitle =>
      'Leve seus dados para um celular novo com um código';

  @override
  String get settingsSupport => 'Suporte';

  @override
  String get settingsRate => 'Avaliar o app';

  @override
  String get settingsShare => 'Indicar para um amigo';

  @override
  String settingsShareText(String appName, String url) {
    return 'Estou usando o $appName e adorando. Experimente: $url';
  }

  @override
  String get settingsFeedback => 'Enviar feedback';

  @override
  String get settingsMoreApps => 'Mais apps nossos';

  @override
  String get settingsPrivacy => 'Privacidade';

  @override
  String get settingsAnalytics => 'Compartilhar dados de uso anônimos';

  @override
  String get settingsAnalyticsSubtitle =>
      'Ajuda a gente a melhorar. Sem dados pessoais.';

  @override
  String get settingsPrivacyOptions => 'Privacidade dos anúncios';

  @override
  String get settingsRestore => 'Restaurar compras';

  @override
  String settingsVersion(String version) {
    return 'Versão $version';
  }

  @override
  String get settingsDebug => 'Desenvolvedor';

  @override
  String get settingsDebugPremium => 'Simular Premium';

  @override
  String get backupTitle => 'Backup e restauração';

  @override
  String get backupIntro =>
      'Crie um backup criptografado e receba um código pessoal. Digite o código em qualquer celular para restaurar seus dados.';

  @override
  String get backupCreate => 'Criar backup';

  @override
  String get backupCreated => 'Backup criado';

  @override
  String get backupCodeHint =>
      'Guarde este código em um lugar seguro. Qualquer pessoa com o código pode restaurar este backup, e não conseguimos recuperar um código perdido.';

  @override
  String get backupCopied => 'Código copiado';

  @override
  String get backupRestoreTitle => 'Restaurar com código';

  @override
  String get backupRestoreHint => 'XXXX-XXXX-XXXX-XXXX';

  @override
  String get backupRestoreAction => 'Restaurar';

  @override
  String get backupRestoreConfirmTitle => 'Substituir os dados atuais?';

  @override
  String get backupRestoreConfirmBody =>
      'A restauração substitui os dados deste aparelho pelos do backup.';

  @override
  String get backupRestoreSuccess => 'Seus dados foram restaurados.';

  @override
  String get backupInvalidCode =>
      'Este código não é válido. Confira e tente de novo.';

  @override
  String get backupNotFound => 'Nenhum backup encontrado para este código.';

  @override
  String get backupUnavailable => 'O backup não está disponível nesta versão.';

  @override
  String get updateTitle => 'Atualização necessária';

  @override
  String get updateBody =>
      'Há uma nova versão com melhorias importantes. Atualize para continuar.';

  @override
  String get updateAction => 'Atualizar agora';

  @override
  String get adsWatchToUnlock => 'Assista a um anúncio curto para desbloquear';

  @override
  String get adsNotReady =>
      'Nenhum anúncio disponível agora. Tente de novo daqui a pouco.';

  @override
  String get adsRewardGranted => 'Desbloqueado! Aproveite.';

  @override
  String get notificationsPermissionDenied =>
      'As notificações estão desativadas. Você pode ativá-las nas configurações do sistema.';

  @override
  String get notificationsChannelName => 'Lembretes';

  @override
  String get notificationsChannelDescription =>
      'Lembretes diários para você manter sua sequência.';
}
