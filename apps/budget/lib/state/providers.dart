import 'dart:async';
import 'dart:ui';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sembast/sembast.dart';
import 'package:uuid/uuid.dart';

import '../data/models.dart';
import '../data/money.dart';
import '../data/period.dart';

class BudgetRepository {
  BudgetRepository(this._db)
    : entries = DocStore<Entry>(
        _db,
        storeEntries,
        fromMap: Entry.fromMap,
        toMap: (e) => e.toMap(),
      ),
      categories = DocStore<Category>(
        _db,
        storeCategories,
        fromMap: Category.fromMap,
        toMap: (c) => c.toMap(),
      ),
      profile = DocStore<BudgetProfile>(
        _db,
        storeProfile,
        fromMap: BudgetProfile.fromMap,
        toMap: (p) => p.toMap(),
      );

  /// Document stores; all of them are in the encrypted backup.
  static const storeEntries = 'entries';
  static const storeCategories = 'categories';
  static const storeProfile = 'profile';
  static const _me = 'me';

  final LocalDb _db;
  final DocStore<Entry> entries;

  /// Custom categories only (built-ins live in code).
  final DocStore<Category> categories;
  final DocStore<BudgetProfile> profile;

  /// Newest day first, the latest logged first within a day.
  Stream<List<Entry>> watchEntries() => entries.watchAll(
    finder: Finder(
      sortOrders: [SortOrder('day', false), SortOrder('at', false)],
    ),
  );

  /// Custom categories, oldest first.
  Stream<List<Category>> watchCategories() =>
      categories.watchAll(finder: Finder(sortOrders: [SortOrder('createdAt')]));

  Stream<BudgetProfile> watchProfile() =>
      profile.watch(_me).map((p) => p ?? const BudgetProfile());

  Future<BudgetProfile> readProfile() async =>
      await profile.get(_me) ?? const BudgetProfile();

  Future<Entry> add({
    required int amount,
    required DateTime day,
    EntryKind kind = EntryKind.expense,
    String? categoryId,
    String note = '',
    DateTime? at,
  }) async {
    final entry = Entry(
      id: const Uuid().v4(),
      amount: amount,
      day: day,
      createdAt: at ?? DateTime.now(),
      kind: kind,
      categoryId: categoryId,
      note: note,
    );
    await entries.put(entry.id, entry);
    return entry;
  }

  Future<void> save(Entry entry) => entries.put(entry.id, entry);

  Future<void> remove(String id) => entries.delete(id);

  Future<Category> addCategory({
    required String emoji,
    required String name,
    required int color,
    DateTime? at,
  }) async {
    final category = Category(
      id: '$kCustomCategoryPrefix${const Uuid().v4()}',
      emoji: emoji,
      color: color,
      name: name.trim(),
      createdAt: at ?? DateTime.now(),
    );
    await categories.put(category.id, category);
    return category;
  }

  Future<void> saveCategory(Category category) =>
      categories.put(category.id, category);

  /// Removes a custom category; its expenses count as "Other" (and come
  /// back if the category is restored).
  Future<void> removeCategory(String id) => categories.delete(id);

  Future<void> saveProfile(BudgetProfile p) => profile.put(_me, p);

  /// Pins [deviceCurrency] into the profile the first time something is
  /// saved, so a later language or region change never relabels amounts.
  Future<void> ensureCurrency(String deviceCurrency) async {
    final p = await readProfile();
    if (p.currency != null) return;
    await saveProfile(p.copyWith(currency: () => deviceCurrency));
  }

