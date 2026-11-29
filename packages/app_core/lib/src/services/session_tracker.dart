import '../storage/kv_store.dart';
import '../utils/dates.dart';

/// Counts sessions and install age. A new session starts on cold start or
/// after the app spent [sessionTimeout] in the background.
class SessionTracker {
  SessionTracker(this._kv, {this.sessionTimeout = const Duration(minutes: 30)});

  static const _countKey = 'session_count';
  static const _firstOpenKey = 'first_open';

  final KvStore _kv;
  final Duration sessionTimeout;
  DateTime? _backgroundedAt;

  int get sessionCount => _kv.getInt(_countKey) ?? 0;

  DateTime get firstOpen => _kv.getDate(_firstOpenKey) ?? DateTime.now();

  bool get isFirstSession => sessionCount <= 1;

  int daysSinceInstall({DateTime? now}) =>
      Dates.daysBetween(firstOpen, now ?? DateTime.now());

  Future<void> startSession() async {
    if (!_kv.contains(_firstOpenKey)) {
      await _kv.set(_firstOpenKey, DateTime.now());
    }
    await _kv.increment(_countKey);
  }

  void onBackground() => _backgroundedAt = DateTime.now();

  /// Returns how long the app was in the background (zero if unknown) and
  /// starts a new session if that exceeded [sessionTimeout].
  Future<({Duration away, bool newSession})> onForeground() async {
    final since = _backgroundedAt;
    _backgroundedAt = null;
    if (since == null) return (away: Duration.zero, newSession: false);
    final away = DateTime.now().difference(since);
    final isNew = away >= sessionTimeout;
    if (isNew) await startSession();
    return (away: away, newSession: isNew);
  }
}
