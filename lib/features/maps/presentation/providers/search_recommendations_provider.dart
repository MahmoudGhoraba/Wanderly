import 'dart:convert';

import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wanderly/core/services/ai_service.dart';
import 'package:wanderly/features/maps/data/place_repository.dart';
import 'package:wanderly/features/profile/presentation/providers/user_provider.dart';
import 'package:wanderly/shared/models/place_model.dart';
import 'package:wanderly/shared/models/user_model.dart';

part 'search_recommendations_provider.g.dart';

@riverpod
Future<List<PlaceModel>> aiRecommendations(AiRecommendationsRef ref) async {
  final places = ref.watch(placesCacheProvider);
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (places.isEmpty) return [];

  try {
    final model = ref.read(aiServiceProvider).buildModel(places, user);
    final prompt = [
      'Recommend up to 6 places for this user based on their preferences.',
      'Only use places from the provided list.',
      'Return ONLY a JSON array of place names, no extra text.',
    ].join(' ');

    final response =
        await model.generateContent([Content.text(prompt)]);
    final names = _parseNames(response.text ?? '');
    final results = _matchByName(places, names);
    if (results.isNotEmpty) return results;
  } catch (_) {
    // Fall back to a local heuristic below.
  }

  return _fallbackRecommendations(places, user);
}

List<String> _parseNames(String raw) {
  if (raw.trim().isEmpty) return const [];
  final start = raw.indexOf('[');
  final end = raw.lastIndexOf(']');
  if (start != -1 && end != -1 && end > start) {
    final jsonText = raw.substring(start, end + 1);
    try {
      final decoded = jsonDecode(jsonText);
      if (decoded is List) {
        return decoded
            .whereType<String>()
            .map((name) => name.trim())
            .where((name) => name.isNotEmpty)
            .toList();
      }
    } catch (_) {}
  }

  return raw
      .split('\n')
      .map((line) => line.replaceAll(RegExp(r'^[\-•\d\.)\s]+'), '').trim())
      .where((line) => line.isNotEmpty)
      .toList();
}

List<PlaceModel> _matchByName(List<PlaceModel> places, List<String> names) {
  final index = {
    for (final place in places) place.name.toLowerCase(): place,
  };
  final results = <PlaceModel>[];
  for (final name in names) {
    final match = index[name.toLowerCase()];
    if (match != null && !results.contains(match)) {
      results.add(match);
    }
  }
  return results.take(6).toList();
}

List<PlaceModel> _fallbackRecommendations(
  List<PlaceModel> places,
  UserModel? user,
) {
  var candidates = [...places];
  if (user != null && user.preferredCategories.isNotEmpty) {
    final preferred = user.preferredCategories.toSet();
    final filtered = candidates.where((p) => preferred.contains(p.category));
    if (filtered.isNotEmpty) {
      candidates = filtered.toList();
    }
  }
  if (user != null && user.budgetRange.isNotEmpty) {
    final filtered =
        candidates.where((p) => p.budgetRange == user.budgetRange).toList();
    if (filtered.isNotEmpty) {
      candidates = filtered;
    }
  }
  candidates.sort((a, b) => b.rating.compareTo(a.rating));
  return candidates.take(6).toList();
}
