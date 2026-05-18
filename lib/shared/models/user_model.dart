import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
sealed class UserModel with _$UserModel {
  const factory UserModel({
    required String uid,
    required String email,
    String? displayName,
    String? photoUrl,
    @Default([]) List<String> favoriteIds,
    @Default([]) List<String> preferredCategories,
    @Default('') String preferredLanguage,
    @Default('') String budgetRange,
    @Default(0) double minRating,
    @Default(500) double maxDistanceKm,
    @Default(0) int contributionScore,
    @Default(0) int placesCount,
    @Default(0) int reviewsCount,
    @Default(0) int chatsCount,
    @Default(0) int helpfulCount,
    @Default(false) bool isSuperUser,
    @Default('') String superTier,
    @Default([]) List<String> superBadges,
    @Default(false) bool isPremium,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);
}
