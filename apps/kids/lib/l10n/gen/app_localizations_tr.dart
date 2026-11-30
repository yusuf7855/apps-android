// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Pofuduk';

  @override
  String get hubGreeting => 'Hadi oynayalım!';

  @override
  String get gameMemory => 'Hafıza';

  @override
  String get gameMemorySub => 'Eşlerini bul';

  @override
  String get gameBalloons => 'Balon Patlat';

  @override
  String get gameBalloonsSub => 'Renkleri öğren';

  @override
  String get gameFeed => 'Hayvanları Besle';

  @override
  String get gameFeedSub => 'Kim ne yer?';

  @override
  String level(int n) {
    return 'Seviye $n';
  }

  @override
  String get great => 'Harika!';

  @override
  String get amazing => 'Muhteşem!';

  @override
  String get wellDone => 'Aferin!';

  @override
  String get playAgain => 'Tekrar';

  @override
  String get next => 'Sonraki';

  @override
  String get home => 'Ana sayfa';

  @override
  String popColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'red': 'Kırmızı balonları patlat!',
      'blue': 'Mavi balonları patlat!',
      'yellow': 'Sarı balonları patlat!',
      'green': 'Yeşil balonları patlat!',
      'purple': 'Mor balonları patlat!',
      'orange': 'Turuncu balonları patlat!',
      'pink': 'Pembe balonları patlat!',
      'other': 'Balonları patlat!',
    });
    return '$_temp0';
  }

  @override
  String thisIsColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'red': 'Bu kırmızı!',
      'blue': 'Bu mavi!',
      'yellow': 'Bu sarı!',
      'green': 'Bu yeşil!',
      'purple': 'Bu mor!',
      'orange': 'Bu turuncu!',
      'pink': 'Bu pembe!',
      'other': 'Bu rengi gör!',
    });
    return '$_temp0';
  }

  @override
  String feedPrompt(String animal) {
    String _temp0 = intl.Intl.selectLogic(animal, {
      'rabbit': 'Tavşan ne yer?',
      'dog': 'Köpek ne yer?',
      'monkey': 'Maymun ne yer?',
      'cat': 'Kedi ne yer?',
      'bear': 'Ayı ne yer?',
      'panda': 'Panda ne yer?',
      'mouse': 'Fare ne yer?',
      'chick': 'Civciv ne yer?',
      'horse': 'At ne yer?',
      'elephant': 'Fil ne yer?',
      'squirrel': 'Sincap ne yer?',
      'cow': 'İnek ne yer?',
      'other': 'Ne yer?',
    });
    return '$_temp0';
  }

  @override
  String get yum => 'Afiyet olsun!';

  @override
  String get notThat => 'Hımm, bu değil!';

  @override
  String get parentsTitle => 'Ebeveynler için';

  @override
  String get gateTitle => 'Bir büyüğüne sor';

  @override
  String gateBody(String numbers) {
    return 'Şu sayıları gir: $numbers';
  }

  @override
  String get unlockTitle => 'Tüm oyunları aç';

  @override
  String get unlockBody =>
      'Tüm seviyeler, tüm hayvanlar ve tüm renkler. Tek seferlik ödeme: abonelik yok, reklam yok.';

  @override
  String unlockCta(String price) {
    return '$price ile aç';
  }

  @override
  String get unlocked => 'Her şey açık. Teşekkürler!';

  @override
  String get restore => 'Satın alımı geri yükle';

  @override
  String get sound => 'Ses efektleri';

  @override
  String get voice => 'Sesli anlatım';

  @override
  String get language => 'Dil';

  @override
  String get privacy => 'Gizlilik politikası';

  @override
  String get noAdsNote =>
      'Reklam yok. Veri toplanmaz. Minikler için sevgiyle yapıldı.';

  @override
  String get locked => 'Daha fazlası için bir büyüğüne sor';

  @override
  String get moreSoon => 'Yeni seviyeler ebeveyn bölümünden açılır.';

  @override
  String get animal_lion => 'Aslan';

  @override
  String get animal_cat => 'Kedi';

  @override
  String get animal_dog => 'Köpek';

  @override
  String get animal_rabbit => 'Tavşan';

  @override
  String get animal_bear => 'Ayı';

  @override
  String get animal_panda => 'Panda';

  @override
  String get animal_monkey => 'Maymun';

  @override
  String get animal_frog => 'Kurbağa';

  @override
  String get animal_cow => 'İnek';

  @override
  String get animal_fox => 'Tilki';

  @override
  String get animal_tiger => 'Kaplan';

  @override
  String get animal_koala => 'Koala';

  @override
  String get animal_chick => 'Civciv';

  @override
  String get animal_penguin => 'Penguen';

  @override
  String get animal_elephant => 'Fil';

  @override
  String get animal_unicorn => 'Tek boynuzlu at';

  @override
  String get animal_owl => 'Baykuş';

  @override
  String get animal_hamster => 'Hamster';

  @override
  String get animal_mouse => 'Fare';

  @override
  String get animal_horse => 'At';

  @override
  String get animal_giraffe => 'Zürafa';

  @override
  String get animal_zebra => 'Zebra';

  @override
  String get animal_turtle => 'Kaplumbağa';

  @override
  String get animal_octopus => 'Ahtapot';

  @override
  String get animal_whale => 'Balina';

  @override
  String get animal_bee => 'Arı';

  @override
  String get animal_butterfly => 'Kelebek';

  @override
  String get animal_ladybug => 'Uğur böceği';

  @override
  String get animal_squirrel => 'Sincap';

  @override
  String get color_red => 'Kırmızı';

  @override
  String get color_blue => 'Mavi';

  @override
  String get color_yellow => 'Sarı';

  @override
  String get color_green => 'Yeşil';

  @override
  String get color_purple => 'Mor';

  @override
  String get color_orange => 'Turuncu';

  @override
  String get color_pink => 'Pembe';

  @override
  String get num0 => 'sıfır';

  @override
  String get num1 => 'bir';

  @override
  String get num2 => 'iki';

  @override
  String get num3 => 'üç';

  @override
  String get num4 => 'dört';

  @override
  String get num5 => 'beş';

  @override
  String get num6 => 'altı';

  @override
  String get num7 => 'yedi';

  @override
  String get num8 => 'sekiz';

  @override
  String get num9 => 'dokuz';

  @override
  String get gameCount => 'Sayalım';

  @override
  String get gameCountSub => 'Sayıları öğren';

  @override
  String countPrompt(String item) {
    String _temp0 = intl.Intl.selectLogic(item, {
      'apple': 'Kaç tane elma var?',
      'strawberry': 'Kaç tane çilek var?',
      'cookie': 'Kaç tane kurabiye var?',
      'fish': 'Kaç tane balık var?',
      'chick': 'Kaç tane civciv var?',
      'ladybug': 'Kaç tane uğur böceği var?',
      'blossom': 'Kaç tane çiçek var?',
      'star': 'Kaç tane yıldız var?',
      'balloon': 'Kaç tane balon var?',
      'other': 'Kaç tane var?',
    });
    return '$_temp0';
  }

  @override
  String get countAgain => 'Hadi tekrar sayalım!';

  @override
  String get countHint => 'Saymak için dokun';

  @override
  String get num10 => 'on';

  @override
  String get item_apple => 'elma';

  @override
  String get item_strawberry => 'çilek';

  @override
  String get item_cookie => 'kurabiye';

  @override
  String get item_fish => 'balık';

  @override
  String get item_chick => 'civciv';

  @override
  String get item_ladybug => 'uğur böceği';

  @override
  String get item_blossom => 'çiçek';

  @override
  String get item_star => 'yıldız';

  @override
  String get item_balloon => 'balon';
}
