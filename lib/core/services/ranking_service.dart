import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ranking_service.g.dart';

@Riverpod(keepAlive: true)
RankingService rankingService(RankingServiceRef ref) => RankingService();

class RankingService {
  static const int pointsPerPlace = 10;
  static const int pointsPerReview = 2;

  final _users = FirebaseFirestore.instance.collection('users');

  Future<void> recordPlaceAdded(String uid) => _users.doc(uid).update({
        'contributionScore': FieldValue.increment(pointsPerPlace),
      });

  Future<void> recordReviewWritten(String uid) => _users.doc(uid).update({
        'contributionScore': FieldValue.increment(pointsPerReview),
      });
}
