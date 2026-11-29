import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/dates.dart';

/// The current calendar day. Rolls over at midnight and when the app comes
/// back to the foreground on a new day (timers don't run while suspended),
/// so "today" screens never show yesterday's data.
final todayProvider = NotifierProvider<TodayNotifier, DateTime>(
  TodayNotifier.new,
);

class TodayNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    final tomorrow = Dates.addDays(Dates.today(now), 1);
    final timer = Timer(
      tomorrow.difference(now) + const Duration(seconds: 1),
      ref.invalidateSelf,
    );
    final lifecycle = AppLifecycleListener(
      onResume: () {
        if (!Dates.isSameDay(state, DateTime.now())) ref.invalidateSelf();
      },
    );
    ref.onDispose(() {
      timer.cancel();
      lifecycle.dispose();
    });
    return Dates.today(now);
  }
}
