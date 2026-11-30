import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';

/// 3D art (Microsoft Fluent Emoji, MIT) bundled in assets/art/.
String art(String name) => 'assets/art/$name.webp';

/// Animals used by the memory game, in unlock order (first ones are free).
const kMemoryAnimals = [
  'lion', 'cat', 'dog', 'rabbit', 'bear', 'panda', 'monkey', 'frog', //
  'fox', 'tiger', 'koala', 'chick', 'penguin', 'elephant', 'unicorn', 'owl',
];

@immutable
class MemoryLevel {
  const MemoryLevel(this.columns, this.rows);
  final int columns;
  final int rows;
  int get pairs => columns * rows ~/ 2;
}

const kMemoryLevels = [
  MemoryLevel(2, 2),
  MemoryLevel(2, 3),
  MemoryLevel(2, 4),
  MemoryLevel(3, 4),
  MemoryLevel(4, 4),
];

/// Levels playable without the one-time unlock.
const kFreeMemoryLevels = 3;

@immutable
class FeedPair {
  const FeedPair(this.animal, this.food);
  final String animal;
  final String food;
}

/// Who eats what. Foods are unique, so distractors are never also correct.
const kFeedPairs = [
  FeedPair('rabbit', 'carrot'),
  FeedPair('dog', 'bone'),
  FeedPair('monkey', 'banana'),
  FeedPair('cat', 'fish'),
  FeedPair('bear', 'honey'),
  FeedPair('panda', 'bamboo'),
  FeedPair('mouse', 'cheese'),
  FeedPair('chick', 'corn'),
  FeedPair('horse', 'apple'),
  FeedPair('elephant', 'peanuts'),
  FeedPair('squirrel', 'chestnut'),
  FeedPair('cow', 'herb'),
];

const kFreeFeedPairs = 4;

@immutable
class BalloonColor {
  const BalloonColor(this.id, this.color, this.light);
  final String id;
  final Color color;
  final Color light;
}

const kBalloonColors = [
  BalloonColor('red', Color(0xFFF23D4F), Color(0xFFFF8A94)),
  BalloonColor('blue', Color(0xFF2F7BFF), Color(0xFF8DB8FF)),
  BalloonColor('yellow', Color(0xFFFFC21A), Color(0xFFFFE58A)),
  BalloonColor('green', Color(0xFF27C15A), Color(0xFF8DEBA8)),
  BalloonColor('purple', Color(0xFF9B4DFF), Color(0xFFCDA6FF)),
  BalloonColor('orange', Color(0xFFFF7A1A), Color(0xFFFFB680)),
  BalloonColor('pink', Color(0xFFFF4FB0), Color(0xFFFFA3D6)),
];

const kFreeBalloonColors = 3;

String animalName(AppLocalizations l10n, String id) => switch (id) {
  'lion' => l10n.animal_lion,
  'cat' => l10n.animal_cat,
  'dog' => l10n.animal_dog,
  'rabbit' => l10n.animal_rabbit,
  'bear' => l10n.animal_bear,
  'panda' => l10n.animal_panda,
  'monkey' => l10n.animal_monkey,
  'frog' => l10n.animal_frog,
  'cow' => l10n.animal_cow,
  'fox' => l10n.animal_fox,
  'tiger' => l10n.animal_tiger,
  'koala' => l10n.animal_koala,
  'chick' => l10n.animal_chick,
  'penguin' => l10n.animal_penguin,
  'elephant' => l10n.animal_elephant,
  'unicorn' => l10n.animal_unicorn,
  'owl' => l10n.animal_owl,
  'hamster' => l10n.animal_hamster,
  'mouse' => l10n.animal_mouse,
  'horse' => l10n.animal_horse,
  'giraffe' => l10n.animal_giraffe,
  'zebra' => l10n.animal_zebra,
  'turtle' => l10n.animal_turtle,
  'octopus' => l10n.animal_octopus,
  'whale' => l10n.animal_whale,
  'bee' => l10n.animal_bee,
  'butterfly' => l10n.animal_butterfly,
  'ladybug' => l10n.animal_ladybug,
  'squirrel' => l10n.animal_squirrel,
  _ => id,
};

String colorName(AppLocalizations l10n, String id) => switch (id) {
  'red' => l10n.color_red,
  'blue' => l10n.color_blue,
  'yellow' => l10n.color_yellow,
  'green' => l10n.color_green,
  'purple' => l10n.color_purple,
  'orange' => l10n.color_orange,
  'pink' => l10n.color_pink,
  _ => id,
};

/// Things to count (art name → localized plural noun via [countItemName]).
const kCountItems = [
  'apple', 'strawberry', 'cookie', 'fish', 'chick', 'ladybug', 'blossom', //
  'star', 'balloon',
];

/// Highest number without the one-time unlock / with it.
const kFreeCountMax = 5;
const kFullCountMax = 10;

String countItemName(AppLocalizations l10n, String id) => switch (id) {
  'apple' => l10n.item_apple,
  'strawberry' => l10n.item_strawberry,
  'cookie' => l10n.item_cookie,
  'fish' => l10n.item_fish,
  'chick' => l10n.item_chick,
  'ladybug' => l10n.item_ladybug,
  'blossom' => l10n.item_blossom,
  'star' => l10n.item_star,
  'balloon' => l10n.item_balloon,
  _ => id,
};

String numberWord(AppLocalizations l10n, int n) => switch (n) {
  0 => l10n.num0,
  1 => l10n.num1,
  2 => l10n.num2,
  3 => l10n.num3,
  4 => l10n.num4,
  5 => l10n.num5,
  6 => l10n.num6,
  7 => l10n.num7,
  8 => l10n.num8,
  9 => l10n.num9,
  _ => l10n.num10,
};
