import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ranking_service.g.dart';

@Riverpod(keepAlive: true)
RankingService rankingService(RankingServiceRef ref) => RankingService();

class RankingService {
  static const int pointsPerPlace = 10;
  static const int pointsPerReview = 2;
  static const int pointsPerChat = 1;
  static const int pointsPerHelpful = 5;

  static const int minPlacesForSuper = 3;
  static const int minReviewsForSuper = 5;
  static const int minChatsForSuper = 10;
  static const int minScoreForSuper = 50;

  final _users = FirebaseFirestore.instance.collection('users');

  Future<void> recordPlaceAdded(String uid) =>
      _updateUserActivity(uid, placeDelta: 1);

  Future<void> recordReviewWritten(String uid) =>
      _updateUserActivity(uid, reviewDelta: 1);

  Future<void> recordChatMessageSent(String uid) =>
      _updateUserActivity(uid, chatDelta: 1);

  Future<void> recordHelpfulFeedback(String uid) =>
      _updateUserActivity(uid, helpfulDelta: 1);

  Future<void> _updateUserActivity(
    String uid, {
    int placeDelta = 0,
    int reviewDelta = 0,
    int chatDelta = 0,
    int helpfulDelta = 0,
  }) async {
    await FirebaseFirestore.instance.runTransaction((txn) async {
      final docRef = _users.doc(uid);
      final snapshot = await txn.get(docRef);
      final data = snapshot.data() ?? <String, dynamic>{};

      final placesCount = (data['placesCount'] as int? ?? 0) + placeDelta;
      final reviewsCount = (data['reviewsCount'] as int? ?? 0) + reviewDelta;
      final chatsCount = (data['chatsCount'] as int? ?? 0) + chatDelta;
      final helpfulCount = (data['helpfulCount'] as int? ?? 0) + helpfulDelta;
      final scoreDelta =
          placeDelta * pointsPerPlace +
          reviewDelta * pointsPerReview +
          chatDelta * pointsPerChat +
          helpfulDelta * pointsPerHelpful;
      final contributionScore =
          (data['contributionScore'] as int? ?? 0) + scoreDelta;

      final isSuperUser = contributionScore >= minScoreForSuper &&
          placesCount >= minPlacesForSuper &&
          reviewsCount >= minReviewsForSuper &&
          chatsCount >= minChatsForSuper;

      final superTier = _resolveTier(contributionScore, isSuperUser);
      final superBadges = _resolveBadges(
        placesCount: placesCount,
        reviewsCount: reviewsCount,
        chatsCount: chatsCount,
        helpfulCount: helpfulCount,
        contributionScore: contributionScore,
      );

      txn.update(docRef, {
        'placesCount': placesCount,
        'reviewsCount': reviewsCount,
        'chatsCount': chatsCount,
        'helpfulCount': helpfulCount,
        'contributionScore': contributionScore,
        'isSuperUser': isSuperUser,
        'superTier': superTier,
        'superBadges': superBadges,
      });
    });
  }

  String _resolveTier(int score, bool isSuperUser) {
    if (!isSuperUser) return '';
    if (score >= 200) return 'Gold';
    if (score >= 100) return 'Silver';
    return 'Bronze';
  }

  List<String> _resolveBadges({
    required int placesCount,
    required int reviewsCount,
    required int chatsCount,
    required int helpfulCount,
    required int contributionScore,
  }) {
    final badges = <String>[];
    if (placesCount >= 10) badges.add('Top Explorer');
    if (reviewsCount >= 15) badges.add('Helpful Reviewer');
    if (chatsCount >= 30) badges.add('Chat Helper');
    if (helpfulCount >= 5) badges.add('Community Helper');
    if (contributionScore >= 80) badges.add('Rising Star');
    return badges;
  }
}
