// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'core_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class CoreLocalizationsEn extends CoreLocalizations {
  CoreLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonGetStarted => 'Get started';

  @override
  String get commonSkip => 'Skip';

  @override
  String get commonClose => 'Close';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonDone => 'Done';

  @override
  String get commonOk => 'OK';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonOpenSettings => 'Open settings';

  @override
  String get commonCopy => 'Copy';

  @override
  String get commonShare => 'Share';

  @override
  String get commonToday => 'Today';

  @override
  String get commonYesterday => 'Yesterday';

  @override
  String get commonSomethingWentWrong =>
      'Something went wrong. Please try again.';

  @override
  String get commonNoConnection =>
      'No connection. Check your internet and try again.';

  @override
  String get premiumBadge => 'PRO';

  @override
  String get paywallTitle => 'Unlock Premium';

  @override
  String get paywallSubtitle => 'Everything unlimited, no ads, all features.';

  @override
  String get paywallMostPopular => 'Most popular';

  @override
  String get paywallBestValue => 'Best value';

  @override
  String paywallSavePercent(int percent) {
    return 'Save $percent%';
  }

  @override
  String get paywallWeekly => 'Weekly';

  @override
  String get paywallMonthly => 'Monthly';

  @override
  String get paywallAnnual => 'Yearly';

  @override
  String get paywallLifetime => 'Lifetime';

  @override
  String paywallPerWeek(String price) {
    return '$price / week';
  }

  @override
  String get paywallOneTime => 'One-time payment';

  @override
  String get paywallCta => 'Continue';

  @override
  String get paywallCtaLifetime => 'Unlock forever';

  @override
  String get paywallRestore => 'Restore purchases';

  @override
  String get paywallRestored => 'Purchases restored. Welcome back!';

  @override
  String get paywallNothingToRestore =>
      'No previous purchase found for this account.';

  @override
  String get paywallFailed => 'The purchase could not be completed.';

  @override
  String get paywallPending => 'Your purchase is pending approval.';

  @override
  String get paywallUnavailable => 'Purchases are not available right now.';

  @override
  String get paywallDisclaimer =>
      'Subscriptions renew automatically unless cancelled at least 24 hours before the end of the period. Manage or cancel anytime in your store account settings.';

  @override
  String get paywallTerms => 'Terms of Use';

  @override
  String get paywallPrivacy => 'Privacy Policy';

  @override
  String get paywallPremiumActive => 'Premium is active';

  @override
  String get paywallThanks => 'Thank you! Premium is now unlocked.';

  @override
  String get paywallLoading => 'Loading plans…';

  @override
  String get paywallDebugNote => 'Test mode: no real payment will be taken.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsPremiumTitle => 'Go Premium';

  @override
  String get settingsPremiumSubtitle => 'Remove ads and unlock everything';

  @override
  String get settingsPremiumActiveSubtitle => 'Thanks for supporting us!';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'System default';

  @override
  String get settingsHaptics => 'Haptic feedback';

  @override
  String get settingsData => 'Data';

  @override
  String get settingsBackup => 'Backup & restore';

  @override
  String get settingsBackupSubtitle =>
      'Move your data to a new phone with a code';

  @override
  String get settingsSupport => 'Support';

  @override
  String get settingsRate => 'Rate the app';

  @override
  String get settingsShare => 'Share with a friend';

  @override
  String settingsShareText(String appName, String url) {
    return 'I\'m using $appName and love it. Try it: $url';
  }

  @override
  String get settingsFeedback => 'Send feedback';

  @override
  String get settingsMoreApps => 'More apps from us';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsAnalytics => 'Share anonymous usage data';

  @override
  String get settingsAnalyticsSubtitle => 'Helps us improve. No personal data.';

  @override
  String get settingsPrivacyOptions => 'Ad privacy choices';

  @override
  String get settingsRestore => 'Restore purchases';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsDebug => 'Developer';

  @override
  String get settingsDebugPremium => 'Simulate premium';

  @override
  String get backupTitle => 'Backup & restore';

  @override
  String get backupIntro =>
      'Create an encrypted backup and get a personal code. Enter the code on any phone to restore your data.';

  @override
  String get backupCreate => 'Create backup';

  @override
  String get backupCreated => 'Backup created';

  @override
  String get backupCodeHint =>
      'Keep this code somewhere safe. Anyone with the code can restore this backup, and we cannot recover a lost code.';

  @override
  String get backupCopied => 'Code copied';

  @override
  String get backupRestoreTitle => 'Restore from code';

  @override
  String get backupRestoreHint => 'XXXX-XXXX-XXXX-XXXX';

  @override
  String get backupRestoreAction => 'Restore';

  @override
  String get backupRestoreConfirmTitle => 'Replace current data?';

  @override
  String get backupRestoreConfirmBody =>
      'Restoring replaces the data on this device with the backup.';

  @override
  String get backupRestoreSuccess => 'Your data has been restored.';

  @override
  String get backupInvalidCode =>
      'This code is not valid. Check it and try again.';

  @override
  String get backupNotFound => 'No backup found for this code.';

  @override
  String get backupUnavailable => 'Backup is not available in this version.';

  @override
  String get updateTitle => 'Update required';

  @override
  String get updateBody =>
      'A new version with important improvements is available. Please update to continue.';

  @override
  String get updateAction => 'Update now';

  @override
  String get adsWatchToUnlock => 'Watch a short ad to unlock';

  @override
  String get adsNotReady => 'No ad available right now. Try again in a moment.';

  @override
  String get adsRewardGranted => 'Unlocked! Enjoy.';

  @override
  String get notificationsPermissionDenied =>
      'Notifications are turned off. You can enable them in system settings.';

  @override
  String get notificationsChannelName => 'Reminders';

  @override
  String get notificationsChannelDescription =>
      'Daily reminders that help you keep your streak.';
}
