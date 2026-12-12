import 'dart:async';

import 'package:geolocator/geolocator.dart';

/// Why a GPS fix could not be obtained.
enum LocationFailure { serviceDisabled, denied, deniedForever, timeout, other }

class LocationException implements Exception {
  final LocationFailure reason;

  const LocationException(this.reason);

  @override
  String toString() => 'LocationException($reason)';
}

/// A plain GPS fix (no plugin types leak into the UI / tests).
class GeoFix {
  final double latitude;
  final double longitude;

  /// Horizontal accuracy in metres.
  final double accuracy;
  final double? altitude;

  const GeoFix({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    this.altitude,
  });
}

/// Thin wrapper around `geolocator` (LAB 13). The screen only talks to this
/// class, so widget tests replace it with a fake (override the low-level
/// methods; [fetch] keeps the real permission flow).
class LocationService {
  const LocationService();

  /// Is GPS / location switched on in the phone settings?
  Future<bool> isServiceEnabled() => Geolocator.isLocationServiceEnabled();

  Future<LocationPermission> checkPermission() => Geolocator.checkPermission();

  Future<LocationPermission> requestPermission() =>
      Geolocator.requestPermission();

  Future<GeoFix> getCurrentPosition() async {
    final p = await Geolocator.getCurrentPosition(
      // Old lab text: desiredAccuracy: LocationAccuracy.high (deprecated).
      // Current API: the same options live in LocationSettings.
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
    return GeoFix(
      latitude: p.latitude,
      longitude: p.longitude,
      accuracy: p.accuracy,
      altitude: p.altitude,
    );
  }

  /// Opens the system Location (GPS) screen. False when not supported (web).
  Future<bool> openLocationSettings() async {
    try {
      return await Geolocator.openLocationSettings();
    } catch (_) {
      return false;
    }
  }

  /// Opens the settings page of this app (where the user can re-enable
  /// a permission that was denied forever).
  Future<bool> openAppSettings() async {
    try {
      return await Geolocator.openAppSettings();
    } catch (_) {
      return false;
    }
  }

  /// The whole flow: GPS on? -> permission -> position.
  /// Throws [LocationException]; never anything else.
  Future<GeoFix> fetch() async {
    try {
      if (!await isServiceEnabled()) {
        throw const LocationException(LocationFailure.serviceDisabled);
      }
      var permission = await checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        throw const LocationException(LocationFailure.deniedForever);
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.unableToDetermine) {
        throw const LocationException(LocationFailure.denied);
      }
      return await getCurrentPosition();
    } on LocationException {
      rethrow;
    } on TimeoutException {
      throw const LocationException(LocationFailure.timeout);
    } on LocationServiceDisabledException {
      throw const LocationException(LocationFailure.serviceDisabled);
    } on PermissionDeniedException {
      throw const LocationException(LocationFailure.denied);
    } catch (_) {
      throw const LocationException(LocationFailure.other);
    }
  }
}
