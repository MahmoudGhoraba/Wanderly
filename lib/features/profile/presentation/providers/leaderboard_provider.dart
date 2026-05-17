import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wanderly/features/maps/data/place_repository.dart';
import 'package:wanderly/features/profile/data/user_repository.dart';
import 'package:wanderly/shared/models/place_model.dart';
import 'package:wanderly/shared/models/user_model.dart';

part 'leaderboard_provider.g.dart';

class LeaderboardArea {
  const LeaderboardArea({
    required this.center,
    required this.radiusKm,
    required this.label,
  });

  final LatLng center;
  final double radiusKm;
  final String label;
}

final leaderboardAreaProvider = StateProvider<LeaderboardArea?>((ref) => null);
final leaderboardAllUsersProvider = StateProvider<bool>((ref) => true);

@riverpod
Stream<List<UserModel>> leaderboardUsers(LeaderboardUsersRef ref) async* {
  final area = ref.watch(leaderboardAreaProvider);
  final allUsers = ref.watch(leaderboardAllUsersProvider);
  if (area == null) {
    yield* ref
        .watch(userRepositoryProvider)
        .watchLeaderboardUsers(superOnly: !allUsers);
    return;
  }

  final placeStream = ref
      .watch(placeRepositoryProvider)
      .watchNearbyPlaces(center: area.center, radiusKm: area.radiusKm, precision: 5);

  await for (final places in placeStream) {
    final uids = <String>{};
    for (final place in places) {
      final uid = place.creatorUid;
      if (uid != null && uid.isNotEmpty) {
        uids.add(uid);
      }
    }

    if (uids.isEmpty) {
      yield const <UserModel>[];
      continue;
    }

    final users =
        await ref.read(userRepositoryProvider).getUsersByIds(uids.toList());
    final scoped = allUsers ? users : users.where((u) => u.isSuperUser).toList();
    scoped.sort((a, b) => b.contributionScore.compareTo(a.contributionScore));
    yield scoped;
  }
}

@riverpod
Stream<List<PlaceModel>> leaderboardPlaces(LeaderboardPlacesRef ref) async* {
  final area = ref.watch(leaderboardAreaProvider);
  if (area == null) {
    yield const <PlaceModel>[];
    return;
  }
  yield* ref
      .watch(placeRepositoryProvider)
      .watchNearbyPlaces(center: area.center, radiusKm: area.radiusKm, precision: 5);
}
