import 'package:geolocator/geolocator.dart';

class LocationPermissionDeniedForeverException implements Exception {
  final String message;

  const LocationPermissionDeniedForeverException(this.message);

  @override
  String toString() => message;
}

class LocationServiceDisabledException implements Exception {
  final String message;

  const LocationServiceDisabledException(this.message);

  @override
  String toString() => message;
}

class LocationService {
  Future<Position> getCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      throw const LocationServiceDisabledException('خدمة الموقع غير مفعلة');
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();

      if (permission == LocationPermission.denied) {
        throw Exception('تم رفض إذن الوصول للموقع');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationPermissionDeniedForeverException(
        'إذن الموقع مرفوض نهائياً، فعّله من إعدادات التطبيق',
      );
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
  }

  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  /// Calculates straight-line distance in meters between two coordinates.
  double distanceBetweenMeters({
    required double startLatitude,
    required double startLongitude,
    required double endLatitude,
    required double endLongitude,
  }) {
    return Geolocator.distanceBetween(
      startLatitude,
      startLongitude,
      endLatitude,
      endLongitude,
    );
  }
}
