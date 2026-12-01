import 'package:app_core/app_core.dart';
import 'package:sembast/sembast.dart';
import 'package:uuid/uuid.dart';

import 'habit.dart';

/// Local persistence for habits and their daily check-ins.
///
/// Stores (both included in encrypted backups):
/// * `habits` — one document per habit,
/// * `logs` — one document per habit per day: `{h, d, c}`.
class HabitRepository {
  HabitRepository(LocalDb db)
    : _db = db,
      habits = DocStore<Habit>(
        db,
        storeHabits,
        fromMap: Habit.fromMap,
        toMap: (h) => h.toMap(),
      ),
      _logs = db.docs(storeLogs);

  static const storeHabits = 'habits';
  static const storeLogs = 'logs';

  final LocalDb _db;
  final DocStore<Habit> habits;
  final StoreRef<String, Map<String, Object?>> _logs;

  static String newId() => const Uuid().v4();

  static String _logKey(String habitId, String dayKey) => '$habitId|$dayKey';

  Stream<List<Habit>> watchHabits() => habits.watchAll(
    finder: Finder(sortOrders: [SortOrder('order'), SortOrder('createdAt')]),
  );

  Stream<HabitLogs> watchLogs() =>
      _logs.query().onSnapshots(_db.database).map((snaps) {
        final out = <String, Map<String, int>>{};
        for (final s in snaps) {
          final h = s.value['h'];
          final d = s.value['d'];
          final c = s.value['c'];
          if (h is String && d is String && c is num && c > 0) {
            (out[h] ??= {})[d] = c.toInt();
          }
        }
        return out;
      });

  Future<void> save(Habit habit) => habits.put(habit.id, habit);

  Future<int> nextOrder() async {
    final all = await habits.getAll();
    return all.isEmpty
        ? 0
        : all.map((h) => h.order).reduce((a, b) => a > b ? a : b) + 1;
  }

  Future<void> delete(String habitId) => _db.database.transaction((txn) async {
    await habits.store.record(habitId).delete(txn);
    await _logs.delete(
      txn,
      finder: Finder(filter: Filter.equals('h', habitId)),
    );
  });

  /// Puts a deleted habit back with its check-ins ([counts]: day key →
  /// count), as they were (undo).
  Future<void> restore(Habit habit, Map<String, int> counts) =>
      _db.database.transaction((txn) async {
        await habits.store.record(habit.id).put(txn, habit.toMap());
        for (final MapEntry(key: day, value: count) in counts.entries) {
          if (count <= 0) continue;
          await _logs.record(_logKey(habit.id, day)).put(txn, {
            'h': habit.id,
            'd': day,
            'c': count,
          });
        }
      });

  Future<void> setCount(String habitId, DateTime day, int count) async {
    final dayKey = Dates.dayKey(day);
    final record = _logs.record(_logKey(habitId, dayKey));
    if (count <= 0) {
      await record.delete(_db.database);
    } else {
      await record.put(_db.database, {'h': habitId, 'd': dayKey, 'c': count});
    }
  }

  Future<void> reorder(List<Habit> ordered) => habits.putAll({
    for (var i = 0; i < ordered.length; i++)
      ordered[i].id: ordered[i].copyWith(order: i),
  });
}
