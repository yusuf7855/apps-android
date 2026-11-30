import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_id.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('id'),
    Locale('pt'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Poffy'**
  String get appTitle;

  /// No description provided for @hubGreeting.
  ///
  /// In en, this message translates to:
  /// **'Let\'s play!'**
  String get hubGreeting;

  /// No description provided for @gameMemory.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get gameMemory;

  /// No description provided for @gameMemorySub.
  ///
  /// In en, this message translates to:
  /// **'Find the pairs'**
  String get gameMemorySub;

  /// No description provided for @gameBalloons.
  ///
  /// In en, this message translates to:
  /// **'Balloon Pop'**
  String get gameBalloons;

  /// No description provided for @gameBalloonsSub.
  ///
  /// In en, this message translates to:
  /// **'Learn the colors'**
  String get gameBalloonsSub;

  /// No description provided for @gameFeed.
  ///
  /// In en, this message translates to:
  /// **'Feed the Animals'**
  String get gameFeed;

  /// No description provided for @gameFeedSub.
  ///
  /// In en, this message translates to:
  /// **'Who eats what?'**
  String get gameFeedSub;

  /// No description provided for @level.
  ///
  /// In en, this message translates to:
  /// **'Level {n}'**
  String level(int n);

  /// No description provided for @great.
  ///
  /// In en, this message translates to:
  /// **'Great job!'**
  String get great;

  /// No description provided for @amazing.
  ///
  /// In en, this message translates to:
  /// **'Amazing!'**
  String get amazing;

  /// No description provided for @wellDone.
  ///
  /// In en, this message translates to:
  /// **'Well done!'**
  String get wellDone;

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get playAgain;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// ICU select on the color id (see lib/game/catalog.dart).
  ///
  /// In en, this message translates to:
  /// **'{color, select, red{Pop the red balloons!} blue{Pop the blue balloons!} yellow{Pop the yellow balloons!} green{Pop the green balloons!} purple{Pop the purple balloons!} orange{Pop the orange balloons!} pink{Pop the pink balloons!} other{Pop the balloons!}}'**
  String popColor(String color);

  /// ICU select on the color id (see lib/game/catalog.dart).
  ///
  /// In en, this message translates to:
  /// **'{color, select, red{This one is red!} blue{This one is blue!} yellow{This one is yellow!} green{This one is green!} purple{This one is purple!} orange{This one is orange!} pink{This one is pink!} other{Look at this color!}}'**
  String thisIsColor(String color);

  /// ICU select on the animal id (see lib/game/catalog.dart).
  ///
  /// In en, this message translates to:
  /// **'{animal, select, rabbit{What does the rabbit eat?} dog{What does the dog eat?} monkey{What does the monkey eat?} cat{What does the cat eat?} bear{What does the bear eat?} panda{What does the panda eat?} mouse{What does the mouse eat?} chick{What does the chick eat?} horse{What does the horse eat?} elephant{What does the elephant eat?} squirrel{What does the squirrel eat?} cow{What does the cow eat?} other{What does it eat?}}'**
  String feedPrompt(String animal);

  /// No description provided for @yum.
  ///
  /// In en, this message translates to:
  /// **'Yummy!'**
  String get yum;

  /// No description provided for @notThat.
  ///
  /// In en, this message translates to:
  /// **'Hmm, not that one!'**
  String get notThat;

  /// No description provided for @parentsTitle.
  ///
  /// In en, this message translates to:
  /// **'For parents'**
  String get parentsTitle;

  /// No description provided for @gateTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask a grown-up'**
  String get gateTitle;

  /// No description provided for @gateBody.
  ///
  /// In en, this message translates to:
  /// **'Enter these numbers: {numbers}'**
  String gateBody(String numbers);

  /// No description provided for @unlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock all games'**
  String get unlockTitle;

  /// No description provided for @unlockBody.
  ///
  /// In en, this message translates to:
  /// **'Every level, every animal and every color. One-time purchase: no subscription, no ads.'**
  String get unlockBody;

  /// No description provided for @unlockCta.
  ///
  /// In en, this message translates to:
  /// **'Unlock for {price}'**
  String unlockCta(String price);

  /// No description provided for @unlocked.
  ///
  /// In en, this message translates to:
  /// **'Everything is unlocked. Thank you!'**
  String get unlocked;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchase'**
  String get restore;

  /// No description provided for @sound.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get sound;

  /// No description provided for @voice.
  ///
  /// In en, this message translates to:
  /// **'Spoken words'**
  String get voice;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacy;

  /// No description provided for @noAdsNote.
  ///
  /// In en, this message translates to:
  /// **'No ads. No data collection. Made with love for little ones.'**
  String get noAdsNote;

  /// No description provided for @locked.
  ///
  /// In en, this message translates to:
  /// **'Ask a grown-up to unlock more'**
  String get locked;

  /// No description provided for @moreSoon.
  ///
  /// In en, this message translates to:
  /// **'New levels are unlocked for grown-ups in the parents area.'**
  String get moreSoon;

  /// No description provided for @animal_lion.
  ///
  /// In en, this message translates to:
  /// **'Lion'**
  String get animal_lion;

  /// No description provided for @animal_cat.
  ///
  /// In en, this message translates to:
  /// **'Cat'**
  String get animal_cat;

  /// No description provided for @animal_dog.
  ///
  /// In en, this message translates to:
  /// **'Dog'**
  String get animal_dog;

  /// No description provided for @animal_rabbit.
  ///
  /// In en, this message translates to:
  /// **'Rabbit'**
  String get animal_rabbit;

  /// No description provided for @animal_bear.
  ///
  /// In en, this message translates to:
  /// **'Bear'**
  String get animal_bear;

  /// No description provided for @animal_panda.
  ///
  /// In en, this message translates to:
  /// **'Panda'**
  String get animal_panda;

  /// No description provided for @animal_monkey.
  ///
  /// In en, this message translates to:
  /// **'Monkey'**
  String get animal_monkey;

  /// No description provided for @animal_frog.
  ///
  /// In en, this message translates to:
  /// **'Frog'**
  String get animal_frog;

  /// No description provided for @animal_cow.
  ///
  /// In en, this message translates to:
  /// **'Cow'**
  String get animal_cow;

  /// No description provided for @animal_fox.
  ///
  /// In en, this message translates to:
  /// **'Fox'**
  String get animal_fox;

  /// No description provided for @animal_tiger.
  ///
  /// In en, this message translates to:
  /// **'Tiger'**
  String get animal_tiger;

  /// No description provided for @animal_koala.
  ///
  /// In en, this message translates to:
  /// **'Koala'**
  String get animal_koala;

  /// No description provided for @animal_chick.
  ///
  /// In en, this message translates to:
  /// **'Chick'**
  String get animal_chick;

  /// No description provided for @animal_penguin.
  ///
  /// In en, this message translates to:
  /// **'Penguin'**
  String get animal_penguin;

  /// No description provided for @animal_elephant.
  ///
  /// In en, this message translates to:
  /// **'Elephant'**
  String get animal_elephant;

  /// No description provided for @animal_unicorn.
  ///
  /// In en, this message translates to:
  /// **'Unicorn'**
  String get animal_unicorn;

  /// No description provided for @animal_owl.
  ///
  /// In en, this message translates to:
  /// **'Owl'**
  String get animal_owl;

  /// No description provided for @animal_hamster.
  ///
  /// In en, this message translates to:
  /// **'Hamster'**
  String get animal_hamster;

  /// No description provided for @animal_mouse.
  ///
  /// In en, this message translates to:
  /// **'Mouse'**
  String get animal_mouse;

  /// No description provided for @animal_horse.
  ///
  /// In en, this message translates to:
  /// **'Horse'**
  String get animal_horse;

  /// No description provided for @animal_giraffe.
  ///
  /// In en, this message translates to:
  /// **'Giraffe'**
  String get animal_giraffe;

  /// No description provided for @animal_zebra.
  ///
  /// In en, this message translates to:
  /// **'Zebra'**
  String get animal_zebra;

  /// No description provided for @animal_turtle.
  ///
  /// In en, this message translates to:
  /// **'Turtle'**
  String get animal_turtle;

  /// No description provided for @animal_octopus.
  ///
  /// In en, this message translates to:
  /// **'Octopus'**
  String get animal_octopus;

  /// No description provided for @animal_whale.
  ///
  /// In en, this message translates to:
  /// **'Whale'**
  String get animal_whale;

  /// No description provided for @animal_bee.
  ///
  /// In en, this message translates to:
  /// **'Bee'**
  String get animal_bee;

  /// No description provided for @animal_butterfly.
  ///
  /// In en, this message translates to:
  /// **'Butterfly'**
  String get animal_butterfly;

  /// No description provided for @animal_ladybug.
  ///
  /// In en, this message translates to:
  /// **'Ladybug'**
  String get animal_ladybug;

  /// No description provided for @animal_squirrel.
  ///
  /// In en, this message translates to:
  /// **'Squirrel'**
  String get animal_squirrel;

  /// No description provided for @color_red.
  ///
  /// In en, this message translates to:
  /// **'red'**
  String get color_red;

  /// No description provided for @color_blue.
  ///
  /// In en, this message translates to:
  /// **'blue'**
  String get color_blue;

  /// No description provided for @color_yellow.
  ///
  /// In en, this message translates to:
  /// **'yellow'**
  String get color_yellow;

  /// No description provided for @color_green.
  ///
  /// In en, this message translates to:
  /// **'green'**
  String get color_green;

  /// No description provided for @color_purple.
  ///
  /// In en, this message translates to:
  /// **'purple'**
  String get color_purple;

  /// No description provided for @color_orange.
  ///
  /// In en, this message translates to:
  /// **'orange'**
  String get color_orange;

  /// No description provided for @color_pink.
  ///
  /// In en, this message translates to:
  /// **'pink'**
  String get color_pink;

  /// No description provided for @num0.
  ///
  /// In en, this message translates to:
  /// **'zero'**
  String get num0;

  /// No description provided for @num1.
  ///
  /// In en, this message translates to:
  /// **'one'**
  String get num1;

  /// No description provided for @num2.
  ///
  /// In en, this message translates to:
  /// **'two'**
  String get num2;

  /// No description provided for @num3.
  ///
  /// In en, this message translates to:
  /// **'three'**
  String get num3;

  /// No description provided for @num4.
  ///
  /// In en, this message translates to:
  /// **'four'**
  String get num4;

  /// No description provided for @num5.
  ///
  /// In en, this message translates to:
  /// **'five'**
  String get num5;

  /// No description provided for @num6.
  ///
  /// In en, this message translates to:
  /// **'six'**
  String get num6;

  /// No description provided for @num7.
  ///
  /// In en, this message translates to:
  /// **'seven'**
  String get num7;

  /// No description provided for @num8.
  ///
  /// In en, this message translates to:
  /// **'eight'**
  String get num8;

  /// No description provided for @num9.
  ///
  /// In en, this message translates to:
  /// **'nine'**
  String get num9;

  /// No description provided for @gameCount.
  ///
  /// In en, this message translates to:
  /// **'Let\'s Count'**
  String get gameCount;

  /// No description provided for @gameCountSub.
  ///
  /// In en, this message translates to:
  /// **'Learn the numbers'**
  String get gameCountSub;

  /// ICU select on the item id (see lib/game/catalog.dart).
  ///
  /// In en, this message translates to:
  /// **'{item, select, apple{How many apples are there?} strawberry{How many strawberries are there?} cookie{How many cookies are there?} fish{How many fish are there?} chick{How many chicks are there?} ladybug{How many ladybugs are there?} blossom{How many flowers are there?} star{How many stars are there?} balloon{How many balloons are there?} other{How many are there?}}'**
  String countPrompt(String item);

  /// No description provided for @countAgain.
  ///
  /// In en, this message translates to:
  /// **'Let\'s count again!'**
  String get countAgain;

  /// No description provided for @countHint.
  ///
  /// In en, this message translates to:
  /// **'Tap them to count'**
  String get countHint;

  /// No description provided for @num10.
  ///
  /// In en, this message translates to:
  /// **'ten'**
  String get num10;

  /// No description provided for @item_apple.
  ///
  /// In en, this message translates to:
  /// **'apples'**
  String get item_apple;

  /// No description provided for @item_strawberry.
  ///
  /// In en, this message translates to:
  /// **'strawberries'**
  String get item_strawberry;

  /// No description provided for @item_cookie.
  ///
  /// In en, this message translates to:
  /// **'cookies'**
  String get item_cookie;

  /// No description provided for @item_fish.
  ///
  /// In en, this message translates to:
  /// **'fish'**
  String get item_fish;

  /// No description provided for @item_chick.
  ///
  /// In en, this message translates to:
  /// **'chicks'**
  String get item_chick;

  /// No description provided for @item_ladybug.
  ///
  /// In en, this message translates to:
  /// **'ladybugs'**
  String get item_ladybug;

  /// No description provided for @item_blossom.
  ///
  /// In en, this message translates to:
  /// **'flowers'**
  String get item_blossom;

  /// No description provided for @item_star.
  ///
  /// In en, this message translates to:
  /// **'stars'**
  String get item_star;

  /// No description provided for @item_balloon.
  ///
  /// In en, this message translates to:
  /// **'balloons'**
  String get item_balloon;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'id',
    'pt',
    'tr',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'id':
      return AppLocalizationsId();
    case 'pt':
      return AppLocalizationsPt();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