  /// Switches the currency. Amounts are relabelled, not converted: they
  /// keep their face value (12.50 → 12.50), rescaled in one transaction
  /// when the new currency has other minor units (USD cents → whole IDR).
  Future<void> changeCurrency(String code) async {
    final db = _db.database;
    await db.transaction((txn) async {
      final map = await profile.store.record(_me).get(txn);
      final current = map == null
          ? const BudgetProfile()
          : BudgetProfile.fromMap(_me, map);
      final from = currencyDigits(current.currency ?? code);
      final to = currencyDigits(code);
      int rescale(int amount) => rescaleMinor(amount, from, to);
      if (from != to) {
        for (final snap in await entries.store.find(txn)) {
          final e = Entry.fromMap(snap.key, snap.value);
          await entries.store
              .record(e.id)
              .put(txn, e.copyWith(amount: rescale(e.amount)).toMap());
        }
      }
      final next = rescaleProfile(
        current,
        from != to ? rescale : (a) => a,
      ).copyWith(currency: () => code);
      await profile.store.record(_me).put(txn, next.toMap());
    });
  }
}

final budgetRepositoryProvider = Provider<BudgetRepository>(
  (ref) => BudgetRepository(ref.watch(localDbProvider)),
);

// ---------------------------------------------------------------------------
// Profile and money

final profileStreamProvider = StreamProvider<BudgetProfile>(
  (ref) => ref.watch(budgetRepositoryProvider).watchProfile(),
);

/// Current profile (defaults until loaded).
final profileProvider = Provider<BudgetProfile>(
  (ref) => ref.watch(profileStreamProvider).value ?? const BudgetProfile(),
);

/// The device's currency, used until the profile has one.
final deviceCurrencyProvider = Provider<String>((ref) {
  final locale = PlatformDispatcher.instance.locale;
  return defaultCurrencyFor(locale.languageCode, locale.countryCode);
});

final currencyProvider = Provider<String>(
  (ref) =>
      ref.watch(profileProvider).currency ?? ref.watch(deviceCurrencyProvider),
);

/// Minor units per whole unit of the currency (100, or 1 for IDR).
final currencyScaleProvider = Provider<int>(
  (ref) => unitScale(currencyDigits(ref.watch(currencyProvider))),
);

// ---------------------------------------------------------------------------
// Entries and periods

final entriesStreamProvider = StreamProvider<List<Entry>>(
  (ref) => ref.watch(budgetRepositoryProvider).watchEntries(),
);

/// Every entry, newest first.
final allEntriesProvider = Provider<List<Entry>>(
  (ref) => ref.watch(entriesStreamProvider).value ?? const <Entry>[],
);

final entryByIdProvider = Provider.family<Entry?, String>(
  (ref, id) =>
      ref.watch(allEntriesProvider).where((e) => e.id == id).firstOrNull,
);

/// The period today is in.
final currentPeriodProvider = Provider<BudgetPeriod>(
  (ref) => BudgetPeriod.of(
    ref.watch(todayProvider),
    ref.watch(profileProvider).startDay,
  ),
);

/// Totals of any period (deleted categories as "Other").
final periodTotalsProvider = Provider.family<PeriodTotals, BudgetPeriod>(
  (ref, period) => totalsFor(
    ref.watch(allEntriesProvider),
    period,
    known: ref.watch(categoryIdsProvider),
  ),
);

final currentTotalsProvider = Provider<PeriodTotals>(
  (ref) => ref.watch(periodTotalsProvider(ref.watch(currentPeriodProvider))),
);

/// The current period against its budget.
final budgetStatusProvider = Provider<BudgetStatus>((ref) {
  final totals = ref.watch(currentTotalsProvider);
  final period = ref.watch(currentPeriodProvider);
  final profile = ref.watch(profileProvider);
  return budgetStatus(
    base: budgetBase(profile, totals.income),
    spent: totals.spent,
    daysLeft: period.daysLeft(ref.watch(todayProvider)),
    scale: ref.watch(currencyScaleProvider),
    fromIncome: countsFromIncome(profile, totals.income),
  );
});

final spentTodayProvider = Provider<int>(
  (ref) => spentOn(ref.watch(allEntriesProvider), ref.watch(todayProvider)),
);

/// Spent since Monday.
final spentThisWeekProvider = Provider<int>((ref) {
  final today = ref.watch(todayProvider);
  return spentBetween(
    ref.watch(allEntriesProvider),
    Dates.startOfWeek(today),
    today,
  );
});

