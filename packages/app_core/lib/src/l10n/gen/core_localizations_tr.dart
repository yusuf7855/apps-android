// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'core_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class CoreLocalizationsTr extends CoreLocalizations {
  CoreLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get commonContinue => 'Devam et';

  @override
  String get commonGetStarted => 'Hadi başlayalım';

  @override
  String get commonSkip => 'Atla';

  @override
  String get commonClose => 'Kapat';

  @override
  String get commonCancel => 'Vazgeç';

  @override
  String get commonSave => 'Kaydet';

  @override
  String get commonDelete => 'Sil';

  @override
  String get commonEdit => 'Düzenle';

  @override
  String get commonDone => 'Tamam';

  @override
  String get commonOk => 'Tamam';

  @override
  String get commonRetry => 'Tekrar dene';

  @override
  String get commonOpenSettings => 'Ayarları aç';

  @override
  String get commonCopy => 'Kopyala';

  @override
  String get commonShare => 'Paylaş';

  @override
  String get commonToday => 'Bugün';

  @override
  String get commonYesterday => 'Dün';

  @override
  String get commonSomethingWentWrong =>
      'Bir şeyler ters gitti. Lütfen tekrar dene.';

  @override
  String get commonNoConnection =>
      'Bağlantı yok. İnternetini kontrol edip tekrar dene.';

  @override
  String get premiumBadge => 'PRO';

  @override
  String get paywallTitle => 'Premium\'u Aç';

  @override
  String get paywallSubtitle =>
      'Her şey sınırsız, reklam yok, tüm özellikler açık.';

  @override
  String get paywallMostPopular => 'En popüler';

  @override
  String get paywallBestValue => 'En avantajlı';

  @override
  String paywallSavePercent(int percent) {
    return '%$percent tasarruf';
  }

  @override
  String get paywallWeekly => 'Haftalık';

  @override
  String get paywallMonthly => 'Aylık';

  @override
  String get paywallAnnual => 'Yıllık';

  @override
  String get paywallLifetime => 'Ömür boyu';

  @override
  String paywallPerWeek(String price) {
    return 'haftalık $price';
  }

  @override
  String get paywallOneTime => 'Tek seferlik ödeme';

  @override
  String get paywallCta => 'Devam et';

  @override
  String get paywallCtaLifetime => 'Sonsuza dek aç';

  @override
  String get paywallRestore => 'Satın alımları geri yükle';

  @override
  String get paywallRestored =>
      'Satın alımların geri yüklendi. Tekrar hoş geldin!';

  @override
  String get paywallNothingToRestore =>
      'Bu hesapta önceki bir satın alım bulunamadı.';

  @override
  String get paywallFailed => 'Satın alma tamamlanamadı.';

  @override
  String get paywallPending => 'Satın alman onay bekliyor.';

  @override
  String get paywallUnavailable => 'Satın alma şu anda kullanılamıyor.';

  @override
  String get paywallDisclaimer =>
      'Abonelikler, dönem bitiminden en az 24 saat önce iptal edilmedikçe otomatik olarak yenilenir. Mağaza hesap ayarlarından istediğin zaman yönetebilir veya iptal edebilirsin.';

  @override
  String get paywallTerms => 'Kullanım Koşulları';

  @override
  String get paywallPrivacy => 'Gizlilik Politikası';

  @override
  String get paywallPremiumActive => 'Premium aktif';

  @override
  String get paywallThanks => 'Teşekkürler! Premium artık açık.';

  @override
  String get paywallLoading => 'Planlar yükleniyor…';

  @override
  String get paywallDebugNote => 'Test modu: gerçek ödeme alınmaz.';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsPremiumTitle => 'Premium\'a geç';

  @override
  String get settingsPremiumSubtitle =>
      'Reklamları kaldır, her şeyin kilidini aç';

  @override
  String get settingsPremiumActiveSubtitle => 'Desteğin için teşekkürler!';

  @override
  String get settingsAppearance => 'Görünüm';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeSystem => 'Sistem';

  @override
  String get settingsThemeLight => 'Açık';

  @override
  String get settingsThemeDark => 'Koyu';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get settingsLanguageSystem => 'Sistem varsayılanı';

  @override
  String get settingsHaptics => 'Titreşim geri bildirimi';

  @override
  String get settingsData => 'Veri';

  @override
  String get settingsBackup => 'Yedekle ve geri yükle';

  @override
  String get settingsBackupSubtitle =>
      'Verilerini bir kodla yeni telefonuna taşı';

  @override
  String get settingsSupport => 'Destek';

  @override
  String get settingsRate => 'Uygulamayı değerlendir';

  @override
  String get settingsShare => 'Arkadaşına öner';

  @override
  String settingsShareText(String appName, String url) {
    return '$appName kullanıyorum ve çok memnunum. Sen de dene: $url';
  }

  @override
  String get settingsFeedback => 'Geri bildirim gönder';

  @override
  String get settingsMoreApps => 'Diğer uygulamalarımız';

  @override
  String get settingsPrivacy => 'Gizlilik';

  @override
  String get settingsAnalytics => 'Anonim kullanım verisi paylaş';

  @override
  String get settingsAnalyticsSubtitle =>
      'Uygulamayı geliştirmemize yardım eder. Kişisel veri içermez.';

  @override
  String get settingsPrivacyOptions => 'Reklam gizlilik tercihleri';

  @override
  String get settingsRestore => 'Satın alımları geri yükle';

  @override
  String settingsVersion(String version) {
    return 'Sürüm $version';
  }

  @override
  String get settingsDebug => 'Geliştirici';

  @override
  String get settingsDebugPremium => 'Premium\'u simüle et';

  @override
  String get backupTitle => 'Yedekle ve geri yükle';

  @override
  String get backupIntro =>
      'Şifreli bir yedek oluştur ve sana özel bir kod al. Bu kodu herhangi bir telefona girerek verilerini geri yükleyebilirsin.';

  @override
  String get backupCreate => 'Yedek oluştur';

  @override
  String get backupCreated => 'Yedek oluşturuldu';

  @override
  String get backupCodeHint =>
      'Bu kodu güvenli bir yere kaydet. Kodu bilen herkes bu yedeği geri yükleyebilir ve kaybolan kodu kurtaramayız.';

  @override
  String get backupCopied => 'Kod kopyalandı';

  @override
  String get backupRestoreTitle => 'Kodla geri yükle';

  @override
  String get backupRestoreHint => 'XXXX-XXXX-XXXX-XXXX';

  @override
  String get backupRestoreAction => 'Geri yükle';

  @override
  String get backupRestoreConfirmTitle => 'Mevcut veriler değiştirilsin mi?';

  @override
  String get backupRestoreConfirmBody =>
      'Geri yükleme, bu cihazdaki verilerin yerine yedektekileri koyar.';

  @override
  String get backupRestoreSuccess => 'Verilerin geri yüklendi.';

  @override
  String get backupInvalidCode =>
      'Bu kod geçerli değil. Kontrol edip tekrar dene.';

  @override
  String get backupNotFound => 'Bu koda ait bir yedek bulunamadı.';

  @override
  String get backupUnavailable => 'Yedekleme bu sürümde kullanılamıyor.';

  @override
  String get updateTitle => 'Güncelleme gerekli';

  @override
  String get updateBody =>
      'Önemli iyileştirmeler içeren yeni bir sürüm var. Devam etmek için lütfen güncelle.';

  @override
  String get updateAction => 'Şimdi güncelle';

  @override
  String get adsWatchToUnlock => 'Kilidi açmak için kısa bir reklam izle';

  @override
  String get adsNotReady => 'Şu anda reklam yok. Birazdan tekrar dene.';

  @override
  String get adsRewardGranted => 'Kilit açıldı! Keyfini çıkar.';

  @override
  String get notificationsPermissionDenied =>
      'Bildirimler kapalı. Sistem ayarlarından açabilirsin.';

  @override
  String get notificationsChannelName => 'Hatırlatıcılar';

  @override
  String get notificationsChannelDescription =>
      'Serini korumana yardım eden günlük hatırlatıcılar.';
}
