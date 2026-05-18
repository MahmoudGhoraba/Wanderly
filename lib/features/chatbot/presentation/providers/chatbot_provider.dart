import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wanderly/core/services/location_service.dart';
import 'package:wanderly/features/chatbot/data/chatbot_repository.dart';
import 'package:wanderly/features/chatbot/domain/chat_message.dart';
import 'package:wanderly/features/maps/data/place_repository.dart';
import 'package:wanderly/features/profile/presentation/providers/user_provider.dart';
import 'package:wanderly/features/chatbot/presentation/providers/ai_chat_calls_provider.dart';

part 'chatbot_provider.g.dart';

@Riverpod(keepAlive: true)
class Chatbot extends _$Chatbot {
  @override
  List<ChatMessage> build() => [
        ChatMessage(
          text: "Hi! I'm Wanderly AI. Ask me which spots to visit and "
              "I'll tailor suggestions to your taste.",
          isUser: false,
          timestamp: DateTime.now(),
        ),
      ];

  Future<void> send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    // Append the user message + typing indicator immediately.
    state = [
      ...state,
      ChatMessage(text: trimmed, isUser: true, timestamp: DateTime.now()),
      ChatMessage(text: '', isUser: false, timestamp: DateTime.now(), isTyping: true),
    ];

    try {
      final places = ref.read(rawPlacesProvider).valueOrNull ?? [];
      final user = ref.read(currentUserProvider).valueOrNull;

      // Await the location future with a 2-second timeout, so it actually waits to fetch the GPS coordinates
      // instead of immediately returning null if the future was in a loading state!
      Position? position;
      try {
        position = await ref.read(userLocationProvider.future).timeout(
              const Duration(seconds: 2),
            );
      } catch (_) {
        position = null;
      }

      // Check limits before sending
      if (!(user?.isPremium ?? false)) {
        final currentCalls = ref.read(aiChatCallsProvider);
        if (currentCalls >= 10) {
          state = [
            ...state.where((m) => !m.isTyping),
            ChatMessage(
              text: 'You have reached your Free Tier limit of 10 AI Chat calls. Upgrade to Pro for unlimited AI interactions!',
              isUser: false,
              timestamp: DateTime.now(),
            ),
          ];
          return;
        }
      }

      final reply = await ref.read(chatbotRepositoryProvider).sendMessage(
            trimmed,
            places: places,
            user: user,
            position: position,
          );

      // Replace the typing indicator with the real reply.
      state = [
        ...state.where((m) => !m.isTyping),
        ChatMessage(text: reply, isUser: false, timestamp: DateTime.now()),
      ];
      
      // Increment only on success and if not premium
      if (!(user?.isPremium ?? false)) {
        ref.read(aiChatCallsProvider.notifier).increment();
      }
    } catch (e, st) {
      debugPrint('[Chatbot] ❌ Error sending message: $e');
      debugPrint('[Chatbot] $st');

      final errorText = e.toString().contains('API key') || e.toString().contains('GEMINI')
          ? 'AI key not configured. Add GEMINI_API_KEY to your .env file.'
          : 'Something went wrong. Please try again.';

      state = [
        ...state.where((m) => !m.isTyping),
        ChatMessage(text: errorText, isUser: false, timestamp: DateTime.now()),
      ];
    }
  }
}
