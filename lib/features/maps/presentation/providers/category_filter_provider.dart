import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wanderly/features/maps/data/place_repository.dart';
import 'package:wanderly/features/profile/data/user_repository.dart';
import 'package:wanderly/shared/models/place_model.dart';

part 'category_filter_provider.g.dart';

const kCategories = [
  'All',
  'Outdoor',
  'Parks',
  'Historic',
  'Museums',
  'Food',
  'Cafes',
  'Restaurants',
  'Shopping',
  'Nightlife',
  'Beaches',
  'Nature',
  'Landmarks',
  'Viewpoints',
  'Adventure',
  'Family',
];

@riverpod
class CategoryFilter extends _$CategoryFilter {
  @override
  List<String> build() => const ['All'];

  void set(List<String> categories) {
    if (categories.isEmpty) {
      state = const ['All'];
    } else {
      state = categories;
    }
  }

  void toggle(String category) {
    if (category == 'All') {
      state = const ['All'];
      return;
    }

    final current = List<String>.from(state);
    current.remove('All');

    if (current.contains(category)) {
      current.remove(category);
    } else {
      current.add(category);
    }

    if (current.isEmpty) {
      state = const ['All'];
    } else {
      state = current;
    }
  }
}

/// Debounced search query (300 ms). State only changes after the user stops
/// typing, keeping the UI smooth.
@riverpod
class SearchQuery extends _$SearchQuery {
  Timer? _debounce;

  @override
  String build() {
    ref.onDispose(() => _debounce?.cancel());
    return '';
  }

  void update(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      state = query;
    });
  }

  void clear() {
    _debounce?.cancel();
    state = '';
  }
}

/// Derives from [nearbyPlacesProvider] — neither the category filter nor the
/// search query ever reopens the Firestore socket; they re-filter the cache.
/// Results are sorted by creator [contributionScore] descending so Super User
/// content surfaces first.
@riverpod
AsyncValue<List<PlaceModel>> places(PlacesRef ref) {
  final raw = ref.watch(placesCacheProvider);
  final category = ref.watch(categoryFilterProvider);
  final query = ref.watch(searchQueryProvider);
  final scores = ref.watch(userScoresProvider).valueOrNull ?? {};

  var result = category.contains('All')
      ? raw
      : raw.where((p) => category.contains(p.category)).toList();
  if (query.isNotEmpty) {
    final lower = query.toLowerCase();
    result = result.where((p) => p.name.toLowerCase().contains(lower)).toList();
  }
  result.sort((a, b) {
    final scoreA = scores[a.creatorUid] ?? 0;
    final scoreB = scores[b.creatorUid] ?? 0;
    return scoreB.compareTo(scoreA);
  });
  return AsyncData(result);
}
