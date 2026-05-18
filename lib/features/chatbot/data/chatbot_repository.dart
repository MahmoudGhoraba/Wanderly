import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wanderly/core/services/ai_service.dart';
import 'package:wanderly/shared/models/place_model.dart';
import 'package:wanderly/shared/models/user_model.dart';

part 'chatbot_repository.g.dart';

@Riverpod(keepAlive: true)
ChatbotRepository chatbotRepository(ChatbotRepositoryRef ref) {
  return ChatbotRepository(ref.read(aiServiceProvider));
}

class ChatbotRepository {
  ChatbotRepository(this._ai);

  final AiService _ai;
  ChatSession? _session;

  // Call this to reset the conversation context (e.g. on sign-out).
  void resetSession() => _session = null;

  Future<String> sendMessage(
    String text, {
    required List<PlaceModel> places,
    required UserModel? user,
    Position? position,
  }) async {
    const maxAttempts = 15; // Give enough retry attempts to try both backup keys and backup model candidates
    Object? lastError;

    for (int attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        final history = _session?.history.toList() ?? [];
        _session = _ai.buildModel(places, user, position).startChat(history: history);
        final response = await _session!.sendMessage(Content.text(text));
        final replyText = response.text?.trim();
        if (replyText != null && replyText.isNotEmpty) {
          return replyText;
        }
        throw StateError('Empty response text returned from Gemini API.');
      } catch (e) {
        lastError = e;
        final errorString = e.toString().toLowerCase();

        final isModelNotFoundError = errorString.contains('not found') ||
            errorString.contains('not supported') ||
            errorString.contains('404') ||
            errorString.contains('invalid model') ||
            errorString.contains('unsupported');

        final isQuotaOrKeyError = errorString.contains('quota') ||
            errorString.contains('resource_exhausted') ||
            errorString.contains('exhausted') ||
            errorString.contains('429') ||
            errorString.contains('api_key') ||
            errorString.contains('key');

        if ((isModelNotFoundError || isQuotaOrKeyError) && attempt < maxAttempts) {
          // Preserve exact conversation history
          final previousHistory = _session?.history.toList() ?? [];

          if (isModelNotFoundError) {
            debugPrint(
              '[ChatbotRepository] 🔄 Model "${_ai.activeModelName}" not found/supported. '
              'Rotating model candidate and retrying (Attempt $attempt of $maxAttempts)...',
            );
            _ai.rotateModel();
          } else {
            debugPrint(
              '[ChatbotRepository] 🔄 Key index ${_ai.currentKeyIndex} hit quota error: $e. '
              'Rotating to next API key and retrying (Attempt $attempt of $maxAttempts)...',
            );
            _ai.rotateKey();
          }

          // Force rebuild of session on the new key & model while preserving the exact same chat history!
          _session = _ai.buildModel(places, user, position).startChat(history: previousHistory);
          continue;
        }
        rethrow;
      }
    }

    throw lastError ?? StateError('Failed to send message after $maxAttempts attempts.');
  }
}
