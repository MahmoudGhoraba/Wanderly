import 'package:geolocator/geolocator.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wanderly/core/services/algolia_service.dart';
import 'package:wanderly/core/services/location_service.dart';
import 'package:wanderly/features/maps/data/place_repository.dart';
import 'package:wanderly/features/maps/presentation/providers/category_filter_provider.dart';
import 'package:wanderly/features/maps/presentation/providers/search_filters_provider.dart';
import 'package:wanderly/features/profile/data/user_repository.dart';
import 'package:wanderly/shared/models/place_model.dart';

part 'search_results_provider.g.dart';

@riverpod
Future<List<PlaceModel>> searchResults(SearchResultsRef ref) async {
  final query = ref.watch(searchQueryProvider);
  final category = ref.watch(categoryFilterProvider);
  final filters = ref.watch(searchFiltersProvider);
  final scores = ref.watch(userScoresProvider).valueOrNull ?? {};
  final position = ref.watch(userLocationProvider).valueOrNull;
  final algoliaService = ref.watch(algoliaServiceProvider);

  // Watch raw places from local Firestore stream
  final raw = ref.watch(rawPlacesProvider).valueOrNull ?? const [];

  List<PlaceModel> matchedPlaces;
  if (query.trim().isEmpty) {
    matchedPlaces = raw;
  } else {
    final matchedIds = await algoliaService.searchPlaces(query);
    matchedPlaces = raw.where((p) => matchedIds.contains(p.id)).toList();
  }

  // 2. Filter hits locally
  var result = category.contains('All')
      ? matchedPlaces
      : matchedPlaces.where((p) => category.contains(p.category)).toList();

  if (filters.budgetRange.isNotEmpty) {
    result =
        result.where((p) => p.budgetRange == filters.budgetRange).toList();
  }

  if (filters.minRating > 0) {
    result = result.where((p) => p.rating >= filters.minRating).toList();
  }

  // 3. Only apply local distance filter if there is no active text query
  if (query.trim().isEmpty && filters.maxDistanceKm > 0 && position != null) {
    final maxMeters = filters.maxDistanceKm * 1000;
    result = result.where((p) {
      final distance = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        p.lat,
        p.lng,
      );
      return distance <= maxMeters;
    }).toList();
  }

  final sorted = <PlaceModel>[...result];
  switch (filters.sortOption) {
    case SearchSortOption.nearest:
      if (position != null) {
        sorted.sort((a, b) {
          final da = Geolocator.distanceBetween(
            position.latitude,
            position.longitude,
            a.lat,
            a.lng,
          );
          final db = Geolocator.distanceBetween(
            position.latitude,
            position.longitude,
            b.lat,
            b.lng,
          );
          return da.compareTo(db);
        });
      } else {
        sorted.sort((a, b) => a.name.compareTo(b.name));
      }
      break;
    case SearchSortOption.highestRated:
      sorted.sort((a, b) {
        final byRating = b.rating.compareTo(a.rating);
        return byRating != 0 ? byRating : a.name.compareTo(b.name);
      });
      break;
    case SearchSortOption.mostPopular:
      sorted.sort((a, b) {
        final byRating = b.rating.compareTo(a.rating);
        if (byRating != 0) return byRating;
        final scoreA = scores[a.creatorUid] ?? 0;
        final scoreB = scores[b.creatorUid] ?? 0;
        return scoreB.compareTo(scoreA);
      });
      break;
    case SearchSortOption.superUserFirst:
      sorted.sort((a, b) {
        final scoreA = scores[a.creatorUid] ?? 0;
        final scoreB = scores[b.creatorUid] ?? 0;
        if (scoreA == scoreB) {
          return b.rating.compareTo(a.rating);
        }
        return scoreB.compareTo(scoreA);
      });
      break;
  }

  return sorted;
}
