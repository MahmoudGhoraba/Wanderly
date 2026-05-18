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

  // MyMemory — free, no API key, 5 000 chars/day anonymous
  // Docs: https://mymemory.translated.net/doc/spec.php
  static const _endpoint = 'https://api.mymemory.translated.net/get';

  CollectionReference<Map<String, dynamic>> get _translations =>
      _firestore.collection('translations');

  /// Translates [text] to [targetLanguage] (ISO-639-1 code, e.g. 'ar', 'fr').
  /// Returns original text immediately if [targetLanguage] is empty / 'en'.
  Future<TranslationResult> translate({
    required String text,
    required String targetLanguage,
  }) {
    final normalized = text.trim();
    final target = targetLanguage.trim().toLowerCase();

    if (normalized.isEmpty || target.isEmpty || target == 'en') {
      return Future.value(
        TranslationResult(
          translatedText: text,
          fromCache: true,
          hadError: false,
        ),
      );
    }

    final key = _buildKey(normalized, target);
    return _inFlight.putIfAbsent(
      key,
      () => _translateInternal(originalText: normalized, targetLanguage: target),
    );
  }

  Future<TranslationResult> _translateInternal({
    required String originalText,
    required String targetLanguage,
  }) async {
    final key = _buildKey(originalText, targetLanguage);
    try {
      // ── 1. Firestore cache ──────────────────────────────────────────────
      final cached = await _translations.doc(key).get();
      final data = cached.data();
      if (data != null) {
        return TranslationResult(
          translatedText: (data['translatedText'] as String?) ?? originalText,
          fromCache: true,
          hadError: false,
        );
      }

      // ── 2. MyMemory API ─────────────────────────────────────────────────
      final uri = Uri.parse(_endpoint).replace(queryParameters: {
        'q': originalText,
        'langpair': 'en|$targetLanguage',
        'de': 'wanderly@app.dev', // polite e-mail increases rate limit
      });

      final response = await _client.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final translated =
            (decoded['responseData']?['translatedText'] as String?)?.trim();

        if (translated != null &&
            translated.isNotEmpty &&
            translated != originalText) {
          // ── 3. Cache in Firestore ───────────────────────────────────────
          await _translations.doc(key).set({
            'originalText': originalText,
            'translatedText': translated,
            'targetLanguage': targetLanguage,
            'createdAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));

          return TranslationResult(
            translatedText: translated,
            fromCache: false,
            hadError: false,
          );
        }
      }
    } catch (_) {
      // Fall through to fallback.
    } finally {
      _inFlight.remove(key);
    }

    return TranslationResult(
      translatedText: originalText,
      fromCache: false,
      hadError: true,
    );
  }

  String _buildKey(String text, String targetLanguage) {
    final digest = sha1.convert(utf8.encode(text)).toString();
    return 'tr_${digest}_$targetLanguage';
  }
}
