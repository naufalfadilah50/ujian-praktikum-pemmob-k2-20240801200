import 'package:geolocator/geolocator.dart';

/// Result returned when capturing laboratory GPS coordinates.
class LocationResult {
  final double latitude;
  final double longitude;
  final bool isFallback;

  const LocationResult({
    required this.latitude,
    required this.longitude,
    this.isFallback = false,
  });
}

/// Location Based Service (LBS) using `geolocator` with campus fallback coordinates.
class LocationService {
  /// Default campus fallback coordinates when GPS/permission is unavailable.
  static const double fallbackLatitude = -6.1754;
  static const double fallbackLongitude = 106.8272;

  Future<LocationResult> getCurrentLabLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationResult(
          latitude: fallbackLatitude,
          longitude: fallbackLongitude,
          isFallback: true,
        );
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const LocationResult(
          latitude: fallbackLatitude,
          longitude: fallbackLongitude,
          isFallback: true,
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );

      return LocationResult(
        latitude: double.parse(position.latitude.toStringAsFixed(6)),
        longitude: double.parse(position.longitude.toStringAsFixed(6)),
        isFallback: false,
      );
    } catch (_) {
      return const LocationResult(
        latitude: fallbackLatitude,
        longitude: fallbackLongitude,
        isFallback: true,
      );
    }
  }
}
