// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PlaceModel _$PlaceModelFromJson(Map<String, dynamic> json) => _PlaceModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      geohash: json['geohash'] as String? ?? '',
      category: json['category'] as String,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      imageUrl: json['imageUrl'] as String?,
      creatorUid: json['creatorUid'] as String?,
      budgetRange: json['budgetRange'] as String? ?? '',
      tips:
          (json['tips'] as List<dynamic>?)?.map((e) => e as String).toList() ??
              const [],
      chatAvailability: json['chatAvailability'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$PlaceModelToJson(_PlaceModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'lat': instance.lat,
      'lng': instance.lng,
      'geohash': instance.geohash,
      'category': instance.category,
      'rating': instance.rating,
      'imageUrl': instance.imageUrl,
      'creatorUid': instance.creatorUid,
      'budgetRange': instance.budgetRange,
      'tips': instance.tips,
      'chatAvailability': instance.chatAvailability,
    };
