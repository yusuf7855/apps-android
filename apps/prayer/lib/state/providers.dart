import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast.dart';

import '../data/calc/prayer_times.dart';
import '../data/high_latitude.dart';
import '../data/hijri.dart';
import '../data/models.dart';
import '../data/places.dart';
import '../data/suggest.dart';
import '../data/verses.dart';
import '../services/location_service.dart';

/// Document stores of the app; all of them are in the encrypted backup.
class PrayerRepository {
  PrayerRepository(LocalDb db)
    : profile = DocStore<PrayerProfile>(
        db,
        storeProfile,
        fromMap: (_, m) => PrayerProfile.fromMap(m),
        toMap: (p) => p.toMap(),
      ),
      favorites = DocStore<Favorite>(
        db,
        storeFavorites,
        fromMap: Favorite.fromMap,
        toMap: (f) => f.toMap(),
      ),
      recents = DocStore<RecentPlace?>(
        db,
        storeRecents,
        fromMap: RecentPlace.fromMap,
        toMap: (r) => r!.toMap(),
      );

  static const storeProfile = 'prayer_profile';
  static const storeFavorites = 'favorites';
  static const storeRecents = 'recent_places';
  static const _me = 'me';

  /// How many recent places the picker keeps.
  static const maxRecents = 6;

  final DocStore<PrayerProfile> profile;
  final DocStore<Favorite> favorites;
  final DocStore<RecentPlace?> recents;

  Stream<PrayerProfile> watchProfile() =>
      profile.watch(_me).map((p) => p ?? const PrayerProfile());

  Future<PrayerProfile> loadProfile() async =>
      await profile.get(_me) ?? const PrayerProfile();

  Future<void> saveProfile(PrayerProfile p) => profile.put(_me, p);

  Stream<List<Favorite>> watchFavorites() => favorites.watchAll(
    finder: Finder(sortOrders: [SortOrder('savedAt', false)]),
  );

  Future<void> addFavorite(String ref, DateTime at) =>
      favorites.put(ref, Favorite(ref: ref, savedAt: at));

  Future<void> removeFavorite(String ref) => favorites.delete(ref);

  Stream<List<RecentPlace>> watchRecents() => recents
      .watchAll(finder: Finder(sortOrders: [SortOrder('usedAt', false)]))
      .map((list) => [for (final r in list) ?r]);

  Future<void> addRecent(Place place, DateTime at) async {
    await recents.put(place.key, RecentPlace(place: place, usedAt: at));
    final all = await recents.getAll(
      finder: Finder(sortOrders: [SortOrder('usedAt', false)]),
    );
    for (final old in all.skip(maxRecents)) {
      if (old != null) await recents.delete(old.place.key);
    }
  }
}

final prayerRepositoryProvider = Provider<PrayerRepository>(
  (ref) => PrayerRepository(ref.watch(localDbProvider)),
);

/// The time source (tests and store screenshots fix "now").
final clockProvider = Provider<DateTime Function()>((_) => DateTime.now);

/// Location behind an interface (no plugin on the web or in tests).
final locationServiceProvider = Provider<LocationService>(
  (_) => createLocationService(),
);

// ---------------------------------------------------------------------------
// Profile

final profileStreamProvider = StreamProvider<PrayerProfile>(
  (ref) => ref.watch(prayerRepositoryProvider).watchProfile(),
);

/// The current profile (defaults until the database has answered).
final profileProvider = Provider<PrayerProfile>(
  (ref) => ref.watch(profileStreamProvider).value ?? const PrayerProfile(),
);

final profileLoadedProvider = Provider<bool>(
  (ref) => ref.watch(profileStreamProvider).hasValue,
);

/// The app's language: the one picked, else the app's default (Turkish),
/// else the device's.
final languageProvider = Provider<String>(
  (ref) =>
      ref.watch(preferredLocaleProvider)?.languageCode ??
      PlatformDispatcher.instance.locale.languageCode,
);

