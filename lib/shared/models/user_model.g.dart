// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserModel _$UserModelFromJson(Map<String, dynamic> json) => _UserModel(
      uid: json['uid'] as String,
      email: json['email'] as String,
      displayName: json['displayName'] as String?,
      photoUrl: json['photoUrl'] as String?,
      favoriteIds: (json['favoriteIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      preferredCategories: (json['preferredCategories'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      preferredLanguage: json['preferredLanguage'] as String? ?? '',
      budgetRange: json['budgetRange'] as String? ?? '',
      minRating: (json['minRating'] as num?)?.toDouble() ?? 0,
      maxDistanceKm: (json['maxDistanceKm'] as num?)?.toDouble() ?? 500,
      contributionScore: (json['contributionScore'] as num?)?.toInt() ?? 0,
      placesCount: (json['placesCount'] as num?)?.toInt() ?? 0,
      reviewsCount: (json['reviewsCount'] as num?)?.toInt() ?? 0,
      chatsCount: (json['chatsCount'] as num?)?.toInt() ?? 0,
      helpfulCount: (json['helpfulCount'] as num?)?.toInt() ?? 0,
      isSuperUser: json['isSuperUser'] as bool? ?? false,
      superTier: json['superTier'] as String? ?? '',
      superBadges: (json['superBadges'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      isPremium: json['isPremium'] as bool? ?? false,
    );

Map<String, dynamic> _$UserModelToJson(_UserModel instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'email': instance.email,
      'displayName': instance.displayName,
      'photoUrl': instance.photoUrl,
      'favoriteIds': instance.favoriteIds,
      'preferredCategories': instance.preferredCategories,
      'preferredLanguage': instance.preferredLanguage,
      'budgetRange': instance.budgetRange,
      'minRating': instance.minRating,
      'maxDistanceKm': instance.maxDistanceKm,
      'contributionScore': instance.contributionScore,
      'placesCount': instance.placesCount,
      'reviewsCount': instance.reviewsCount,
      'chatsCount': instance.chatsCount,
      'helpfulCount': instance.helpfulCount,
      'isSuperUser': instance.isSuperUser,
      'superTier': instance.superTier,
      'superBadges': instance.superBadges,
      'isPremium': instance.isPremium,
    };
