// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_filter_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$placesHash() => r'd64f2414e46eb5c29b84353753bded93410fb50f';

/// Derives from [nearbyPlacesProvider] — neither the category filter nor the
/// search query ever reopens the Firestore socket; they re-filter the cache.
/// Results are sorted by creator [contributionScore] descending so Super User
/// content surfaces first.
///
/// Copied from [places].
@ProviderFor(places)
final placesProvider =
    AutoDisposeProvider<AsyncValue<List<PlaceModel>>>.internal(
  places,
  name: r'placesProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$placesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef PlacesRef = AutoDisposeProviderRef<AsyncValue<List<PlaceModel>>>;
String _$categoryFilterHash() => r'adca4b82b2ecafc823a1870f3f84a3ca7193ed45';

/// See also [CategoryFilter].
@ProviderFor(CategoryFilter)
final categoryFilterProvider =
    AutoDisposeNotifierProvider<CategoryFilter, List<String>>.internal(
  CategoryFilter.new,
  name: r'categoryFilterProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$categoryFilterHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$CategoryFilter = AutoDisposeNotifier<List<String>>;
String _$searchQueryHash() => r'2907987995a715848d298deb4d29ad7516560e18';

/// Debounced search query (300 ms). State only changes after the user stops
/// typing, keeping the UI smooth.
///
/// Copied from [SearchQuery].
@ProviderFor(SearchQuery)
final searchQueryProvider =
    AutoDisposeNotifierProvider<SearchQuery, String>.internal(
  SearchQuery.new,
  name: r'searchQueryProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$searchQueryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$SearchQuery = AutoDisposeNotifier<String>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
