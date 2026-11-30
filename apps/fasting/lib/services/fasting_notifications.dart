import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import '../ui/format.dart';

enum FastingAlert { complete, halfway, start }

const kAlertIdBase = 410000;

int alertId(FastingAlert alert) => kAlertIdBase + alert.index;

@immutable
class PlannedAlert {
  const PlannedAlert(this.alert, this.at);

  final FastingAlert alert;
  final DateTime at;

  @override
  bool operator ==(Object other) =>
      other is PlannedAlert && other.alert == alert && other.at == at;

  @override
  int get hashCode => Object.hash(alert, at);

  @override
  String toString() => 'PlannedAlert($alert, $at)';
}

/// What should be pending right now (pure, unit tested):
/// * running fast → "complete" at the goal, optional "halfway" nudge;
/// * otherwise → one "time to fast" reminder when the eating window after
///   the last fast closes. One-off only, so nothing keeps firing for users
///   who stopped using the app.
List<PlannedAlert> planAlerts({
  required Fast? running,
  required Fast? last,
  required FastingPlan plan,
  required FastingProfile profile,
  required DateTime now,
}) {
  final out = <PlannedAlert>[];
  if (running != null) {
    if (profile.notifyHalfway && running.halfway.isAfter(now)) {
      out.add(PlannedAlert(FastingAlert.halfway, running.halfway));
    }
    if (profile.notifyComplete && running.targetEnd.isAfter(now)) {
      out.add(PlannedAlert(FastingAlert.complete, running.targetEnd));
    }
    return out;
  }
  final next = nextFastStart(last, plan);
  if (profile.notifyStart && next != null && next.isAfter(now)) {
    out.add(PlannedAlert(FastingAlert.start, next));
  }
  return out;
}

/// Keeps scheduled notifications in sync with the running fast, the last
/// fast, the plan and the toggles. Every change (start, end, edit, plan,
/// restore, language) cancels and reschedules, debounced.
final fastingNotificationSyncProvider = Provider<void>((ref) {
  Timer? debounce;
  void schedule() {
    debounce?.cancel();
    debounce = Timer(const Duration(milliseconds: 500), () => _sync(ref));
  }

  ref.listen(runningFastProvider, (_, _) => schedule());
  ref.listen(lastFastProvider, (_, _) => schedule());
  ref.listen(activePlanProvider, (_, _) => schedule());
  ref.listen(currentProfileProvider, (_, _) => schedule());
  ref.listen(
    settingsProvider.select((s) => s.localeCode),
    (_, _) => schedule(),
  );
  ref.listen(dataRestoredProvider, (_, _) => schedule());
  ref.onDispose(() => debounce?.cancel());
  schedule();
});

Future<void> _sync(Ref ref) async {
  if (!ref.mounted) return;
  final notifications = ref.read(notificationServiceProvider);
  final running = ref.read(runningFastProvider);
  final plan = ref.read(activePlanProvider);
  final code =
      ref.read(settingsProvider).localeCode ??
      WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  final l10n = lookupAppLocalizations(
    AppLocalizations.supportedLocales.firstWhere(
      (l) => l.languageCode == code,
      orElse: () => const Locale('en'),
    ),
  );
  final alerts = planAlerts(
    running: running,
    last: ref.read(lastFastProvider),
    plan: plan,
    profile: ref.read(currentProfileProvider),
    now: DateTime.now(),
  );

  await notifications.cancelAll();
  for (final a in alerts) {
    final (title, body) = switch (a.alert) {
      FastingAlert.complete => (
        l10n.notifCompleteTitle,
        l10n.notifCompleteBody(formatDuration(l10n, running!.target)),
      ),
      FastingAlert.halfway => (
        l10n.notifHalfwayTitle,
        l10n.notifHalfwayBody(
          formatDuration(l10n, running!.target ~/ 2),
          formatDuration(l10n, running.target - running.target ~/ 2),
        ),
      ),
      FastingAlert.start => (
        l10n.notifStartTitle,
        l10n.notifStartBody(plan.label),
      ),
    };
    await notifications.scheduleOnce(
      id: alertId(a.alert),
      at: a.at,
      title: title,
      body: body,
    );
  }
}
