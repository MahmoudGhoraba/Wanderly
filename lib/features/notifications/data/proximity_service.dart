import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wanderly/core/services/notification_service.dart';
import 'package:wanderly/shared/models/place_model.dart';

part 'proximity_service.g.dart';

const double _kProximityRadius = 2000.0; // metres
const double _kMinRating = 4.5;

@Riverpod(keepAlive: true)
ProximityService proximityService(ProximityServiceRef ref) {
  final service = ProximityService();
  ref.onDispose(service.dispose);
  return service;
}

class ProximityService {
  StreamSubscription<Position>? _positionSub;
  List<PlaceModel> _places = [];

  /// Tracks IDs already notified this session so we don't spam.
  final _notifiedIds = <String>{};

  /// Start streaming position and checking proximity.
  /// Safe to call multiple times — subsequent calls are no-ops.
  void start(List<PlaceModel> places) {
    _places = places;
    if (_positionSub != null) return;

    _positionSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 50,
      ),
    ).listen(
      _onPosition,
      onError: (Object e) => debugPrint('[Proximity] ❌ $e'),
    );

    debugPrint('[Proximity] ▶ Stream started');
  }

  void updatePlaces(List<PlaceModel> places) => _places = places;

  void _onPosition(Position position) {
    for (final place in _places) {
      if (_notifiedIds.contains(place.id)) continue;
      if (place.rating <= _kMinRating) continue;

      final distance = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        place.lat,
        place.lng,
      );

      if (distance <= _kProximityRadius) {
        _notifiedIds.add(place.id);
        NotificationService.instance.showProximityAlert(
          placeId: place.id,
          placeName: place.name,
        );
        debugPrint(
          '[Proximity] 📍 Near "${place.name}" '
          '(${distance.toStringAsFixed(0)} m)',
        );
      }
    }
  }

  void dispose() {
    _positionSub?.cancel();
    debugPrint('[Proximity] ■ Stream stopped');
  }
}
