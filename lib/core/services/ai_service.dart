import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wanderly/shared/models/place_model.dart';
import 'package:wanderly/shared/models/user_model.dart';

part 'ai_service.g.dart';

@Riverpod(keepAlive: true)
AiService aiService(AiServiceRef ref) => AiService();

class AiService {
  static const _modelName = 'gemini-flash-latest';

  GenerativeModel buildModel(List<PlaceModel> places, UserModel? user) {
    final apiKey = dotenv.env['GEMINI_API_KEY'] ?? '';

    if (apiKey.isEmpty) {
      debugPrint('[AiService] ❌ GEMINI_API_KEY is missing or empty in .env');
      throw StateError(
        'Gemini API key is missing. Add GEMINI_API_KEY to your .env file.',
      );
    }

    debugPrint('[AiService] ✓ GEMINI_API_KEY loaded (${apiKey.length} chars, starts: ${apiKey.substring(0, 4)}…)');

    return GenerativeModel(
      model: _modelName,
      apiKey: apiKey,
      systemInstruction: Content.system(_systemPrompt(places, user)),
    );
  }

  String _systemPrompt(List<PlaceModel> places, UserModel? user) {
    final buf = StringBuffer()
      ..writeln('You are Wanderly AI, a friendly and knowledgeable travel guide for Cairo, Egypt.')
      ..writeln('Help users discover and choose places. Be warm, concise, and conversational.')
      ..writeln('Keep responses to 2–4 sentences unless listing multiple options.')
      ..writeln();

    if (user != null) {
      buf
        ..writeln('User preferences:')
        ..writeln('  Budget: ${user.budgetRange.isEmpty ? "not specified" : user.budgetRange}')
        ..writeln(
          '  Favourite categories: ${user.preferredCategories.isEmpty ? "any" : user.preferredCategories.join(", ")}',
        )
        ..writeln();
    }

    buf
      ..writeln('Places currently available in the app:')
      ..writeln(
        places
            .map((p) =>
                '  - **${p.name}** (${p.category}, ★${p.rating.toStringAsFixed(1)}): ${p.description}')
            .join('\n'),
      )
      ..writeln()
      ..writeln(
        'Rule: whenever you mention a specific place by name, wrap it in **double asterisks** '
        'so the app can render it as a tappable link. '
        'Only recommend places from the list above.',
      );

    return buf.toString();
  }
}
