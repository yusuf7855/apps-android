// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'core_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class CoreLocalizationsFr extends CoreLocalizations {
  CoreLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get commonContinue => 'Continuer';

  @override
  String get commonGetStarted => 'C\'est parti';

  @override
  String get commonSkip => 'Passer';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonEdit => 'Modifier';

  @override
  String get commonDone => 'Terminé';

  @override
  String get commonOk => 'OK';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonOpenSettings => 'Ouvrir les réglages';

  @override
  String get commonCopy => 'Copier';

  @override
  String get commonShare => 'Partager';

  @override
  String get commonToday => 'Aujourd\'hui';

  @override
  String get commonYesterday => 'Hier';

  @override
  String get commonSomethingWentWrong => 'Un problème est survenu. Réessaie.';

  @override
  String get commonNoConnection =>
      'Pas de connexion. Vérifie ta connexion internet et réessaie.';

  @override
  String get premiumBadge => 'PRO';

  @override
  String get paywallTitle => 'Passe à Premium';

  @override
  String get paywallSubtitle =>
      'Tout en illimité, sans pub, avec toutes les fonctionnalités.';

  @override
  String get paywallMostPopular => 'Le plus populaire';

  @override
  String get paywallBestValue => 'Meilleure offre';

  @override
  String paywallSavePercent(int percent) {
    return 'Économise $percent %';
  }

  @override
  String get paywallWeekly => 'Hebdomadaire';

  @override
  String get paywallMonthly => 'Mensuel';

  @override
  String get paywallAnnual => 'Annuel';

  @override
  String get paywallLifetime => 'À vie';

  @override
  String paywallPerWeek(String price) {
    return '$price / semaine';
  }

  @override
  String get paywallOneTime => 'Paiement unique';

  @override
  String get paywallCta => 'Continuer';

  @override
  String get paywallCtaLifetime => 'Débloquer à vie';

  @override
  String get paywallRestore => 'Restaurer les achats';

  @override
  String get paywallRestored => 'Achats restaurés. Ravi de te revoir !';

  @override
  String get paywallNothingToRestore =>
      'Aucun achat précédent trouvé pour ce compte.';

  @override
  String get paywallFailed => 'L\'achat n\'a pas pu aboutir.';

  @override
  String get paywallPending => 'Ton achat est en attente de validation.';

  @override
  String get paywallUnavailable =>
      'Les achats ne sont pas disponibles pour le moment.';

  @override
  String get paywallDisclaimer =>
      'Les abonnements se renouvellent automatiquement, sauf résiliation au moins 24 heures avant la fin de la période. Gère ou résilie ton abonnement à tout moment dans les réglages de ton compte App Store ou Google Play.';

  @override
  String get paywallTerms => 'Conditions d\'utilisation';

  @override
  String get paywallPrivacy => 'Politique de confidentialité';

  @override
  String get paywallPremiumActive => 'Premium est actif';

  @override
  String get paywallThanks => 'Merci ! Premium est maintenant débloqué.';

  @override
  String get paywallLoading => 'Chargement des offres…';

  @override
  String get paywallDebugNote =>
      'Mode test : aucun paiement réel ne sera effectué.';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsPremiumTitle => 'Passer à Premium';

  @override
  String get settingsPremiumSubtitle => 'Supprime les pubs et débloque tout';

  @override
  String get settingsPremiumActiveSubtitle => 'Merci pour ton soutien !';

  @override
  String get settingsAppearance => 'Apparence';

  @override
  String get settingsTheme => 'Thème';

  @override
  String get settingsThemeSystem => 'Système';

  @override
  String get settingsThemeLight => 'Clair';

  @override
  String get settingsThemeDark => 'Sombre';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsLanguageSystem => 'Langue du système';

  @override
  String get settingsHaptics => 'Retour haptique';

  @override
  String get settingsData => 'Données';

  @override
  String get settingsBackup => 'Sauvegarde et restauration';

  @override
  String get settingsBackupSubtitle =>
      'Transfère tes données sur un nouveau téléphone avec un code';

  @override
  String get settingsSupport => 'Assistance';

  @override
  String get settingsRate => 'Noter l\'app';

  @override
  String get settingsShare => 'Recommander à un ami';

  @override
  String settingsShareText(String appName, String url) {
    return 'J\'utilise $appName et je l\'adore. Essaie : $url';
  }

  @override
  String get settingsFeedback => 'Envoyer un avis';

  @override
  String get settingsMoreApps => 'Nos autres apps';

  @override
  String get settingsPrivacy => 'Confidentialité';

  @override
  String get settingsAnalytics =>
      'Partager des données d\'utilisation anonymes';

  @override
  String get settingsAnalyticsSubtitle =>
      'Nous aide à nous améliorer. Aucune donnée personnelle.';

  @override
  String get settingsPrivacyOptions => 'Confidentialité des pubs';

  @override
  String get settingsRestore => 'Restaurer les achats';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsDebug => 'Développeur';

  @override
  String get settingsDebugPremium => 'Simuler Premium';

  @override
  String get backupTitle => 'Sauvegarde et restauration';

  @override
  String get backupIntro =>
      'Crée une sauvegarde chiffrée et reçois un code personnel. Saisis ce code sur n\'importe quel téléphone pour restaurer tes données.';

  @override
  String get backupCreate => 'Créer une sauvegarde';

  @override
  String get backupCreated => 'Sauvegarde créée';

  @override
  String get backupCodeHint =>
      'Garde ce code en lieu sûr. Toute personne qui le possède peut restaurer cette sauvegarde, et nous ne pouvons pas récupérer un code perdu.';

  @override
  String get backupCopied => 'Code copié';

  @override
  String get backupRestoreTitle => 'Restaurer avec un code';

  @override
  String get backupRestoreHint => 'XXXX-XXXX-XXXX-XXXX';

  @override
  String get backupRestoreAction => 'Restaurer';

  @override
  String get backupRestoreConfirmTitle => 'Remplacer les données actuelles ?';

  @override
  String get backupRestoreConfirmBody =>
      'La restauration remplace les données de cet appareil par celles de la sauvegarde.';

  @override
  String get backupRestoreSuccess => 'Tes données ont été restaurées.';

  @override
  String get backupInvalidCode =>
      'Ce code n\'est pas valide. Vérifie-le et réessaie.';

  @override
  String get backupNotFound => 'Aucune sauvegarde trouvée pour ce code.';

  @override
  String get backupUnavailable =>
      'La sauvegarde n\'est pas disponible dans cette version.';

  @override
  String get updateTitle => 'Mise à jour requise';

  @override
  String get updateBody =>
      'Une nouvelle version avec des améliorations importantes est disponible. Mets l\'app à jour pour continuer.';

  @override
  String get updateAction => 'Mettre à jour';

  @override
  String get adsWatchToUnlock => 'Regarde une courte pub pour débloquer';

  @override
  String get adsNotReady =>
      'Aucune pub disponible pour le moment. Réessaie dans un instant.';

  @override
  String get adsRewardGranted => 'Débloqué ! Profites-en.';

  @override
  String get notificationsPermissionDenied =>
      'Les notifications sont désactivées. Tu peux les activer dans les réglages du système.';

  @override
  String get notificationsChannelName => 'Rappels';

  @override
  String get notificationsChannelDescription =>
      'Des rappels quotidiens pour garder ta série.';
}
