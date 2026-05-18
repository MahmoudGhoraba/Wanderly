import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

final translationServiceProvider = Provider<TranslationService>((ref) {
  return TranslationService();
});

class TranslationResult {
  TranslationResult({
    required this.translatedText,
    required this.fromCache,
    required this.hadError,
  });

  final String translatedText;
  final bool fromCache;
  final bool hadError;
}

class TranslationService {
  TranslationService({
    FirebaseFirestore? firestore,
    http.Client? client,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _client = client ?? http.Client();

  final FirebaseFirestore _firestore;
  final http.Client _client;
  final Map<String, Future<TranslationResult>> _inFlight = {};

  static const _endpoint = 'https://libretranslate.com/translate';

  CollectionReference<Map<String, dynamic>> get _translations =>
      _firestore.collection('translations');

  Future<TranslationResult> translate({
    required String text,
    required String targetLanguage,
  }) {
    final normalized = text.trim();
    if (normalized.isEmpty || targetLanguage.trim().isEmpty) {
      return Future.value(
        TranslationResult(
          translatedText: text,
          fromCache: true,
          hadError: false,
        ),
      );
    }

    final key = _buildKey(normalized, targetLanguage);
    return _inFlight.putIfAbsent(key, () => _translateInternal(
          originalText: normalized,
          targetLanguage: targetLanguage.trim(),
        ));
  }

  Future<TranslationResult> _translateInternal({
    required String originalText,
    required String targetLanguage,
  }) async {
    try {
      final cached = await _translations.doc(_buildKey(originalText, targetLanguage)).get();
      final data = cached.data();
      if (data != null) {
        return TranslationResult(
          translatedText: (data['translatedText'] as String?) ?? originalText,
          fromCache: true,
          hadError: false,
        );
      }

      final response = await _client.post(
        Uri.parse(_endpoint),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode({
          'q': originalText,
          'source': 'auto',
          'target': targetLanguage,
          'format': 'text',
        }),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final translated = (decoded['translatedText'] as String?)?.trim();
        if (translated != null && translated.isNotEmpty) {
          await _translations.doc(_buildKey(originalText, targetLanguage)).set({
            'originalText': originalText,
            'translatedText': translated,
            'targetLanguage': targetLanguage,
          }, SetOptions(merge: true));

          return TranslationResult(
            translatedText: translated,
            fromCache: false,
            hadError: false,
          );
        }
      }
    } catch (_) {
      // Fall through to fallback below.
    } finally {
      _inFlight.remove(_buildKey(originalText, targetLanguage));
    }

    return TranslationResult(
      translatedText: originalText,
      fromCache: false,
      hadError: true,
    );
  }

  String _buildKey(String text, String targetLanguage) {
    final digest = sha1.convert(utf8.encode(text)).toString();
    return 'translation_${digest}_$targetLanguage';
  }
}
