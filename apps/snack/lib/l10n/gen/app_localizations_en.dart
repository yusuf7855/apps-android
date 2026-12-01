// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Yum Drop';

  @override
  String get navHome => 'Home';

  @override
  String get navSettings => 'Settings';

  @override
  String get homeTitle => 'Yum Drop';

  @override
  String get emptyTitle => 'Nothing here yet';

  @override
  String get emptyBody => 'Add your first item to get started.';

  @override
  String get addItem => 'Add item';

  @override
  String get itemHint => 'What do you want to remember?';

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get onboarding1Title => 'Welcome to Yum Drop';

  @override
  String get onboarding1Body =>
      'Describe the main benefit of your app in one sentence.';

  @override
  String get onboarding2Title => 'Simple and fast';

  @override
  String get onboarding2Body => 'Everything you need, nothing you don\'t.';

  @override
  String get onboarding3Title => 'Private by design';

  @override
  String get onboarding3Body =>
      'Your data stays on your device. Back it up with a code.';

  @override
  String get paywallF1 => 'Unlimited items';

  @override
  String get paywallF2 => 'No ads';

  @override
  String get paywallF3 => 'All premium features';
}
