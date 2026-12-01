import 'compass_sensors.dart';

/// No compass in a browser: the Qibla page shows the bearing on a still
/// dial.
CompassSensors createPlatformCompassSensors() => NoopCompassSensors();
