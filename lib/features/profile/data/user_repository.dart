import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wanderly/shared/models/user_model.dart';

part 'user_repository.g.dart';

class UserRepository {
  UserRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  Future<void> ensureUserExists(User user) async {
    final doc = await _users.doc(user.uid).get();
    if (!doc.exists) {
      final data = UserModel(
        uid: user.uid,
        email: user.email ?? '',
        displayName: user.displayName,
        photoUrl: user.photoURL,
      ).toJson();
      await _users.doc(user.uid).set(data);
    }
  }

  Future<void> updateProfile({
    required String uid,
    String? displayName,
    String? photoUrl,
    List<String>? preferredCategories,
    String? preferredLanguage,
    String? budgetRange,
    double? minRating,
    double? maxDistanceKm,
  }) async {
    final updates = <String, dynamic>{};
    if (displayName != null) updates['displayName'] = displayName;
    if (photoUrl != null) updates['photoUrl'] = photoUrl;
    if (preferredCategories != null) {
      updates['preferredCategories'] = preferredCategories;
    }
    if (preferredLanguage != null) {
      updates['preferredLanguage'] = preferredLanguage;
    }
    if (budgetRange != null) updates['budgetRange'] = budgetRange;
    if (minRating != null) updates['minRating'] = minRating;
    if (maxDistanceKm != null) updates['maxDistanceKm'] = maxDistanceKm;

    if (updates.isNotEmpty) {
      await _users.doc(uid).update(updates);
    }
  }

  Stream<UserModel?> watchCurrentUser(String uid) {
    return _users.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromJson({'uid': uid, ...?doc.data()});
    });
  }

  Future<void> toggleFavorite(
    String uid,
    String placeId, {
    required bool add,
  }) {
    return _users.doc(uid).update({
      'favoriteIds': add
          ? FieldValue.arrayUnion([placeId])
          : FieldValue.arrayRemove([placeId]),
    });
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _users.doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromJson({'uid': uid, ...?doc.data()});
  }

  Future<List<UserModel>> getUsersByIds(List<String> uids) async {
    if (uids.isEmpty) return [];
    final results = <UserModel>[];
    const chunkSize = 10;
    for (var i = 0; i < uids.length; i += chunkSize) {
      final chunk = uids.sublist(
        i,
        i + chunkSize > uids.length ? uids.length : i + chunkSize,
      );
      final snap = await _users.where(FieldPath.documentId, whereIn: chunk).get();
      for (final doc in snap.docs) {
        results.add(UserModel.fromJson({'uid': doc.id, ...?doc.data()}));
      }
    }
    return results;
  }

  /// Live map of uid → contributionScore, only for super users.
  /// Non-super users are omitted so they get score 0 in the sort.
  Stream<Map<String, int>> watchUserScores() {
    return _users.snapshots().map(
          (snap) => {
            for (final doc in snap.docs)
              if ((doc.data()['isSuperUser'] as bool?) == true)
                doc.id: (doc.data()['contributionScore'] as int?) ?? 0,
          },
        );
  }

  Stream<List<UserModel>> watchLeaderboardUsers({required bool superOnly}) {
    Query<Map<String, dynamic>> query = _users;
    if (superOnly) {
      query = query.where('isSuperUser', isEqualTo: true).limit(50);
    } else {
      query = query.orderBy('contributionScore', descending: true).limit(50);
    }
    return query.snapshots().map((snap) {
      final users = snap.docs
          .map((doc) => UserModel.fromJson({'uid': doc.id, ...?doc.data()}))
          .toList();
      if (superOnly) {
        users.sort((a, b) =>
            b.contributionScore.compareTo(a.contributionScore));
      }
      return users;
    });
  }

  Future<void> updatePremiumStatus(String uid, {required bool isPremium}) {
    return _users.doc(uid).update({'isPremium': isPremium});
  }
}

@Riverpod(keepAlive: true)
UserRepository userRepository(UserRepositoryRef ref) => UserRepository();

@Riverpod(keepAlive: true)
Stream<Map<String, int>> userScores(UserScoresRef ref) =>
    ref.watch(userRepositoryProvider).watchUserScores();
