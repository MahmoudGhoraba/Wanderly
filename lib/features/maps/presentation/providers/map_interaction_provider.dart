import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wanderly/shared/models/place_model.dart';

/// Set by SearchScreen when the user selects a result. ExploreScreen listens,
/// animates the camera, opens the details sheet, then resets this to null.
final selectedPlaceProvider = StateProvider<PlaceModel?>((ref) => null);
