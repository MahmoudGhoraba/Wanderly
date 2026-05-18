import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wanderly/core/services/algolia_service.dart';
import 'package:wanderly/core/utils/geohash_utils.dart';
import 'package:wanderly/shared/models/place_model.dart';

part 'place_repository.g.dart';

class PlaceRepository {
  PlaceRepository({
    FirebaseFirestore? firestore,
    AlgoliaService? algoliaService,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _algoliaService = algoliaService {
    debugPrint('Wanderly PlaceRepository Initializing...');
    _syncExistingPlacesToAlgolia();
  }

  final FirebaseFirestore _firestore;
  final AlgoliaService? _algoliaService;
  final Set<String> _syncedIds = {};

  void _syncExistingPlacesToAlgolia() {
    final service = _algoliaService;
    if (service == null) {
      debugPrint('Wanderly PlaceRepository sync aborted: AlgoliaService is null');
      return;
    }

    debugPrint('Wanderly PlaceRepository starting stream listener for Algolia sync...');
    watchPlaces().listen((places) {
      debugPrint('Wanderly PlaceRepository watchPlaces emitted: ${places.length} places.');
      for (final place in places) {
        if (!_syncedIds.contains(place.id)) {
          _syncedIds.add(place.id);
          service.indexPlace(place);
        }
      }
    }, onError: (e) {
      debugPrint('Error in watchPlaces stream for Algolia sync: $e');
    });
  }

  Stream<List<PlaceModel>> watchPlaces() {
    return _firestore.collection('places').snapshots().map((snap) {
      final List<PlaceModel> places = [];
      for (final doc in snap.docs) {
        try {
          places.add(PlaceModel.fromFirestore(doc));
        } catch (e, stack) {
          debugPrint('❌ Wanderly error parsing place ID ${doc.id}: $e\n$stack');
        }
      }
      return places;
    });
  }

  Stream<List<PlaceModel>> watchNearbyPlaces({
    required LatLng center,
    double radiusKm = 2,
    int precision = 5,
  }) {
    final hash = GeoHashUtils.encode(
      center.latitude,
      center.longitude,
      precision: precision,
    );
    final prefixes = GeoHashUtils.neighborsWithSelf(hash);
    final uniquePrefixes = prefixes.toSet().toList();
    if (uniquePrefixes.length > 10) {
      uniquePrefixes.removeRange(10, uniquePrefixes.length);
    }

    final query = _firestore
        .collection('places')
        .where('geohash', whereIn: uniquePrefixes);

    return query.snapshots().map((snap) {
      final radiusMeters = radiusKm * 1000;
      final List<PlaceModel> results = [];
      for (final doc in snap.docs) {
        try {
          final place = PlaceModel.fromFirestore(doc);
          final distance = Geolocator.distanceBetween(
            center.latitude,
            center.longitude,
            place.lat,
            place.lng,
          );
          if (distance <= radiusMeters) {
            results.add(place);
          }
        } catch (e, stack) {
          debugPrint('❌ Wanderly error parsing nearby place ID ${doc.id}: $e\n$stack');
        }
      }
      return results;
    });
  }

  Future<void> addPlace(PlaceModel place) async {
    final docRef = await _firestore.collection('places').add(place.toFirestore());
    final service = _algoliaService;
    if (service != null) {
      final placeWithId = place.copyWith(id: docRef.id);
      await service.indexPlace(placeWithId);
    }
  }

  Future<void> updatePlace(PlaceModel place) async {
    await _firestore
        .collection('places')
        .doc(place.id)
        .update(place.toFirestore());
    final service = _algoliaService;
    if (service != null) {
      await service.indexPlace(place);
    }
  }

  Future<void> updatePlaceGeohash({
    required String placeId,
    required String geohash,
  }) async {
    await _firestore
        .collection('places')
        .doc(placeId)
        .update({'geohash': geohash});
  }
}

@Riverpod(keepAlive: true)
PlaceRepository placeRepository(PlaceRepositoryRef ref) => PlaceRepository(
      algoliaService: ref.watch(algoliaServiceProvider),
    );

// Kept alive so filter changes in the presentation layer never reopen the socket.
@Riverpod(keepAlive: true)
Stream<List<PlaceModel>> rawPlaces(RawPlacesRef ref) =>
    ref.watch(placeRepositoryProvider).watchPlaces();

final nearbyCenterProvider = StateProvider<LatLng?>((ref) => null);

@Riverpod(keepAlive: true)
Stream<List<PlaceModel>> nearbyPlaces(NearbyPlacesRef ref) {
  final center = ref.watch(nearbyCenterProvider);
  if (center == null) {
    return Stream.value(const <PlaceModel>[]);
  }
  return ref
      .watch(placeRepositoryProvider)
      .watchNearbyPlaces(center: center, radiusKm: 2, precision: 5);
}

@riverpod
class PlacesCache extends _$PlacesCache {
  @override
  List<PlaceModel> build() {
    ref.listen<AsyncValue<List<PlaceModel>>>(nearbyPlacesProvider, (_, next) {
      final data = next.valueOrNull;
      if (data == null) return;
      _mergeIntoState(data);
    });
    return [];
  }

  void merge(List<PlaceModel> items) {
    _mergeIntoState(items);
  }

  void _mergeIntoState(List<PlaceModel> items) {
    final merged = <String, PlaceModel>{
      for (final place in state) place.id: place,
    };
    for (final place in items) {
      merged[place.id] = place;
    }
    state = merged.values.toList();
  }
}