/// The current period's entries grouped by day, newest first.
final currentDaysProvider = Provider<List<EntryDay>>((ref) {
  final period = ref.watch(currentPeriodProvider);
  return groupByDay(
    ref.watch(allEntriesProvider).where((e) => period.contains(e.day)),
  );
});

/// The entry just saved: Home lights it up and scrolls it above the add
/// button. Cleared after a moment.
final justSavedProvider = NotifierProvider<JustSaved, String?>(JustSaved.new);

class JustSaved extends Notifier<String?> {
  Timer? _clear;

  @override
  String? build() {
    ref.onDispose(() => _clear?.cancel());
    return null;
  }

  void mark(String id) {
    _clear?.cancel();
    state = id;
    _clear = Timer(const Duration(seconds: 3), () => state = null);
  }
}

/// The category used last (the add screen starts with it).
final lastCategoryProvider = Provider<String>((ref) {
  final known = ref.watch(categoryIdsProvider);
  Entry? last;
  for (final e in ref.watch(allEntriesProvider)) {
    if (e.isExpense && (last == null || e.createdAt.isAfter(last.createdAt))) {
      last = e;
    }
  }
  return last == null
      ? kBuiltInCategories.first.id
      : resolveCategory(last.categoryId, known);
});

// ---------------------------------------------------------------------------
// Categories

final customCategoriesStreamProvider = StreamProvider<List<Category>>(
  (ref) => ref.watch(budgetRepositoryProvider).watchCategories(),
);

final customCategoriesProvider = Provider<List<Category>>(
  (ref) => ref.watch(customCategoriesStreamProvider).value ?? const [],
);

/// Built-in categories followed by the user's own.
final allCategoriesProvider = Provider<List<Category>>(
  (ref) => [...kBuiltInCategories, ...ref.watch(customCategoriesProvider)],
);

final categoriesByIdProvider = Provider<Map<String, Category>>(
  (ref) => {for (final c in ref.watch(allCategoriesProvider)) c.id: c},
);

final categoryIdsProvider = Provider<Set<String>>(
  (ref) => ref.watch(categoriesByIdProvider).keys.toSet(),
);

/// Categories for the add screen: the most used over the last 60 days
/// first (ties keep their usual order).
final categoriesByUseProvider = Provider<List<Category>>((ref) {
  final all = ref.watch(allCategoriesProvider);
  final since = Dates.addDays(ref.watch(todayProvider), -60);
  final counts = <String, int>{};
  for (final e in ref.watch(allEntriesProvider)) {
    if (!e.isExpense || e.day.isBefore(since)) continue;
    counts[e.categoryId!] = (counts[e.categoryId!] ?? 0) + 1;
  }
  final order = {for (final (i, c) in all.indexed) c.id: i};
  return [...all]..sort((a, b) {
    final byUse = (counts[b.id] ?? 0).compareTo(counts[a.id] ?? 0);
    return byUse != 0 ? byUse : order[a.id]!.compareTo(order[b.id]!);
  });
});

/// Custom categories without premium (remote config
/// `budget.freeCustomCategories`).
final freeCustomCategoriesProvider = Provider<int>(
  (ref) => ref
      .watch(remoteConfigProvider)
      .value<num>('budget.freeCustomCategories', kDefaultFreeCustomCategories)
      .toInt()
      .clamp(0, 100),
);

final canAddCustomCategoryProvider = Provider<bool>(
  (ref) => canAddCustomCategory(
    customCount: ref.watch(customCategoriesProvider).length,
    free: ref.watch(freeCustomCategoriesProvider),
    premium: ref.watch(premiumUnlockedProvider),
  ),
);

/// Per-category monthly limits are premium; without it they are kept but
/// not shown.
final categoryLimitsProvider = Provider<Map<String, int>>(
  (ref) => ref.watch(premiumUnlockedProvider)
      ? ref.watch(profileProvider).limits
      : const {},
);
