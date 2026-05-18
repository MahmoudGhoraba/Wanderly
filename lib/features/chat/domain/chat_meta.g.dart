// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_meta.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChatMeta _$ChatMetaFromJson(Map<String, dynamic> json) => _ChatMeta(
      id: json['id'] as String,
      participantIds: (json['participantIds'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      lastMessage: json['lastMessage'] as String? ?? '',
      lastMessageAt: DateTime.parse(json['lastMessageAt'] as String),
      placeId: json['placeId'] as String?,
      placeName: json['placeName'] as String?,
      lastSenderId: json['lastSenderId'] as String?,
      ownerId: json['ownerId'] as String?,
      blockedUserIds: (json['blockedUserIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );

Map<String, dynamic> _$ChatMetaToJson(_ChatMeta instance) => <String, dynamic>{
      'id': instance.id,
      'participantIds': instance.participantIds,
      'lastMessage': instance.lastMessage,
      'lastMessageAt': instance.lastMessageAt.toIso8601String(),
      'placeId': instance.placeId,
      'placeName': instance.placeName,
      'lastSenderId': instance.lastSenderId,
      'ownerId': instance.ownerId,
      'blockedUserIds': instance.blockedUserIds,
    };
