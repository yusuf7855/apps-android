// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Hapır Hupur';

  @override
  String get navHome => 'Ana sayfa';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get homeTitle => 'Hapır Hupur';

  @override
  String get emptyTitle => 'Henüz bir şey yok';

  @override
  String get emptyBody => 'Başlamak için ilk öğeni ekle.';

  @override
  String get addItem => 'Öğe ekle';

  @override
  String get itemHint => 'Neyi hatırlamak istiyorsun?';

  @override
  String itemCount(int count) {
    return '$count öğe';
  }

  @override
  String get onboarding1Title => 'Hapır Hupur\'ya hoş geldin';

  @override
  String get onboarding1Body => 'Uygulamanın ana faydasını tek cümleyle anlat.';

  @override
  String get onboarding2Title => 'Basit ve hızlı';

  @override
  String get onboarding2Body => 'İhtiyacın olan her şey, fazlası değil.';

  @override
  String get onboarding3Title => 'Gizlilik öncelikli';

  @override
  String get onboarding3Body =>
      'Verilerin cihazında kalır. Bir kodla yedekleyebilirsin.';

  @override
  String get paywallF1 => 'Sınırsız öğe';

  @override
  String get paywallF2 => 'Reklamsız';

  @override
  String get paywallF3 => 'Tüm premium özellikler';
}
