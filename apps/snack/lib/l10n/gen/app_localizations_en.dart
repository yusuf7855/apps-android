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
  String get play => 'Play';

  @override
  String get worldMeadow => 'Sunny Meadow';

  @override
  String get worldClouds => 'Candy Clouds';

  @override
  String get worldBeach => 'Sunny Beach';

  @override
  String levelN(int n) {
    return 'Level $n';
  }

  @override
  String starsOf(int count) {
    return '$count of 3 stars';
  }

  @override
  String totalStars(int count) {
    return '$count stars';
  }

  @override
  String get win3 => 'Delicious!';

  @override
  String get win2 => 'Yummy!';

  @override
  String get win1 => 'Yum!';

  @override
  String get oops => 'Oops!';

  @override
  String get tryAgain => 'Try again';

  @override
  String get next => 'Next';

  @override
  String get again => 'Again';

  @override
  String get map => 'Map';

  @override
  String get back => 'Back';

  @override
  String get locked => 'Locked';

  @override
  String get askGrownUp => 'Ask a grown-up';

  @override
  String get parentsTitle => 'For parents';

  @override
  String get gateTitle => 'Ask a grown-up';

  @override
  String gateBody(String numbers) {
    return 'Enter these numbers: $numbers';
  }

  @override
  String get num0 => 'zero';

  @override
  String get num1 => 'one';

  @override
  String get num2 => 'two';

  @override
  String get num3 => 'three';

  @override
  String get num4 => 'four';

  @override
  String get num5 => 'five';

  @override
  String get num6 => 'six';

  @override
  String get num7 => 'seven';

  @override
  String get num8 => 'eight';

  @override
  String get num9 => 'nine';

  @override
  String get unlockTitle => 'Unlock every world';

  @override
  String get unlockBody =>
      'Candy Clouds and Sunny Beach: 24 more levels with balloons, see-saws, puff clouds and soap bubbles. One-time purchase: no subscription, no ads.';

  @override
  String unlockCta(String price) {
    return 'Unlock for $price';
  }

  @override
  String get unlocked => 'Every world is unlocked. Thank you!';

  @override
  String get restore => 'Restore purchase';

  @override
  String get sound => 'Sound effects';

  @override
  String get language => 'Language';

  @override
  String get systemLanguage => 'Phone language';

  @override
  String get backup => 'Move progress to a new phone';

  @override
  String get privacy => 'Privacy policy';

  @override
  String get terms => 'Terms of use';

  @override
  String get noAdsNote =>
      'No ads. No tracking. No accounts. Made with love for little ones.';

  @override
  String get credits => 'Credits';

  @override
  String get creditsBody =>
      '3D art: Microsoft Fluent Emoji (MIT License). Font: Baloo 2 (SIL Open Font License). The friends, the scenery, the sounds and the physics were made for this game.';

  @override
  String get aboutGame =>
      'A gentle physics puzzle for ages 4–8: cut vines, pop balloons and bubbles, move planks and puff clouds so the snack reaches a hungry friend. No timers, no lives: every try is fine.';
}
