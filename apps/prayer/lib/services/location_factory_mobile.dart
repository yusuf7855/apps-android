import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import 'location_service.dart';

LocationService createPlatformLocationService() =>
    defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS
    ? GeolocatorLocationService()
    : NoopLocationService();

/// Coarse, one-shot position through package:geolocator. A city needs
/// nothing finer (prayer times move by a minute every ~15 km).
class GeolocatorLocationService extends LocationService {
  /// How long to wait for a fresh fix before falling back to the last
  /// known position.
  static const fixTimeout = Duration(seconds: 10);

  @override
  Future<LocationResult> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationResult(LocationOutcome.disabled);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      switch (permission) {
        case LocationPermission.denied:
          return const LocationResult(LocationOutcome.denied);
        case LocationPermission.deniedForever:
          return const LocationResult(LocationOutcome.deniedForever);
        case LocationPermission.unableToDetermine:
          return const LocationResult(LocationOutcome.unavailable);
        case LocationPermission.whileInUse:
        case LocationPermission.always:
          break;
      }
      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.low,
            timeLimit: fixTimeout,
          ),
        ).timeout(fixTimeout + const Duration(seconds: 2));
      } catch (e, st) {
        // No fix in time (indoors, emulator, airplane mode): the last
        // known position is good enough to name a city.
        Log.e('location', e, st);
        position = await Geolocator.getLastKnownPosition();
      }
      if (position == null) {
        return const LocationResult(LocationOutcome.notFound);
      }
      return LocationResult(
        LocationOutcome.found,
        lat: position.latitude,
        lng: position.longitude,
      );
    } on PermissionDeniedException catch (e, st) {
      Log.e('location', e, st);
      return const LocationResult(LocationOutcome.denied);
    } on LocationServiceDisabledException catch (e, st) {
      Log.e('location', e, st);
      return const LocationResult(LocationOutcome.disabled);
    } catch (e, st) {
      Log.e('location', e, st);
      return const LocationResult(LocationOutcome.notFound);
    }
  }

  @override
  Future<void> openSettings() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        await Geolocator.openLocationSettings();
      } else {
        await Geolocator.openAppSettings();
      }
    } catch (e, st) {
      Log.e('location', e, st);
    }
  }
}
