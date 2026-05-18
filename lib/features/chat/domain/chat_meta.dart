import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'chat_meta.freezed.dart';
part 'chat_meta.g.dart';

/// Metadata document stored at /chats/{chatId}.
/// chatId is deterministic: sorted([uid1, uid2]).join('_')
@freezed
sealed class ChatMeta with _$ChatMeta {
  const ChatMeta._();

  const factory ChatMeta({
    required String id,
    required List<String> participantIds,
    @Default('') String lastMessage,
    required DateTime lastMessageAt,
    String? placeId,
    String? placeName,
    String? lastSenderId,
    String? ownerId,
    @Default([]) List<String> blockedUserIds,
  }) = _ChatMeta;

  factory ChatMeta.fromJson(Map<String, dynamic> json) =>
      _$ChatMetaFromJson(json);

  factory ChatMeta.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;
    return ChatMeta(
      id: doc.id,
      participantIds: List<String>.from(data['participantIds'] as List),
      lastMessage: (data['lastMessage'] as String?) ?? '',
      lastMessageAt: data['lastMessageAt'] != null
          ? (data['lastMessageAt'] as Timestamp).toDate()
          : DateTime.now(),
      placeId: data['placeId'] as String?,
      placeName: data['placeName'] as String?,
      lastSenderId: data['lastSenderId'] as String?,
      ownerId: data['ownerId'] as String?,
      blockedUserIds: List<String>.from(
        (data['blockedUserIds'] as List<dynamic>?) ?? const [],
      ),
    );
  }
}
