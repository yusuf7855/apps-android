import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../data/compass.dart';
import 'compass_sensors.dart';

CompassSensors createPlatformCompassSensors() =>
    defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS
    ? PlusCompassSensors()
    : NoopCompassSensors();

/// sensors_plus: the accelerometer and the magnetometer at UI rate, paired
/// (each magnetometer reading with the latest accelerometer one).
class PlusCompassSensors implements CompassSensors {
  @override
  bool get isSupported => true;

  @override
  bool get rawMagnetometer => defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Stream<CompassSample> samples() {
    late StreamController<CompassSample> out;
    StreamSubscription<AccelerometerEvent>? accel;
    StreamSubscription<MagnetometerEvent>? mag;
    Vec3? gravity;
    out = StreamController<CompassSample>(
      onListen: () {
        accel = accelerometerEventStream(
          samplingPeriod: SensorInterval.uiInterval,
        ).listen((e) => gravity = Vec3(e.x, e.y, e.z), onError: out.addError);
        mag = magnetometerEventStream(samplingPeriod: SensorInterval.uiInterval)
            .listen((e) {
              final g = gravity;
              if (g != null) out.add(CompassSample(g, Vec3(e.x, e.y, e.z)));
            }, onError: out.addError);
      },
      onCancel: () async {
        await accel?.cancel();
        await mag?.cancel();
      },
    );
    return out.stream;
  }
}
