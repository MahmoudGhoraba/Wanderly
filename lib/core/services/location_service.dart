import 'package:geolocator/geolocator.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'location_service.g.dart';

/// Resolves the device position once per app session.
/// Returns null when permission is denied or unavailable.
@Riverpod(keepAlive: true)
Future<Position?> userLocation(UserLocationRef ref) async {
  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    return null;
  }
  try {
    return await Geolocator.getCurrentPosition();
  } catch (_) {
    return null;
  }
}
