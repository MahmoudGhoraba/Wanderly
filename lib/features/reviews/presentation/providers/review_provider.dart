import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wanderly/core/services/ranking_service.dart';
import 'package:wanderly/features/reviews/data/review_repository.dart';
import 'package:wanderly/shared/models/review_model.dart';

part 'review_provider.g.dart';

@riverpod
Stream<List<ReviewModel>> reviews(ReviewsRef ref, String placeId) =>
    ref.watch(reviewRepositoryProvider).watchReviews(placeId);

@riverpod
class AddReviewNotifier extends _$AddReviewNotifier {
  @override
  Future<void> build() async {}

  Future<void> submit(String placeId, ReviewModel review) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(reviewRepositoryProvider).addReview(placeId, review);
      await ref
          .read(rankingServiceProvider)
          .recordReviewWritten(review.userId);
    });
  }

  Future<void> updateReview(
    String placeId,
    String reviewId, {
    required double rating,
    required String comment,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(reviewRepositoryProvider).updateReview(
            placeId,
            reviewId,
            rating: rating,
            comment: comment,
          );
    });
  }

  Future<void> remove(String placeId, String reviewId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(reviewRepositoryProvider).deleteReview(placeId, reviewId);
    });
  }
}