final mealLanguageProvider = Provider<MealLanguage>(
  (ref) => ref.watch(profileProvider).mealFor(ref.watch(languageProvider)),
);

/// The chosen place's name in the app language.
final placeNameProvider = Provider<String?>((ref) {
  final place = ref.watch(profileProvider.select((p) => p.place));
  return place?.nameIn(ref.watch(languageProvider));
});

// ---------------------------------------------------------------------------
// Assets

final cityDatabaseProvider = FutureProvider<CityDatabase>((ref) async {
  // Not cached by the bundle: the parsed database is what's kept.
  final text = await rootBundle.loadString(
    'assets/data/cities.tsv',
    cache: false,
  );
  // Off the UI thread on phones (compute runs inline on the web).
  return compute(CityDatabase.parse, text);
});

/// The phone's region as a hint for city suggestions: its locale's country
/// ("TR" from tr-TR) and its time zone. Tests override it.
final deviceRegionProvider = FutureProvider<({String? country, String? zone})>(
  (ref) async => (
    country: PlatformDispatcher.instance.locale.countryCode,
    zone: await deviceTimeZone(),
  ),
);

/// Cities the picker offers before anything is typed (null while the
/// database loads).
final citySuggestionsProvider = Provider<CitySuggestions?>((ref) {
  final db = ref.watch(cityDatabaseProvider).value;
  if (db == null) return null;
  final region = ref.watch(deviceRegionProvider).value;
  return citySuggestions(
    db,
    language: ref.watch(languageProvider),
    localeCountry: region?.country,
    zone: region?.zone,
  );
});

final verseBookProvider = FutureProvider<VerseBook>((ref) async {
  final text = await rootBundle.loadString(
    'assets/data/verses.json',
    cache: false,
  );
  return VerseBook.parse(text);
});

// ---------------------------------------------------------------------------
// Time

/// "Now", refreshed at every minute boundary and when the app comes back
/// to the foreground (the countdown ticks on its own, every second).
final minuteProvider = NotifierProvider<MinuteNotifier, DateTime>(
  MinuteNotifier.new,
);

class MinuteNotifier extends Notifier<DateTime> {
  Timer? _timer;

  @override
  DateTime build() {
    final clock = ref.watch(clockProvider);
    final lifecycle = AppLifecycleListener(onResume: refresh);
    ref.onDispose(() {
      _timer?.cancel();
      lifecycle.dispose();
    });
    final now = clock();
    _arm(now);
    return now;
  }

  void _arm(DateTime now) {
    _timer?.cancel();
    final wait =
        const Duration(minutes: 1) -
        Duration(seconds: now.second, milliseconds: now.millisecond) +
        const Duration(milliseconds: 50);
    _timer = Timer(wait, refresh);
  }

  /// Re-reads the clock (e.g. when a countdown reaches zero).
  void refresh() {
    if (!ref.mounted) return;
    final now = ref.read(clockProvider)();
    state = now;
    _arm(now);
  }
}

/// Times for the chosen place (null before a place is chosen).
final calculatorProvider = Provider<PrayerCalculator?>((ref) {
  final profile = ref.watch(profileProvider);
  final place = profile.place;
  if (place == null) return null;
  return PrayerCalculator(
    place,
    profile.calc,
    highLatitudeCountries: kHighLatitudeCountries,
  );
});

/// The city's calendar date now.
final cityDateProvider = Provider<DateTime>((ref) {
  final now = ref.watch(minuteProvider);
  final calc = ref.watch(calculatorProvider);
  return calc?.dateAt(now) ?? Dates.dateOnly(now);
});

final todayTimesProvider = Provider<PrayerDay?>((ref) {
  final calc = ref.watch(calculatorProvider);
  return calc?.day(ref.watch(cityDateProvider));
});

final currentPrayerProvider = Provider<PrayerAt?>((ref) {
  final calc = ref.watch(calculatorProvider);
  return calc?.current(ref.watch(minuteProvider));
});

