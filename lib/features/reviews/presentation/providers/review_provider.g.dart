// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$reviewsHash() => r'418ba73a2fe4a8cfd28a8572969c789a9e1f22cc';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// See also [reviews].
@ProviderFor(reviews)
const reviewsProvider = ReviewsFamily();

/// See also [reviews].
class ReviewsFamily extends Family<AsyncValue<List<ReviewModel>>> {
  /// See also [reviews].
  const ReviewsFamily();

  /// See also [reviews].
  ReviewsProvider call(
    String placeId,
  ) {
    return ReviewsProvider(
      placeId,
    );
  }

  @override
  ReviewsProvider getProviderOverride(
    covariant ReviewsProvider provider,
  ) {
    return call(
      provider.placeId,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'reviewsProvider';
}

/// See also [reviews].
class ReviewsProvider extends AutoDisposeStreamProvider<List<ReviewModel>> {
  /// See also [reviews].
  ReviewsProvider(
    String placeId,
  ) : this._internal(
          (ref) => reviews(
            ref as ReviewsRef,
            placeId,
          ),
          from: reviewsProvider,
          name: r'reviewsProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$reviewsHash,
          dependencies: ReviewsFamily._dependencies,
          allTransitiveDependencies: ReviewsFamily._allTransitiveDependencies,
          placeId: placeId,
        );

  ReviewsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.placeId,
  }) : super.internal();

  final String placeId;

  @override
  Override overrideWith(
    Stream<List<ReviewModel>> Function(ReviewsRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: ReviewsProvider._internal(
        (ref) => create(ref as ReviewsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        placeId: placeId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<List<ReviewModel>> createElement() {
    return _ReviewsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ReviewsProvider && other.placeId == placeId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, placeId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin ReviewsRef on AutoDisposeStreamProviderRef<List<ReviewModel>> {
  /// The parameter `placeId` of this provider.
  String get placeId;
}

class _ReviewsProviderElement
    extends AutoDisposeStreamProviderElement<List<ReviewModel>>
    with ReviewsRef {
  _ReviewsProviderElement(super.provider);

  @override
  String get placeId => (origin as ReviewsProvider).placeId;
}

String _$addReviewNotifierHash() => r'dafec55f7d345f6c39346ed91272fc7bc78dc695';

/// See also [AddReviewNotifier].
@ProviderFor(AddReviewNotifier)
final addReviewNotifierProvider =
    AutoDisposeAsyncNotifierProvider<AddReviewNotifier, void>.internal(
  AddReviewNotifier.new,
  name: r'addReviewNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$addReviewNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$AddReviewNotifier = AutoDisposeAsyncNotifier<void>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
