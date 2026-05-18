import 'package:algolia_client_search/algolia_client_search.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wanderly/shared/models/place_model.dart';

class AlgoliaService {
  AlgoliaService()
      : _searchClient = SearchClient(
          appId: dotenv.env['Application_ID'] ?? '',
          apiKey: dotenv.env['Search_API_Key'] ?? '',
        ),
        _writeClient = SearchClient(
          appId: dotenv.env['Application_ID'] ?? '',
          apiKey: dotenv.env['Write_API_Key'] ?? '',
        ) {
    final appId = dotenv.env['Application_ID'] ?? '';
    final searchKey = dotenv.env['Search_API_Key'] ?? '';
    final writeKey = dotenv.env['Write_API_Key'] ?? '';

    debugPrint('Wanderly AlgoliaService Initializing:');
    debugPrint(' - App ID: ${appId.isNotEmpty ? appId : "MISSING/EMPTY (Did you do a Hot Restart?)"}');
    debugPrint(' - Search Key: ${searchKey.isNotEmpty ? "LOADED" : "MISSING/EMPTY (Did you do a Hot Restart?)"}');
    debugPrint(' - Write Key: ${writeKey.isNotEmpty ? "LOADED" : "MISSING/EMPTY (Did you do a Hot Restart?)"}');
  }

  final SearchClient _searchClient;
  final SearchClient _writeClient;

  static const String _indexName = 'places_index';

  Future<List<String>> searchPlaces(String query, {int hitsPerPage = 100}) async {
    if (query.trim().isEmpty) return const [];
    try {
      final searchParams = SearchParamsObject(
        query: query,
        hitsPerPage: hitsPerPage,
      );

      final response = await _searchClient.searchSingleIndex(
        indexName: _indexName,
        searchParams: searchParams,
      );

      final List<String> results = [];
      for (final hit in response.hits) {
        final objectID = hit.objectID;
        if (objectID.isNotEmpty) {
          results.add(objectID);
        }
      }
      return results;
    } catch (e) {
      debugPrint('Algolia search error: $e');
      return const [];
    }
  }

  Future<void> indexPlace(PlaceModel place) async {
    try {
      final body = {
        'objectID': place.id,
        'name': place.name,
        'description': place.description,
      };
      await _writeClient.saveObject(
        indexName: _indexName,
        body: body,
      );
      debugPrint('Successfully indexed place (name & description only): ${place.name}');
    } catch (e) {
      debugPrint('Algolia index error: $e');
    }
  }

  Future<void> deletePlace(String placeId) async {
    try {
      await _writeClient.deleteObject(
        indexName: _indexName,
        objectID: placeId,
      );
      debugPrint('Successfully deleted place from Algolia: $placeId');
    } catch (e) {
      debugPrint('Algolia delete error: $e');
    }
  }
}

final algoliaServiceProvider = Provider<AlgoliaService>((ref) => AlgoliaService());
