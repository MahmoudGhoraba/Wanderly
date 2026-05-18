import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wanderly/features/auth/presentation/providers/auth_provider.dart';
import 'package:wanderly/features/maps/data/place_repository.dart';
import 'package:wanderly/features/profile/data/user_repository.dart';
import 'package:wanderly/shared/models/place_model.dart';
import 'package:wanderly/shared/models/user_model.dart';

part 'user_provider.g.dart';

@Riverpod(keepAlive: true)
Stream<UserModel?> currentUser(CurrentUserRef ref) {
  final authAsync = ref.watch(authStateProvider);
  final uid = authAsync.valueOrNull?.uid;
  if (uid == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).watchCurrentUser(uid);
}

@riverpod
AsyncValue<List<PlaceModel>> favoritePlaces(FavoritePlacesRef ref) {
  final placesAsync = ref.watch(rawPlacesProvider);
  final userAsync = ref.watch(currentUserProvider);

  if (userAsync.isLoading || placesAsync.isLoading) return const AsyncLoading();
  if (userAsync.hasError) {
    return AsyncError(userAsync.error!, userAsync.stackTrace!);
  }
  if (placesAsync.hasError) {
    return AsyncError(placesAsync.error!, placesAsync.stackTrace!);
  }

  final user = userAsync.valueOrNull;
  final places = placesAsync.valueOrNull ?? [];
  if (user == null) return const AsyncData([]);
  return AsyncData(
    places.where((p) => user.favoriteIds.contains(p.id)).toList(),
  );
}

@riverpod
class FavoritesNotifier extends _$FavoritesNotifier {
  @override
  Future<void> build() async {}

  Future<void> toggle(String placeId, {required bool currentlyFavorited}) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await ref.read(userRepositoryProvider).toggleFavorite(
          uid,
          placeId,
          add: !currentlyFavorited,
        );
  }
}

@riverpod
class ProfileNotifier extends _$ProfileNotifier {
  @override
  Future<void> build() async {}

  Future<void> updateProfile({
    String? displayName,
    String? photoUrl,
    List<String>? preferredCategories,
    String? preferredLanguage,
    String? budgetRange,
    double? minRating,
    double? maxDistanceKm,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await ref.read(userRepositoryProvider).updateProfile(
          uid: user.uid,
          displayName: displayName,
          photoUrl: photoUrl,
          preferredCategories: preferredCategories,
          preferredLanguage: preferredLanguage,
          budgetRange: budgetRange,
          minRating: minRating,
          maxDistanceKm: maxDistanceKm,
        );
  }
}

final fetchUserProvider = FutureProvider.family<UserModel?, String>((ref, uid) {
  return ref.watch(userRepositoryProvider).getUser(uid);
});
