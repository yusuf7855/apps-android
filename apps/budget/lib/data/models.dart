import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';

import 'period.dart';

// ---------------------------------------------------------------------------
// Entries

enum EntryKind { expense, income }

/// Longest note an entry keeps.
const kMaxNoteLength = 80;

/// One expense or income. [amount] is in minor units of the profile's
/// currency (cents, kuruş…; whole rupiah for IDR), never a double.
@immutable
class Entry {
  Entry({
    required this.id,
    required int amount,
    required DateTime day,
    required this.createdAt,
    this.kind = EntryKind.expense,
    String? categoryId,
    String note = '',
  }) : amount = math.max(0, amount),
       day = Dates.dateOnly(day),
       categoryId = kind == EntryKind.income
           ? null
           : (categoryId ?? kOtherCategoryId),
       note = _clip(note.trim(), kMaxNoteLength);

  final String id;
  final int amount;

  /// The calendar day it counts for (local midnight). Can be a past day.
  final DateTime day;

  /// When it was logged; orders a day's entries.
  final DateTime createdAt;
  final EntryKind kind;

  /// A built-in or `c-…` custom category id; null for income.
  final String? categoryId;
  final String note;

  bool get isExpense => kind == EntryKind.expense;

  bool get isIncome => kind == EntryKind.income;

  String get dayKey => Dates.dayKey(day);

  bool get hasNote => note.isNotEmpty;

  Entry copyWith({
    int? amount,
    DateTime? day,
    EntryKind? kind,
    String? Function()? categoryId,
    String? note,
  }) => Entry(
    id: id,
    amount: amount ?? this.amount,
    day: day ?? this.day,
    createdAt: createdAt,
    kind: kind ?? this.kind,
    categoryId: categoryId == null ? this.categoryId : categoryId(),
    note: note ?? this.note,
  );

  Map<String, Object?> toMap() => {
    'amount': amount,
    'kind': kind.name,
    'category': categoryId,
    'note': note,
    'day': dayKey,
    'at': createdAt.millisecondsSinceEpoch,
  };

