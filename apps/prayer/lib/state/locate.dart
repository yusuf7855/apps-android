import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/places.dart';
import '../services/location_service.dart';
import 'providers.dart';

/// Where "use my location" stands.
enum LocateStatus {
  idle,
  locating,

  /// A city was found; it is shown for a moment, then saved.
  found,

  /// The found city is saved (the picker can close).
  picked,
  denied,
  deniedForever,
  disabled,
  notFound,
}

@immutable
class LocateState {
  const LocateState(this.status, {this.place, this.attempt = 0});

  final LocateStatus status;

  /// The city found ([LocateStatus.found], [LocateStatus.picked]).
  final Place? place;

  /// Counts taps on "use my location", so every outcome is a new state.
  final int attempt;

  bool get busy =>
      status == LocateStatus.locating || status == LocateStatus.found;

  @override
  bool operator ==(Object other) =>
      other is LocateState &&
      other.status == status &&
      other.place == place &&
      other.attempt == attempt;

  @override
  int get hashCode => Object.hash(status, place, attempt);
}

/// "Use my location", start to end, outside the widget tree: the system
/// permission dialog pauses and resumes the app, and whatever happens to
/// the picker's widgets meanwhile, the outcome lands here, where the
/// picker (or a new one) reads it. The found city is saved here too.
final locateProvider =
    NotifierProvider.autoDispose<LocateNotifier, LocateState>(
      LocateNotifier.new,
    );

class LocateNotifier extends Notifier<LocateState> {
  /// How long the found city is shown before it is saved.
  static const confirmFor = Duration(milliseconds: 900);

  /// A platform that never answers must not leave a spinner forever.
  static const giveUpAfter = Duration(seconds: 45);

  bool _settingsOpened = false;

  @override
  LocateState build() {
    // Back from the system settings after "open settings": try again.
    final lifecycle = AppLifecycleListener(
      onResume: () {
        if (!_settingsOpened) return;
        _settingsOpened = false;
        unawaited(locate());
      },
    );
    ref.onDispose(lifecycle.dispose);
    return const LocateState(LocateStatus.idle);
  }

  LocationService get _service => ref.read(locationServiceProvider);

  Future<void> locate() async {
    if (state.busy) return;
    final attempt = state.attempt + 1;
    state = LocateState(LocateStatus.locating, attempt: attempt);
    LocateStatus outcome;
    Place? place;
    try {
      final result = await _service.current().timeout(
        giveUpAfter,
        onTimeout: () => const LocationResult(LocationOutcome.notFound),
      );
      if (!ref.mounted) return;
      outcome = switch (result.outcome) {
        LocationOutcome.found => LocateStatus.found,
        LocationOutcome.denied => LocateStatus.denied,
        LocationOutcome.deniedForever => LocateStatus.deniedForever,
        LocationOutcome.disabled => LocateStatus.disabled,
        LocationOutcome.notFound ||
        LocationOutcome.unavailable => LocateStatus.notFound,
      };
      if (outcome == LocateStatus.found) {
        final db = await ref.read(cityDatabaseProvider.future);
        if (!ref.mounted) return;
        final near = db.nearest(result.lat!, result.lng!);
        if (near == null) {
          outcome = LocateStatus.notFound;
        } else {
          // The device's own position (rounded to ~1 km), named after the
          // nearest city and in its time zone.
          double round(double v) => (v * 100).roundToDouble() / 100;
          place = near.copyWith(
            lat: round(result.lat!),
            lng: round(result.lng!),
            fromGps: true,
          );
        }
      }
    } catch (e, st) {
      Log.e('location', e, st);
      if (!ref.mounted) return;
      outcome = LocateStatus.notFound;
    }
    // No place, no coordinates: just what happened.
    unawaited(
      ref.read(analyticsProvider).log('location_result', {
        'outcome': outcome.name,
      }),
    );
    state = LocateState(outcome, place: place, attempt: attempt);
    if (place == null) return;
    await Future<void>.delayed(confirmFor);
    if (!ref.mounted) return;
    try {
      await ref.read(prayerActionsProvider).setPlace(place, source: 'gps');
    } catch (e, st) {
      Log.e('location', e, st);
      if (ref.mounted) {
        state = LocateState(LocateStatus.notFound, attempt: attempt);
      }
      return;
    }
    if (ref.mounted) {
      state = LocateState(LocateStatus.picked, place: place, attempt: attempt);
    }
  }

  /// The system settings (app permission, or location services when they
  /// are off); coming back tries again.
  Future<void> openSettings() async {
    _settingsOpened = true;
    await _service.openSettings();
  }
}
