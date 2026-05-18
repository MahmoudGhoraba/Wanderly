import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wanderly/shared/models/review_model.dart';

part 'review_repository.g.dart';

class ReviewRepository {
  ReviewRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _reviews(String placeId) =>
      _firestore.collection('places').doc(placeId).collection('reviews');

  Stream<List<ReviewModel>> watchReviews(String placeId) {
    return _reviews(placeId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(ReviewModel.fromFirestore).toList());
  }

  Future<void> addReview(String placeId, ReviewModel review) async {
    await _reviews(placeId).add(review.toFirestore());
  }

  Future<void> updateReview(
    String placeId,
    String reviewId, {
    required double rating,
    required String comment,
  }) async {
    await _reviews(placeId).doc(reviewId).update({
      'rating': rating,
      'comment': comment,
    });
  }

  Future<void> deleteReview(String placeId, String reviewId) async {
    await _reviews(placeId).doc(reviewId).delete();
  }
}

@Riverpod(keepAlive: true)
ReviewRepository reviewRepository(ReviewRepositoryRef ref) =>
    ReviewRepository();
