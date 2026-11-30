// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Poffy';

  @override
  String get hubGreeting => 'Let\'s play!';

  @override
  String get gameMemory => 'Memory';

  @override
  String get gameMemorySub => 'Find the pairs';

  @override
  String get gameBalloons => 'Balloon Pop';

  @override
  String get gameBalloonsSub => 'Learn the colors';

  @override
  String get gameFeed => 'Feed the Animals';

  @override
  String get gameFeedSub => 'Who eats what?';

  @override
  String level(int n) {
    return 'Level $n';
  }

  @override
  String get great => 'Great job!';

  @override
  String get amazing => 'Amazing!';

  @override
  String get wellDone => 'Well done!';

  @override
  String get playAgain => 'Again';

  @override
  String get next => 'Next';

  @override
  String get home => 'Home';

  @override
  String popColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'red': 'Pop the red balloons!',
      'blue': 'Pop the blue balloons!',
      'yellow': 'Pop the yellow balloons!',
      'green': 'Pop the green balloons!',
      'purple': 'Pop the purple balloons!',
      'orange': 'Pop the orange balloons!',
      'pink': 'Pop the pink balloons!',
      'other': 'Pop the balloons!',
    });
    return '$_temp0';
  }

  @override
  String thisIsColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'red': 'This one is red!',
      'blue': 'This one is blue!',
      'yellow': 'This one is yellow!',
      'green': 'This one is green!',
      'purple': 'This one is purple!',
      'orange': 'This one is orange!',
      'pink': 'This one is pink!',
      'other': 'Look at this color!',
    });
    return '$_temp0';
  }

  @override
  String feedPrompt(String animal) {
    String _temp0 = intl.Intl.selectLogic(animal, {
      'rabbit': 'What does the rabbit eat?',
      'dog': 'What does the dog eat?',
      'monkey': 'What does the monkey eat?',
      'cat': 'What does the cat eat?',
      'bear': 'What does the bear eat?',
      'panda': 'What does the panda eat?',
      'mouse': 'What does the mouse eat?',
      'chick': 'What does the chick eat?',
      'horse': 'What does the horse eat?',
      'elephant': 'What does the elephant eat?',
      'squirrel': 'What does the squirrel eat?',
      'cow': 'What does the cow eat?',
      'other': 'What does it eat?',
    });
    return '$_temp0';
  }

  @override
  String get yum => 'Yummy!';

  @override
  String get notThat => 'Hmm, not that one!';

  @override
  String get parentsTitle => 'For parents';

  @override
  String get gateTitle => 'Ask a grown-up';

  @override
  String gateBody(String numbers) {
    return 'Enter these numbers: $numbers';
  }

  @override
  String get unlockTitle => 'Unlock all games';

  @override
  String get unlockBody =>
      'Every level, every animal and every color. One-time purchase: no subscription, no ads.';

  @override
  String unlockCta(String price) {
    return 'Unlock for $price';
  }

  @override
  String get unlocked => 'Everything is unlocked. Thank you!';

  @override
  String get restore => 'Restore purchase';

  @override
  String get sound => 'Sound effects';

  @override
  String get voice => 'Spoken words';

  @override
  String get language => 'Language';

  @override
  String get privacy => 'Privacy policy';

  @override
  String get noAdsNote =>
      'No ads. No data collection. Made with love for little ones.';

  @override
  String get locked => 'Ask a grown-up to unlock more';

  @override
  String get moreSoon =>
      'New levels are unlocked for grown-ups in the parents area.';

  @override
  String get animal_lion => 'Lion';

  @override
  String get animal_cat => 'Cat';

  @override
  String get animal_dog => 'Dog';

  @override
  String get animal_rabbit => 'Rabbit';

  @override
  String get animal_bear => 'Bear';

  @override
  String get animal_panda => 'Panda';

  @override
  String get animal_monkey => 'Monkey';

  @override
  String get animal_frog => 'Frog';

  @override
  String get animal_cow => 'Cow';

  @override
  String get animal_fox => 'Fox';

  @override
  String get animal_tiger => 'Tiger';

  @override
  String get animal_koala => 'Koala';

  @override
  String get animal_chick => 'Chick';

  @override
  String get animal_penguin => 'Penguin';

  @override
  String get animal_elephant => 'Elephant';

  @override
  String get animal_unicorn => 'Unicorn';

  @override
  String get animal_owl => 'Owl';

  @override
  String get animal_hamster => 'Hamster';

  @override
  String get animal_mouse => 'Mouse';

  @override
  String get animal_horse => 'Horse';

  @override
  String get animal_giraffe => 'Giraffe';

  @override
  String get animal_zebra => 'Zebra';

  @override
  String get animal_turtle => 'Turtle';

  @override
  String get animal_octopus => 'Octopus';

  @override
  String get animal_whale => 'Whale';

  @override
  String get animal_bee => 'Bee';

  @override
  String get animal_butterfly => 'Butterfly';

  @override
  String get animal_ladybug => 'Ladybug';

  @override
  String get animal_squirrel => 'Squirrel';

  @override
  String get color_red => 'red';

  @override
  String get color_blue => 'blue';

  @override
  String get color_yellow => 'yellow';

  @override
  String get color_green => 'green';

  @override
  String get color_purple => 'purple';

  @override
  String get color_orange => 'orange';

  @override
  String get color_pink => 'pink';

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
  String get gameCount => 'Let\'s Count';

  @override
  String get gameCountSub => 'Learn the numbers';

  @override
  String countPrompt(String item) {
    String _temp0 = intl.Intl.selectLogic(item, {
      'apple': 'How many apples are there?',
      'strawberry': 'How many strawberries are there?',
      'cookie': 'How many cookies are there?',
      'fish': 'How many fish are there?',
      'chick': 'How many chicks are there?',
      'ladybug': 'How many ladybugs are there?',
      'blossom': 'How many flowers are there?',
      'star': 'How many stars are there?',
      'balloon': 'How many balloons are there?',
      'other': 'How many are there?',
    });
    return '$_temp0';
  }

  @override
  String get countAgain => 'Let\'s count again!';

  @override
  String get countHint => 'Tap them to count';

  @override
  String get num10 => 'ten';

  @override
  String get item_apple => 'apples';

  @override
  String get item_strawberry => 'strawberries';

  @override
  String get item_cookie => 'cookies';

  @override
  String get item_fish => 'fish';

  @override
  String get item_chick => 'chicks';

  @override
  String get item_ladybug => 'ladybugs';

  @override
  String get item_blossom => 'flowers';

  @override
  String get item_star => 'stars';

  @override
  String get item_balloon => 'balloons';
}
