import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wanderly/shared/models/place_model.dart';
import 'package:wanderly/shared/models/user_model.dart';

part 'ai_service.g.dart';

@Riverpod(keepAlive: true)
AiService aiService(AiServiceRef ref) => AiService();

class AiService {
  final List<String> _modelCandidates = [
    'gemini-3.1-flash-lite',
    'gemini-2.5-flash',
    'gemini-2.5-flash-lite',
    'gemini-3-flash',
    'gemini-1.5-flash',
  ];

  int _currentModelIndex = 0;
  int _currentKeyIndex = 0;
  List<String> _cachedKeys = [];

  List<String> _loadKeysPool() {
    if (_cachedKeys.isNotEmpty) return _cachedKeys;

    final pool = <String>[];
    final primary = dotenv.env['GEMINI_API_KEY'] ?? '';
    if (primary.trim().isNotEmpty) {
      pool.add(primary.trim());
    }

    for (int i = 1; i <= 10; i++) {
      final key = dotenv.env['GEMINI_API_KEY_$i'] ?? '';
      if (key.trim().isNotEmpty) {
        pool.add(key.trim());
      }
    }

    _cachedKeys = pool;
    return pool;
  }

  int get totalKeysCount => _loadKeysPool().length;
  int get totalModelsCount => _modelCandidates.length;
  int get currentKeyIndex => _currentKeyIndex;
  int get currentModelIndex => _currentModelIndex;

  String get activeKey {
    final pool = _loadKeysPool();
    if (pool.isEmpty) return '';
    return pool[_currentKeyIndex % pool.length];
  }

  String get activeModelName {
    return _modelCandidates[_currentModelIndex % _modelCandidates.length];
  }

  void rotateKey() {
    final pool = _loadKeysPool();
    if (pool.isEmpty) return;
    _currentKeyIndex = (_currentKeyIndex + 1) % pool.length;
    debugPrint('[AiService] 🔄 Rotated to API key index $_currentKeyIndex / ${pool.length}');
  }

  void rotateModel() {
    _currentModelIndex = (_currentModelIndex + 1) % _modelCandidates.length;
    debugPrint('[AiService] 🔄 Rotated to model candidate: $activeModelName');
  }

  GenerativeModel buildModel(List<PlaceModel> places, UserModel? user, [Position? position]) {
    final key = activeKey;
    final modelName = activeModelName;

    if (key.isEmpty) {
      debugPrint('[AiService] ❌ No Gemini API keys found in .env');
      throw StateError(
        'Gemini API key is missing. Add GEMINI_API_KEY to your .env file.',
      );
    }

    debugPrint(
      '[AiService] ✓ Building model "$modelName" with key index $_currentKeyIndex '
      '(${key.length} chars, starts: ${key.substring(0, 4)}…)',
    );

    return GenerativeModel(
      model: modelName,
      apiKey: key,
      systemInstruction: Content.system(_systemPrompt(places, user, position)),
    );
  }

  String _systemPrompt(List<PlaceModel> places, UserModel? user, Position? position) {
    final buf = StringBuffer()
      ..writeln('You are Wanderly AI, a friendly and knowledgeable global travel guide.')
      ..writeln('Help users discover, explore, and choose interesting places all around the world.')
      ..writeln('Be warm, concise, and highly conversational. Keep responses to 2–4 sentences unless listing multiple options.')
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

    if (position != null) {
      buf
        ..writeln('User current GPS location:')
        ..writeln('  Latitude: ${position.latitude.toStringAsFixed(6)}')
        ..writeln('  Longitude: ${position.longitude.toStringAsFixed(6)}')
        ..writeln('Important: Whenever you recommend spots near their current location, feel free to mention their approximate distance from the user if relevant.')
        ..writeln();
    }

    if (places.isNotEmpty) {
      buf
        ..writeln('Curated spots currently available in the user\'s local app view:')
        ..writeln(
          places.map((p) {
            String distanceStr = '';
            if (position != null) {
              final distanceInMeters = Geolocator.distanceBetween(
                position.latitude,
                position.longitude,
                p.lat,
                p.lng,
              );
              if (distanceInMeters >= 1000) {
                distanceStr = ' (${(distanceInMeters / 1000).toStringAsFixed(1)} km away)';
              } else {
                distanceStr = ' (${distanceInMeters.toStringAsFixed(0)} m away)';
              }
            }
            return '  - **${p.name}** in ${p.category} (★${p.rating.toStringAsFixed(1)}): ${p.description}$distanceStr';
          }).join('\n'),
        )
        ..writeln()
        ..writeln(
          'Rule: whenever you mention a specific place that is in the curated list above, '
          'wrap it in **double asterisks** (e.g., **Al-Azhar Park**) so the app can render it as a tappable link.',
        )
        ..writeln();
    }

    buf.writeln(
      'Rule: If the user asks about cities, countries, or locations not covered in the curated list above, '
      'use your comprehensive global knowledge to suggest amazing local secrets, historical landmarks, '
      'and culinary spots. Just kindly let the user know they are outside the current curated in-app database!',
    );

    return buf.toString();
  }
}
