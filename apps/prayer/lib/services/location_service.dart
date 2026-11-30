import 'location_factory_web.dart'
    if (dart.library.io) 'location_factory_mobile.dart';

/// What a one-shot location request gave.
enum LocationOutcome {
  found,

  /// The user said no (ask again later is possible).
  denied,

  /// "Don't ask again": only the system settings can change it.
  deniedForever,

  /// Location services are off on the device.
  disabled,

  /// No location on this platform (web, tests) or it timed out.
  unavailable,
}

class LocationResult {
  const LocationResult(this.outcome, {this.lat, this.lng});

  final LocationOutcome outcome;
  final double? lat;
  final double? lng;
}

/// One coarse position, asked for only when the user taps "use my
/// location" (the app works fully with a city picked by hand).
abstract class LocationService {
  Future<LocationResult> current();

  /// Opens the system settings (after "don't ask again" or with location
  /// services off).
  Future<void> openSettings();
}

class NoopLocationService implements LocationService {
  @override
  Future<LocationResult> current() async =>
      const LocationResult(LocationOutcome.unavailable);

  @override
  Future<void> openSettings() async {}
}

LocationService createLocationService() => createPlatformLocationService();