  static Entry fromMap(String id, Map<String, Object?> m) {
    final dayKey = m['day'] as String?;
    final at = DateTime.fromMillisecondsSinceEpoch(
      (m['at'] as num?)?.toInt() ?? 0,
    );
    return Entry(
      id: id,
      amount: (m['amount'] as num?)?.toInt() ?? 0,
      day: dayKey != null && RegExp(r'^\d{8}$').hasMatch(dayKey)
          ? Dates.parseDayKey(dayKey)
          : at,
      createdAt: at,
      kind: m['kind'] == EntryKind.income.name
          ? EntryKind.income
          : EntryKind.expense,
      categoryId: m['category'] as String?,
      note: m['note'] as String? ?? '',
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Entry &&
      other.id == id &&
      other.amount == amount &&
      other.day == day &&
      other.createdAt == createdAt &&
      other.kind == kind &&
      other.categoryId == categoryId &&
      other.note == note;

  @override
  int get hashCode =>
      Object.hash(id, amount, day, createdAt, kind, categoryId, note);

  @override
  String toString() =>
      'Entry($id, ${kind.name} $amount on $dayKey, $categoryId'
      '${hasNote ? ', "$note"' : ''})';
}

String _clip(String s, int max) => s.length > max ? s.substring(0, max) : s;

/// Newest day first; within a day, the latest logged first.
int compareEntries(Entry a, Entry b) {
  final byDay = b.day.compareTo(a.day);
  return byDay != 0 ? byDay : b.createdAt.compareTo(a.createdAt);
}

// ---------------------------------------------------------------------------
// Categories

/// What an expense was for. Built-ins have their names in the ARB files;
/// custom ones carry [name].
@immutable
class Category {
  const Category({
    required this.id,
    required this.emoji,
    required this.color,
    this.name,
    this.createdAt,
  });

  final String id;
  final String emoji;

  /// ARGB.
  final int color;

  /// Custom categories only.
  final String? name;
  final DateTime? createdAt;

  bool get isCustom => id.startsWith(kCustomCategoryPrefix);

  Category copyWith({String? emoji, int? color, String? name}) => Category(
    id: id,
    emoji: emoji ?? this.emoji,
    color: color ?? this.color,
    name: name ?? this.name,
    createdAt: createdAt,
  );

  Map<String, Object?> toMap() => {
    'emoji': emoji,
    'color': color,
    'name': name,
    'createdAt': createdAt?.millisecondsSinceEpoch,
  };

  static Category fromMap(String id, Map<String, Object?> m) {
    final created = (m['createdAt'] as num?)?.toInt();
    return Category(
      id: id,
      emoji: m['emoji'] as String? ?? '🏷️',
      color: (m['color'] as num?)?.toInt() ?? kCategoryColors.first,
      name: _clip((m['name'] as String? ?? '').trim(), kMaxCategoryNameLength),
      createdAt: created == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(created),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Category &&
      other.id == id &&
      other.emoji == emoji &&
      other.color == color &&
      other.name == name &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(id, emoji, color, name, createdAt);

  @override
  String toString() => 'Category($id, $emoji, $name)';
}

const kCustomCategoryPrefix = 'c-';
const kMaxCategoryNameLength = 24;

/// Expenses whose category is gone (a deleted custom one) count here.
const kOtherCategoryId = 'other';

const kBuiltInCategories = <Category>[
  Category(id: 'food', emoji: '🍽️', color: 0xFFF97316),
  Category(id: 'groceries', emoji: '🛒', color: 0xFF22C55E),
  Category(id: 'transport', emoji: '🚌', color: 0xFF3B82F6),
  Category(id: 'home', emoji: '🏠', color: 0xFF8B5CF6),
  Category(id: 'bills', emoji: '💡', color: 0xFFEAB308),
  Category(id: 'shopping', emoji: '🛍️', color: 0xFFEC4899),
  Category(id: 'health', emoji: '💊', color: 0xFFEF4444),
  Category(id: 'fun', emoji: '🎉', color: 0xFF06B6D4),
  Category(id: 'coffee', emoji: '☕', color: 0xFFB45309),
  Category(id: kOtherCategoryId, emoji: '📦', color: 0xFF64748B),
];

/// Colours offered for a custom category.
const kCategoryColors = <int>[
  0xFF10B981, 0xFF0EA5E9, 0xFF6366F1, 0xFFA855F7, 0xFFF43F5E, 0xFFF59E0B, //
  0xFF84CC16, 0xFF14B8A6, 0xFFD946EF, 0xFFFB923C, 0xFF78716C, 0xFF0F766E,
];

/// Emoji offered for a custom category.
const kCategoryEmojis = <String>[
  '🏋️', '🐶', '🎁', '✈️', '🚗', '⛽', '📚', '🎓', '👶', '💇', //
  '🍔', '🍺', '🎮', '🎬', '📱', '💻', '👕', '🧾', '💳', '🏥',
  '🌱', '🧸', '🏖️', '💼',
];

/// Custom categories without premium (remote config
/// `budget.freeCustomCategories`).
const kDefaultFreeCustomCategories = 3;

/// The category an expense counts under: its own, or "Other" when it was
/// deleted.
String resolveCategory(String? id, Set<String> known) =>
    id != null && known.contains(id) ? id : kOtherCategoryId;

// ---------------------------------------------------------------------------
// Profile

const kDefaultReminderMinutes = 21 * 60;

/// Currency, budget, period start, reminder and per-category limits. A
/// document (not KvStore), so it is part of backups.
@immutable
class BudgetProfile {
  const BudgetProfile({
    this.currency,
    this.budget = 0,
    this.startDay = kMinStartDay,
    this.incomeBased = false,
    this.reminderOn = false,
    this.reminderMinutes = kDefaultReminderMinutes,
    this.limits = const {},
  });

  /// ISO 4217 code; null until the first save picks the device's.
  final String? currency;

  /// Monthly budget in minor units; 0 = none.
  final int budget;

  /// The day of the month a period starts on (payday), 1–28.
  final int startDay;

  /// "Remaining" counts down from the period's income instead of the
  /// budget (when there is income).
  final bool incomeBased;

  final bool reminderOn;

  /// Minutes after midnight for the evening reminder.
  final int reminderMinutes;

  /// Monthly limit per category id, minor units (premium).
  final Map<String, int> limits;

  bool get hasBudget => budget > 0;

  BudgetProfile copyWith({
    String? Function()? currency,
    int? budget,
    int? startDay,
    bool? incomeBased,
    bool? reminderOn,
    int? reminderMinutes,
    Map<String, int>? limits,
  }) => BudgetProfile(
    currency: currency == null ? this.currency : currency(),
    budget: budget ?? this.budget,
    startDay: startDay ?? this.startDay,
    incomeBased: incomeBased ?? this.incomeBased,
    reminderOn: reminderOn ?? this.reminderOn,
    reminderMinutes: reminderMinutes ?? this.reminderMinutes,
    limits: limits ?? this.limits,
  );

  /// The profile with [limit] for [categoryId] (null or 0 removes it).
  BudgetProfile withLimit(String categoryId, int? limit) => copyWith(
    limits: {
      for (final e in limits.entries)
        if (e.key != categoryId) e.key: e.value,
      if (limit != null && limit > 0) categoryId: limit,
    },
  );

  Map<String, Object?> toMap() => {
    'currency': currency,
    'budget': budget,
    'startDay': startDay,
    'incomeBased': incomeBased,
    'reminderOn': reminderOn,
    'reminderMinutes': reminderMinutes,
    'limits': limits,
  };

  static BudgetProfile fromMap(String _, Map<String, Object?> m) {
    final rawLimits = m['limits'];
    return BudgetProfile(
      currency: m['currency'] as String?,
      budget: math.max(0, (m['budget'] as num?)?.toInt() ?? 0),
      startDay: ((m['startDay'] as num?)?.toInt() ?? kMinStartDay).clamp(
        kMinStartDay,
        kMaxStartDay,
      ),
      incomeBased: m['incomeBased'] == true,
      reminderOn: m['reminderOn'] == true,
      reminderMinutes:
          ((m['reminderMinutes'] as num?)?.toInt() ?? kDefaultReminderMinutes)
              .clamp(0, 24 * 60 - 1),
      limits: {
        if (rawLimits is Map)
          for (final e in rawLimits.entries)
            if (e.value is num && (e.value as num) > 0)
              '${e.key}': (e.value as num).toInt(),
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BudgetProfile &&
      other.currency == currency &&
      other.budget == budget &&
      other.startDay == startDay &&
      other.incomeBased == incomeBased &&
      other.reminderOn == reminderOn &&
      other.reminderMinutes == reminderMinutes &&
      mapEquals(other.limits, limits);

  @override
  int get hashCode => Object.hash(
    currency,
    budget,
    startDay,
    incomeBased,
    reminderOn,
    reminderMinutes,
    Object.hashAllUnordered(limits.entries.map((e) => '${e.key}=${e.value}')),
  );
}

/// The profile's amounts relabelled for a currency with [toDigits] decimal
/// places (see `rescaleMinor`): budget and limits keep their face value.
BudgetProfile rescaleProfile(
  BudgetProfile p,
  int Function(int amount) rescale,
) => p.copyWith(
  budget: rescale(p.budget),
  limits: {for (final e in p.limits.entries) e.key: rescale(e.value)},
);

// ---------------------------------------------------------------------------
// Totals

/// What one period (or its first days) adds up to.
@immutable
class PeriodTotals {
  const PeriodTotals({
    required this.period,
    required this.spent,
    required this.income,
    required this.byCategory,
    required this.expenses,
  });

  final BudgetPeriod period;
  final int spent;
  final int income;

  /// Spent per category id (deleted categories as "Other").
  final Map<String, int> byCategory;

  /// Number of expenses.
  final int expenses;

  /// Categories by amount, largest first.
  List<CategoryTotal> get categories =>
      [
        for (final e in byCategory.entries)
          if (e.value > 0) CategoryTotal(e.key, e.value),
      ]..sort((a, b) {
        final byAmount = b.amount.compareTo(a.amount);
        return byAmount != 0 ? byAmount : a.categoryId.compareTo(b.categoryId);
      });

  CategoryTotal? get biggest {
    final list = categories;
    return list.isEmpty ? null : list.first;
  }
}

@immutable
class CategoryTotal {
  const CategoryTotal(this.categoryId, this.amount);

  final String categoryId;
  final int amount;

  @override
  bool operator ==(Object other) =>
      other is CategoryTotal &&
      other.categoryId == categoryId &&
      other.amount == amount;

  @override
  int get hashCode => Object.hash(categoryId, amount);

  @override
  String toString() => 'CategoryTotal($categoryId, $amount)';
}

/// Totals of [period] from its entries, up to and including [until] when
/// given (to compare the same days of two periods).
PeriodTotals totalsFor(
  Iterable<Entry> entries,
  BudgetPeriod period, {
  required Set<String> known,
  DateTime? until,
}) {
  var spent = 0;
  var income = 0;
  var count = 0;
  final byCategory = <String, int>{};
  final last = until == null ? null : Dates.dateOnly(until);
  for (final e in entries) {
    if (!period.contains(e.day)) continue;
    if (last != null && e.day.isAfter(last)) continue;
    if (e.isIncome) {
      income += e.amount;
      continue;
    }
    spent += e.amount;
    count++;
    final id = resolveCategory(e.categoryId, known);
    byCategory[id] = (byCategory[id] ?? 0) + e.amount;
  }
  return PeriodTotals(
    period: period,
    spent: spent,
    income: income,
    byCategory: byCategory,
    expenses: count,
  );
}

/// Spending per period for [periods] (same order).
List<int> spentPerPeriod(Iterable<Entry> entries, List<BudgetPeriod> periods) {
  if (periods.isEmpty) return const [];
  final index = {for (final (i, p) in periods.indexed) p.key: i};
  final startDay = periods.first.startDay;
  final out = List<int>.filled(periods.length, 0);
  for (final e in entries) {
    if (!e.isExpense) continue;
    final i = index[BudgetPeriod.of(e.day, startDay).key];
    if (i != null) out[i] += e.amount;
  }
  return out;
}

/// Spent on [day].
int spentOn(Iterable<Entry> entries, DateTime day) =>
    spentBetween(entries, day, day);

/// Spent from [first] to [last], both days included.
int spentBetween(Iterable<Entry> entries, DateTime first, DateTime last) {
  final from = Dates.dateOnly(first);
  final to = Dates.dateOnly(last);
  return entries
      .where((e) => e.isExpense && !e.day.isBefore(from) && !e.day.isAfter(to))
      .fold(0, (sum, e) => sum + e.amount);
}

/// Whether "remaining" counts down from the period's income: the user
/// chose that and there is some (else the monthly budget stands in).
bool countsFromIncome(BudgetProfile profile, int periodIncome) =>
    profile.incomeBased && periodIncome > 0;

/// What "remaining" counts down from: the period's income when the user
/// chose that and there is some, else the monthly budget (0 = none).
int budgetBase(BudgetProfile profile, int periodIncome) =>
    countsFromIncome(profile, periodIncome) ? periodIncome : profile.budget;

/// Where the current period stands against its budget.
@immutable
class BudgetStatus {
  const BudgetStatus({
    required this.base,
    required this.spent,
    required this.daysLeft,
    required this.perDay,
    this.fromIncome = false,
  });

  /// The budget (or income) counted down from; 0 = none.
  final int base;

  /// [base] is the period's income, not the monthly budget: labels say
  /// "income", never "budget".
  final bool fromIncome;
  final int spent;

  /// Days left in the period, today included.
  final int daysLeft;

  /// What can be spent per day for the rest of the period without going
  /// over (0 when over budget or without one).
  final int perDay;

  bool get hasBudget => base > 0;

  int get remaining => base - spent;

  bool get over => hasBudget && spent > base;

  /// Spent ÷ budget (can pass 1).
  double get progress => base <= 0 ? 0 : spent / base;
}

/// The budget status for [spent] of [base] with [daysLeft] days to go.
/// The daily allowance is rounded down to whole currency units ([scale]
/// minor units) once it is at least one unit, so it never promises more
/// than is left.
BudgetStatus budgetStatus({
  required int base,
  required int spent,
  required int daysLeft,
  required int scale,
  bool fromIncome = false,
}) {
  final remaining = base - spent;
  var perDay = 0;
  if (base > 0 && remaining > 0 && daysLeft > 0) {
    perDay = remaining ~/ daysLeft;
    if (perDay >= scale) perDay = perDay ~/ scale * scale;
  }
  return BudgetStatus(
    base: base,
    spent: spent,
    daysLeft: daysLeft,
    perDay: perDay,
    fromIncome: fromIncome && base > 0,
  );
}

/// Spending of a period against the one before.
@immutable
class PeriodComparison {
  const PeriodComparison({
    required this.current,
    required this.previous,
    required this.sameDays,
  });

  final int current;
  final int previous;

  /// Only the first days of both periods were compared (the current
  /// period is still running).
  final bool sameDays;

  /// Relative change (−0.12 = 12% less); null without a previous period
  /// to compare with.
  double? get change => previous <= 0 ? null : (current - previous) / previous;
}

/// [period]'s spending against the previous period's: for the running
/// period only up to the same day (day 16 against the first 16 days of the
/// last one), else whole periods.
PeriodComparison comparePeriods(
  Iterable<Entry> entries,
  BudgetPeriod period,
  DateTime today, {
  required Set<String> known,
}) {
  final running = period.contains(today);
  final prev = period.previous;
  final elapsed = period.daysElapsed(today);
  final until = running
      ? Dates.addDays(prev.start, math.min(elapsed, prev.days) - 1)
      : null;
  return PeriodComparison(
    current: totalsFor(entries, period, known: known, until: today).spent,
    previous: totalsFor(entries, prev, known: known, until: until).spent,
    sameDays: running,
  );
}

/// Average spent per day of [period] so far (all its days once over).
int averagePerDay(int spent, BudgetPeriod period, DateTime today) {
  final days = period.daysElapsed(today);
  return days <= 0 ? 0 : (spent / days).round();
}

/// One day's entries, latest first.
@immutable
class EntryDay {
  const EntryDay(this.day, this.entries);

  final DateTime day;
  final List<Entry> entries;

  String get key => Dates.dayKey(day);

  int get spent =>
      entries.where((e) => e.isExpense).fold(0, (s, e) => s + e.amount);

  int get income =>
      entries.where((e) => e.isIncome).fold(0, (s, e) => s + e.amount);
}

/// [entries] grouped by day, newest day first.
List<EntryDay> groupByDay(Iterable<Entry> entries) {
  final sorted = [...entries]..sort(compareEntries);
  final days = <EntryDay>[];
  for (final e in sorted) {
    if (days.isEmpty || days.last.key != e.dayKey) {
      days.add(EntryDay(e.day, [e]));
    } else {
      days.last.entries.add(e);
    }
  }
  return days;
}

/// Whether a custom category can be added: premium, or fewer than [free]
/// custom ones so far.
bool canAddCustomCategory({
  required int customCount,
  required int free,
  required bool premium,
}) => premium || customCount < free;
