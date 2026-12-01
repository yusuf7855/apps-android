import '../data/compass.dart';
import 'compass_factory_web.dart'
    if (dart.library.io) 'compass_factory_mobile.dart';

/// One reading of both sensors, in the phone's frame.
class CompassSample {
  const CompassSample(this.gravity, this.magnetic);

  /// Accelerometer (m/s²): points up when the phone lies flat.
  final Vec3 gravity;

  /// Magnetometer (µT).
  final Vec3 magnetic;
}

/// The magnetometer and accelerometer behind an interface: the plugin on
/// phones, nothing on the web and in tests.
abstract class CompassSensors {
  /// Whether this platform has the sensors at all (a phone may still lack
  /// a magnetometer: then [samples] fails or stays silent).
  bool get isSupported;

  /// Readings for as long as someone listens.
  Stream<CompassSample> samples();

  /// iOS gives raw (uncalibrated) magnetometer readings that need a
  /// hard-iron correction; Android's are calibrated.
  bool get rawMagnetometer => false;
}

class NoopCompassSensors implements CompassSensors {
  @override
  bool get isSupported => false;

  @override
  bool get rawMagnetometer => false;

  @override
  Stream<CompassSample> samples() => const Stream.empty();
}

CompassSensors createCompassSensors() => createPlatformCompassSensors();
