import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:wanderly/core/utils/geohash_utils.dart';

class FirestoreSeeder {
  static const String _collectionPath = 'places';
  static const int _batchLimit = 400;

  static Future<void> seedCairoPlaces() async {
    final firestore = FirebaseFirestore.instance;
    final batch = firestore.batch();
    final collection = firestore.collection(_collectionPath);

    final List<Map<String, dynamic>> cairoPlaces = [
      // HISTORIC
      {
        "name": "The Great Pyramids of Giza",
        "description": "The last remaining wonder of the ancient world.",
        "lat": 29.9792, "lng": 31.1342,
        "category": "Historic", "rating": 4.9
      },
      {
        "name": "Saladin Citadel",
        "description": "A medieval Islamic-era fortification with panoramic city views.",
        "lat": 30.0299, "lng": 31.2611,
        "category": "Historic", "rating": 4.7
      },
      {
        "name": "Coptic Cairo",
        "description": "Part of Old Cairo which encompasses the Babylon Fortress and Hanging Church.",
        "lat": 30.0059, "lng": 31.2301,
        "category": "Historic", "rating": 4.6
      },
      // PARKS
      {
        "name": "Al-Azhar Park",
        "description": "A beautiful green space with views of the Citadel and old city.",
        "lat": 30.0406, "lng": 31.2648,
        "category": "Parks", "rating": 4.8
      },
      {
        "name": "The Aquarium Grotto Garden",
        "description": "Unique clay formations and a peaceful escape in Zamalek.",
        "lat": 30.0575, "lng": 31.2195,
        "category": "Parks", "rating": 4.4
      },
      {
        "name": "Merryland Park",
        "description": "A historic recreational park in Heliopolis.",
        "lat": 30.0919, "lng": 31.3135,
        "category": "Parks", "rating": 4.2
      },
      // FOOD
      {
        "name": "Abou Tarek",
        "description": "The most famous place in Egypt for authentic Koshary.",
        "lat": 30.0519, "lng": 31.2382,
        "category": "Food", "rating": 4.7
      },
      {
        "name": "Zoba (Zamalek)",
        "description": "Modern gourmet twist on Egyptian street food.",
        "lat": 30.0601, "lng": 31.2185,
        "category": "Food", "rating": 4.5
      },
      {
        "name": "Naguib Mahfouz Cafe",
        "description": "Historic dining inside the heart of Khan el-Khalili.",
        "lat": 30.0475, "lng": 31.2618,
        "category": "Food", "rating": 4.4
      },
      {
        "name": "Andrea Mariouteya",
        "description": "Famous for grilled chicken and beautiful outdoor atmosphere.",
        "lat": 29.9880, "lng": 31.1440,
        "category": "Food", "rating": 4.6
      },
      // MISC/EXPERIENCE
      {
        "name": "Cairo Opera House",
        "description": "The main performing arts venue in the Egyptian capital.",
        "lat": 30.0427, "lng": 31.2238,
        "category": "Historic", "rating": 4.7
      },
      {
        "name": "Manial Palace",
        "description": "A unique Ottoman-era palace and museum.",
        "lat": 30.0278, "lng": 31.2291,
        "category": "Historic", "rating": 4.5
      },
    ];

    for (var place in cairoPlaces) {
      place['geohash'] = GeoHashUtils.encode(
        place['lat'] as double,
        place['lng'] as double,
        precision: 5,
      );
      // Check for duplicate by name before adding
      final existing = await collection.where('name', isEqualTo: place['name']).get();
      if (existing.docs.isEmpty) {
        final docRef = collection.doc();
        batch.set(docRef, place);
      }
    }

    await batch.commit();
    debugPrint("🎯 Successfully seeded ${cairoPlaces.length} places to Cairo!");
  }

  static Future<void> backfillPlaceGeohashes() async {
    final firestore = FirebaseFirestore.instance;
    final collection = firestore.collection(_collectionPath);

    final snapshots = <QuerySnapshot<Map<String, dynamic>>>[
      await collection.where('geohash', isNull: true).get(),
      await collection.where('geohash', isEqualTo: '').get(),
    ];

    final docs = <QueryDocumentSnapshot<Map<String, dynamic>>>{};
    for (final snap in snapshots) {
      for (final doc in snap.docs) {
        docs.add(doc);
      }
    }

    if (docs.isEmpty) {
      debugPrint('No places missing geohash.');
      return;
    }

    var batch = firestore.batch();
    var count = 0;

    for (final doc in docs) {
      final data = doc.data();
      final lat = (data['lat'] as num?)?.toDouble();
      final lng = (data['lng'] as num?)?.toDouble();
      if (lat == null || lng == null) continue;

      batch.update(doc.reference, {
        'geohash': GeoHashUtils.encode(lat, lng, precision: 5),
      });
      count++;

      if (count % _batchLimit == 0) {
        await batch.commit();
        batch = firestore.batch();
      }
    }

    await batch.commit();
    debugPrint('Backfilled geohash for $count places.');
  }
}