import 'location_factory_web.dart'
    if (dart.library.io) 'location_factory_mobile.dart';

/// What a one-shot location request gave.
enum LocationOutcome {
  found,

  /// The user said no (asking again is possible).
  denied,

  /// "Don't ask again": only the system settings can change it.
  deniedForever,

  /// Location services are off on the device.
  disabled,

  /// Allowed, but no position came in time (and none was known).
  notFound,

  /// No location on this platform.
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
  /// Whether "use my location" is offered at all.
  bool get isSupported => true;

  Future<LocationResult> current();

  /// Opens the system settings (after "don't ask again" or with location
  /// services off).
  Future<void> openSettings();
}

class NoopLocationService extends LocationService {
  @override
  bool get isSupported => false;

  @override
  Future<LocationResult> current() async =>
      const LocationResult(LocationOutcome.unavailable);

  @override
  Future<void> openSettings() async {}
}

/// Demo/screenshot web builds: a position in the demo city after a short
/// "search", so the first-run flow can be shown end to end.
class DemoLocationService extends LocationService {
  DemoLocationService(this.lat, this.lng);

  final double lat;
  final double lng;

  @override
  Future<LocationResult> current() async {
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    return LocationResult(LocationOutcome.found, lat: lat, lng: lng);
  }

  @override
  Future<void> openSettings() async {}
}

LocationService createLocationService() => createPlatformLocationService();
