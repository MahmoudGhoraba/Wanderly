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
  }) async {
    _session ??= _ai.buildModel(places, user).startChat();
    final response = await _session!.sendMessage(Content.text(text));
    return response.text?.trim().isNotEmpty == true
        ? response.text!.trim()
        : 'Sorry, I could not generate a response. Please try again.';
  }
}
