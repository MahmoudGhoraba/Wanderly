import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wanderly/features/chat/domain/chat_message.dart';
import 'package:wanderly/features/chat/domain/chat_meta.dart';

part 'chat_repository.g.dart';

@Riverpod(keepAlive: true)
ChatRepository chatRepository(ChatRepositoryRef ref) => ChatRepository();

class ChatRepository {
  ChatRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _chats =>
      _firestore.collection('chats');

  /// Deterministic chat document ID for a pair of users.
  static String chatId(String uid1, String uid2) {
    final sorted = [uid1, uid2]..sort();
    return '${sorted[0]}_${sorted[1]}';
  }

  /// Returns the chatId, creating the document if it doesn't exist.
  Future<String> getOrCreateChat({
    required String currentUid,
    required String otherUid,
    String? ownerUid,
    String? placeId,
    String? placeName,
  }) async {
    final cId = chatId(currentUid, otherUid);
    final ref = _chats.doc(cId);
    final snap = await ref.get();
    if (!snap.exists) {
      await ref.set({
        'participantIds': [currentUid, otherUid],
        'lastMessage': '',
        'lastMessageAt': FieldValue.serverTimestamp(),
        if (ownerUid != null) 'ownerId': ownerUid,
        'blockedUserIds': <String>[],
        if (placeId != null) 'placeId': placeId,
        if (placeName != null) 'placeName': placeName,
      });
    } else if (ownerUid != null) {
      final data = snap.data();
      if (data == null || data['ownerId'] == null) {
        await ref.update({'ownerId': ownerUid});
      }
    }
    return cId;
  }

  Stream<List<ChatMessage>> getMessages(String chatId) {
    return _chats
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp')
        .snapshots()
        .map((snap) => snap.docs.map(ChatMessage.fromFirestore).toList());
  }

  Future<void> sendMessage({
    required String chatId,
    required String text,
    required String senderId,
  }) async {
    final batch = _firestore.batch();
    final msgRef = _chats.doc(chatId).collection('messages').doc();
    batch.set(msgRef, {
      'text': text,
      'senderId': senderId,
      'timestamp': FieldValue.serverTimestamp(),
    });
    batch.update(_chats.doc(chatId), {
      'lastMessage': text,
      'lastMessageAt': FieldValue.serverTimestamp(),
      'lastSenderId': senderId,
    });
    await batch.commit();
  }

  Stream<List<ChatMeta>> watchChats(String uid) {
    return _chats
        .where('participantIds', arrayContains: uid)
        .snapshots()
        .map((snap) {
      final chats = snap.docs.map(ChatMeta.fromFirestore).toList();
      chats.sort((a, b) => b.lastMessageAt.compareTo(a.lastMessageAt));
      return chats;
    });
  }

  Stream<ChatMeta> watchChatMeta(String chatId) {
    return _chats.doc(chatId).snapshots().map(ChatMeta.fromFirestore);
  }

  Future<void> setUserBlocked(
    String chatId,
    String userId, {
    required bool blocked,
  }) async {
    await _chats.doc(chatId).update({
      'blockedUserIds': blocked
          ? FieldValue.arrayUnion([userId])
          : FieldValue.arrayRemove([userId]),
    });
  }
}
