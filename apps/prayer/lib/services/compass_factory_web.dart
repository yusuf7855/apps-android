import 'dart:async';
import 'dart:math' as math;

import 'package:adhan_dart/adhan_dart.dart' as adhan;
import 'package:app_core/app_core.dart';

import '../data/compass.dart';
import '../data/geomag.dart';
import '../demo.dart';
import 'compass_sensors.dart';

/// No compass in a browser: the Qibla page shows the bearing on a still
/// dial. Demo (screenshot) builds hold a phone that faces the Qibla of
/// the demo city, so the live compass can be shown.
CompassSensors createPlatformCompassSensors() =>
    Env.isDemo ? _DemoCompassSensors() : NoopCompassSensors();

class _DemoCompassSensors implements CompassSensors {
  @override
  bool get isSupported => true;

  @override
  bool get rawMagnetometer => false;

  @override
  Stream<CompassSample> samples() {
    final place = DemoSetup.forDevice().place;
    final bearing = adhan.Qibla.qibla(adhan.Coordinates(place.lat, place.lng));
    final declination = Geomag.declination(
      place.lat,
      place.lng,
      year: Geomag.decimalYear(DateTime.now()),
    );
    // A flat phone whose top edge points at the Qibla (magnetic heading),
    // in a field of 20 µT north and 40 µT down.
    final h = (bearing - declination) * math.pi / 180;
    final sample = CompassSample(
      const Vec3(0, 0, 9.81),
      Vec3(-20 * math.sin(h), 20 * math.cos(h), -40),
    );
    return Stream.periodic(const Duration(milliseconds: 60), (_) => sample);
  }
}
