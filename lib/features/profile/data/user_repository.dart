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
    String? budgetRange,
  }) async {
    final updates = <String, dynamic>{};
    if (displayName != null) updates['displayName'] = displayName;
    if (photoUrl != null) updates['photoUrl'] = photoUrl;
    if (preferredCategories != null) {
      updates['preferredCategories'] = preferredCategories;
    }
    if (budgetRange != null) updates['budgetRange'] = budgetRange;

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

  /// Live map of uid → contributionScore, only for premium users.
  /// Non-premium users are omitted so they get score 0 in the sort.
  Stream<Map<String, int>> watchUserScores() {
    return _users.snapshots().map(
          (snap) => {
            for (final doc in snap.docs)
              if ((doc.data()['isPremium'] as bool?) == true)
                doc.id: (doc.data()['contributionScore'] as int?) ?? 0,
          },
        );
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
