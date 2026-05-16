import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wanderly/shared/models/place_model.dart';

part 'place_repository.g.dart';

class PlaceRepository {
  PlaceRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Stream<List<PlaceModel>> watchPlaces() {
    return _firestore.collection('places').snapshots().map(
          (snap) => snap.docs.map(PlaceModel.fromFirestore).toList(),
        );
  }

  Future<void> addPlace(PlaceModel place) async {
    await _firestore.collection('places').add(place.toFirestore());
  }

  Future<void> updatePlace(PlaceModel place) async {
    await _firestore
        .collection('places')
        .doc(place.id)
        .update(place.toFirestore());
  }
}

@Riverpod(keepAlive: true)
PlaceRepository placeRepository(PlaceRepositoryRef ref) => PlaceRepository();

// Kept alive so filter changes in the presentation layer never reopen the socket.
@Riverpod(keepAlive: true)
Stream<List<PlaceModel>> rawPlaces(RawPlacesRef ref) =>
    ref.watch(placeRepositoryProvider).watchPlaces();