final nextPrayerProvider = Provider<PrayerAt?>((ref) {
  final calc = ref.watch(calculatorProvider);
  return calc?.next(ref.watch(minuteProvider));
});

final ramadanProvider = Provider<RamadanStatus>(
  (ref) => RamadanStatus.at(ref.watch(cityDateProvider)),
);

final hijriProvider = Provider<HijriDate>(
  (ref) => HijriDate.of(
    ref.watch(cityDateProvider),
    adjustment: ref.watch(profileProvider.select((p) => p.hijriAdjustment)),
  ),
);

// ---------------------------------------------------------------------------
// Verses

final favoritesStreamProvider = StreamProvider<List<Favorite>>(
  (ref) => ref.watch(prayerRepositoryProvider).watchFavorites(),
);

final favoritesProvider = Provider<List<Favorite>>(
  (ref) => ref.watch(favoritesStreamProvider).value ?? const [],
);

final favoriteRefsProvider = Provider<Set<String>>(
  (ref) => {for (final f in ref.watch(favoritesProvider)) f.ref},
);

const kDefaultFreeFavorites = 10;

/// Favourites without premium (remote: prayer.freeFavorites).
final freeFavoritesProvider = Provider<int>(
  (ref) => ref
      .watch(remoteConfigProvider)
      .value('prayer.freeFavorites', kDefaultFreeFavorites),
);

/// Today's verse (the Ramadan-day verse during Ramadan).
final todayVerseProvider = Provider<Verse?>((ref) {
  final book = ref.watch(verseBookProvider).value;
  if (book == null) return null;
  final ramadan = ref.watch(ramadanProvider);
  if (ramadan.isRamadan) return book.ramadanDay(ramadan.day!);
  return book.forDay(ref.watch(cityDateProvider));
});

final recentPlacesProvider = StreamProvider<List<RecentPlace>>(
  (ref) => ref.watch(prayerRepositoryProvider).watchRecents(),
);

// ---------------------------------------------------------------------------
// Actions

enum FavoriteResult { added, removed, limit }

/// Everything that changes the profile or the favourites.
class PrayerActions {
  PrayerActions(this.ref);

  final Ref ref;

  PrayerRepository get _repo => ref.read(prayerRepositoryProvider);
  DateTime get _now => ref.read(clockProvider)();

  Future<PrayerProfile> _current() => _repo.loadProfile();

  Future<void> update(PrayerProfile Function(PrayerProfile) change) async =>
      _repo.saveProfile(change(await _current()));

  /// Picks the place; the first time also the method for the app language.
  Future<void> setPlace(Place place, {required String source}) async {
    final profile = await _current();
    final first = profile.place == null;
    await _repo.saveProfile(
      profile.copyWith(
        place: place,
        calc: first
            ? profile.calc.copyWith(
                method: CalcMethodX.defaultFor(ref.read(languageProvider)),
              )
            : null,
      ),
    );
    await _repo.addRecent(place.copyWith(fromGps: false), _now);
    unawaited(
      ref.read(analyticsProvider).log('place_selected', {
        'source': source,
        'first': first,
      }),
    );
  }

  Future<void> setCalc(CalcSettings calc) =>
      update((p) => p.copyWith(calc: calc));

  Future<void> setNotifications(NotificationPrefs prefs) =>
      update((p) => p.copyWith(notifications: prefs));

  Future<FavoriteResult> toggleFavorite(String verseRef) async {
    final refs = ref.read(favoriteRefsProvider);
    if (refs.contains(verseRef)) {
      await _repo.removeFavorite(verseRef);
      return FavoriteResult.removed;
    }
    final premium = ref.read(premiumUnlockedProvider);
    if (!premium && refs.length >= ref.read(freeFavoritesProvider)) {
      return FavoriteResult.limit;
    }
    await _repo.addFavorite(verseRef, _now);
    return FavoriteResult.added;
  }
}

final prayerActionsProvider = Provider<PrayerActions>(PrayerActions.new);
