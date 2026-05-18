import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wanderly/core/services/ranking_service.dart';
import 'package:wanderly/features/chat/data/chat_repository.dart';
import 'package:wanderly/features/chat/domain/chat_message.dart';
import 'package:wanderly/features/chat/domain/chat_meta.dart';

part 'chat_provider.g.dart';

@riverpod
Stream<List<ChatMeta>> chatList(ChatListRef ref) {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return Stream.value([]);
  return ref.watch(chatRepositoryProvider).watchChats(uid);
}

@riverpod
Stream<List<ChatMessage>> chatMessages(
  ChatMessagesRef ref,
  String chatId,
) {
  return ref.watch(chatRepositoryProvider).getMessages(chatId);
}

@riverpod
Stream<ChatMeta> chatMeta(ChatMetaRef ref, String chatId) {
  return ref.watch(chatRepositoryProvider).watchChatMeta(chatId);
}

@riverpod
class SendMessageNotifier extends _$SendMessageNotifier {
  @override
  Future<void> build() async {}

  Future<void> send(String chatId, String text) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || text.trim().isEmpty) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () async {
        await ref.read(chatRepositoryProvider).sendMessage(
              chatId: chatId,
              text: text.trim(),
              senderId: uid,
            );
        await ref.read(rankingServiceProvider).recordChatMessageSent(uid);
      },
    );
  }
}
