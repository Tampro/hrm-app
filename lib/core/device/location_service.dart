import 'package:geolocator/geolocator.dart';

import '../../features/attendance/data/attendance_models.dart';

/// Current position for clock-in/out. Never blocks the punch: no permission,
/// location off or a slow fix answer null and the punch goes out as MANUAL.
abstract class LocationService {
  Future<ClockLocation?> current();
}

class GeolocatorLocationService implements LocationService {
  GeolocatorLocationService({this.timeout = const Duration(seconds: 8)});

  final Duration timeout;

  @override
  Future<ClockLocation?> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        return null;
      }
      final p = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(accuracy: LocationAccuracy.high, timeLimit: timeout),
      );
      return ClockLocation(latitude: p.latitude, longitude: p.longitude, accuracyM: p.accuracy);
    } catch (_) {
      return null;
    }
  }
}
