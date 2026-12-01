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
  /// How long to wait for a fresh fix from the platform's preferred
  /// provider (Google's fused provider on most Android phones).
  static const fixTimeout = Duration(seconds: 15);

  /// Android fallback straight through the system LocationManager (its
  /// network provider), for phones whose fused provider gives nothing —
  /// seen on a Xiaomi with its own network-location service.
  static const managerTimeout = Duration(seconds: 15);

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
      // A recent position the phone already has is instant and is all a
      // city needs; otherwise ask for a real fix. A phone whose location
      // was just turned on has none (seen on a real Xiaomi, where the app
      // then never asked a provider at all).
      final position =
          await _lastKnown() ?? await _fix(_settings()) ?? await _managerFix();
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

  Future<Position?> _lastKnown() async {
    try {
      final last = await Geolocator.getLastKnownPosition();
      if (last == null) return null;
      // Hours old is fine for a city; days old (a trip) is not.
      final age = DateTime.now().difference(last.timestamp);
      return age < const Duration(hours: 6) ? last : null;
    } catch (e, st) {
      Log.e('location', e, st);
      return null;
    }
  }

  /// Balanced accuracy: network and, when needed, satellites. "Low" can
  /// mean passive only on some phones and never produce a fix.
  LocationSettings _settings() =>
      defaultTargetPlatform == TargetPlatform.android
      ? AndroidSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: fixTimeout,
        )
      : AppleSettings(
          accuracy: LocationAccuracy.reduced,
          timeLimit: fixTimeout,
        );

  Future<Position?> _fix(LocationSettings settings) async {
    try {
      return await Geolocator.getCurrentPosition(locationSettings: settings)
          .timeout(fixTimeout + const Duration(seconds: 2));
    } catch (e, st) {
      Log.e('location', e, st);
      return null;
    }
  }

  Future<Position?> _managerFix() async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return Geolocator.getLastKnownPosition();
    }
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: AndroidSettings(
          accuracy: LocationAccuracy.medium,
          forceLocationManager: true,
          timeLimit: managerTimeout,
        ),
      ).timeout(managerTimeout + const Duration(seconds: 2));
    } catch (e, st) {
      Log.e('location', e, st);
      return Geolocator.getLastKnownPosition(forceAndroidLocationManager: true)
          .catchError((Object _) => null);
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
