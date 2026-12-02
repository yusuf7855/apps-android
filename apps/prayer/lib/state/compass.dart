import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/compass.dart';
import '../data/geomag.dart';
import '../services/compass_sensors.dart';
import 'providers.dart';

enum CompassStatus {
  /// Listening; no reading yet.
  waiting,
  live,

  /// No compass here (web, no magnetometer, sensors silent): the page
  /// shows the bearing on a still dial.
  unavailable,
}

@immutable
class CompassState {
  const CompassState({
    required this.status,
    this.heading,
    this.declination = 0,
    this.calibrate = false,
    this.disturbed = false,
    this.tilted = false,
  });

  final CompassStatus status;

  /// Where the phone's top edge points, degrees from true north.
  final double? heading;

  /// Magnetic declination added to the magnetometer's heading (degrees).
  final double declination;

  /// The magnetometer still needs a figure-8 (raw iOS readings).
  final bool calibrate;

  /// The field is far from the Earth's: something magnetic is near.
  final bool disturbed;

  /// Held too upright for a reliable heading.
  final bool tilted;

  bool get live => status == CompassStatus.live && heading != null;
}

/// The magnetometer and accelerometer (tests override it).
final compassSensorsProvider = Provider<CompassSensors>(
  (_) => createCompassSensors(),
);

/// The live heading while the Qibla page is open: smoothed,
/// tilt-compensated, corrected to true north for the chosen place.
final compassProvider =
    NotifierProvider.autoDispose<CompassNotifier, CompassState>(
      CompassNotifier.new,
    );

class CompassNotifier extends Notifier<CompassState> {
  /// No reading this long after opening: no usable compass.
  static const silence = Duration(seconds: 3);

  /// Low-pass weight of each new reading (~20 readings a second).
  static const smoothing = 0.18;

  Vec3? _gravity;
  Vec3? _magnetic;
  final _iron = HardIronCalibrator();
  late bool _raw;
  late double _declination;

  @override
  CompassState build() {
    final sensors = ref.watch(compassSensorsProvider);
    final place = ref.watch(profileProvider.select((p) => p.place));
    _raw = sensors.rawMagnetometer;
    _declination = place == null
        ? 0
        : Geomag.declination(
            place.lat,
            place.lng,
            year: Geomag.decimalYear(ref.read(clockProvider)()),
          );
    if (!sensors.isSupported) {
      return CompassState(
        status: CompassStatus.unavailable,
        declination: _declination,
      );
    }
    final sub = sensors.samples().listen(
      _onSample,
      onError: (Object e) {
        if (ref.mounted) {
          state = CompassState(
            status: CompassStatus.unavailable,
            declination: _declination,
          );
        }
      },
    );
    final timer = Timer(silence, () {
      if (ref.mounted && state.status == CompassStatus.waiting) {
        state = CompassState(
          status: CompassStatus.unavailable,
          declination: _declination,
        );
      }
    });
    ref.onDispose(() {
      timer.cancel();
      unawaited(sub.cancel());
    });
    return CompassState(
      status: CompassStatus.waiting,
      declination: _declination,
    );
  }

  void _onSample(CompassSample sample) {
    if (!ref.mounted) return;
    var m = sample.magnetic;
    if (_raw) {
      _iron.add(m);
      m = _iron.correct(m);
    }
    final g = _gravity =
        _gravity?.toward(sample.gravity, smoothing) ?? sample.gravity;
    final field = _magnetic = _magnetic?.toward(m, smoothing) ?? m;
    final magneticHeading = tiltCompensatedHeading(g, field);
    final disturbed = fieldLooksDisturbed(field);
    state = CompassState(
      status: CompassStatus.live,
      heading: magneticHeading == null
          ? state.heading
          : normalizeDegrees(magneticHeading + _declination),
      declination: _declination,
      calibrate: (_raw && !_iron.ready) || disturbed,
      disturbed: disturbed,
      tilted: flatness(g) < 0.55,
    );
  }
}
