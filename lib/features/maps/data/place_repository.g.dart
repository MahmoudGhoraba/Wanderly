// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$placeRepositoryHash() => r'12d76eb6c754bb0e79077e9b9b2c2ad396590bab';

/// See also [placeRepository].
@ProviderFor(placeRepository)
final placeRepositoryProvider = Provider<PlaceRepository>.internal(
  placeRepository,
  name: r'placeRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$placeRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef PlaceRepositoryRef = ProviderRef<PlaceRepository>;
String _$rawPlacesHash() => r'dbc20c1c129ee76aec3afdf2c0f566e469bfdcd3';

/// See also [rawPlaces].
@ProviderFor(rawPlaces)
final rawPlacesProvider = StreamProvider<List<PlaceModel>>.internal(
  rawPlaces,
  name: r'rawPlacesProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$rawPlacesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef RawPlacesRef = StreamProviderRef<List<PlaceModel>>;
String _$nearbyPlacesHash() => r'34f88c445a15bec0d75b862f493e6cd5aef50ba7';

/// See also [nearbyPlaces].
@ProviderFor(nearbyPlaces)
final nearbyPlacesProvider = StreamProvider<List<PlaceModel>>.internal(
  nearbyPlaces,
  name: r'nearbyPlacesProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$nearbyPlacesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef NearbyPlacesRef = StreamProviderRef<List<PlaceModel>>;
String _$placesCacheHash() => r'a1ccf82559c47d7156f76e02597b676ef11662f5';

/// See also [PlacesCache].
@ProviderFor(PlacesCache)
final placesCacheProvider =
    AutoDisposeNotifierProvider<PlacesCache, List<PlaceModel>>.internal(
  PlacesCache.new,
  name: r'placesCacheProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$placesCacheHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$PlacesCache = AutoDisposeNotifier<List<PlaceModel>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
