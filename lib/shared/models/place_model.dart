import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'place_model.freezed.dart';
part 'place_model.g.dart';

@freezed
sealed class PlaceModel with _$PlaceModel {
  const PlaceModel._();

  const factory PlaceModel({
    required String id,
    required String name,
    required String description,
    required double lat,
    required double lng,
    @Default('') String geohash,
    required String category,
    @Default(0.0) double rating,
    String? imageUrl,
    String? creatorUid,
    @Default('') String budgetRange,
    @Default([]) List<String> tips,
  }) = _PlaceModel;

  factory PlaceModel.fromJson(Map<String, dynamic> json) =>
      _$PlaceModelFromJson(json);

  factory PlaceModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;
    return PlaceModel(
      id: doc.id,
      name: data['name'] as String,
      description: (data['description'] as String?) ?? '',
      lat: (data['lat'] as num).toDouble(),
      lng: (data['lng'] as num).toDouble(),
      geohash: (data['geohash'] as String?) ?? '',
      category: (data['category'] as String?) ?? '',
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      imageUrl: data['imageUrl'] as String?,
      creatorUid: data['creatorUid'] as String?,
      budgetRange: (data['budgetRange'] as String?) ?? '',
      tips: List<String>.from(data['tips'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'description': description,
        'lat': lat,
        'lng': lng,
        'geohash': geohash,
        'category': category,
        'rating': rating,
        if (imageUrl != null) 'imageUrl': imageUrl,
        if (creatorUid != null) 'creatorUid': creatorUid,
        'budgetRange': budgetRange,
        'tips': tips,
      };
}
