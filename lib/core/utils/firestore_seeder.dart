import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:wanderly/core/utils/geohash_utils.dart';

class FirestoreSeeder {
  static const String _collectionPath = 'places';
  static const String _usersPath = 'users';
  static const int _batchLimit = 400;

  static const String demoGoldUid = 'demo_super_gold';
  static const String demoSilverUid = 'demo_super_silver';
  static const String demoBronzeUid = 'demo_super_bronze';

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

  static Future<void> seedDemoSuperUsers() async {
    final firestore = FirebaseFirestore.instance;
    final users = firestore.collection(_usersPath);

    final demoUsers = [
      {
        'uid': demoGoldUid,
        'email': 'gold@wanderly.dev',
        'displayName': 'Gold Explorer',
        'photoUrl': '',
        'favoriteIds': <String>[],
        'preferredCategories': <String>['Outdoor', 'Historic'],
        'budgetRange': '€€€',
        'contributionScore': 210,
        'placesCount': 18,
        'reviewsCount': 22,
        'chatsCount': 48,
        'helpfulCount': 9,
        'isSuperUser': true,
        'superTier': 'Gold',
        'superBadges': <String>[
          'Top Explorer',
          'Helpful Reviewer',
          'Chat Helper',
          'Community Helper',
          'Rising Star',
        ],
        'isPremium': true,
      },
      {
        'uid': demoSilverUid,
        'email': 'silver@wanderly.dev',
        'displayName': 'Silver Guide',
        'photoUrl': '',
        'favoriteIds': <String>[],
        'preferredCategories': <String>['Food', 'Parks'],
        'budgetRange': '€€',
        'contributionScore': 120,
        'placesCount': 8,
        'reviewsCount': 16,
        'chatsCount': 25,
        'helpfulCount': 4,
        'isSuperUser': true,
        'superTier': 'Silver',
        'superBadges': <String>[
          'Helpful Reviewer',
          'Rising Star',
        ],
        'isPremium': false,
      },
      {
        'uid': demoBronzeUid,
        'email': 'bronze@wanderly.dev',
        'displayName': 'Bronze Helper',
        'photoUrl': '',
        'favoriteIds': <String>[],
        'preferredCategories': <String>['Cafes', 'Nature'],
        'budgetRange': '€',
        'contributionScore': 70,
        'placesCount': 4,
        'reviewsCount': 6,
        'chatsCount': 12,
        'helpfulCount': 2,
        'isSuperUser': true,
        'superTier': 'Bronze',
        'superBadges': <String>['Rising Star'],
        'isPremium': false,
      },
    ];

    final batch = firestore.batch();
    for (final user in demoUsers) {
      final uid = user['uid'] as String;
      final ref = users.doc(uid);
      batch.set(ref, user, SetOptions(merge: true));
    }

    await batch.commit();
    debugPrint('Seeded demo super users.');
  }

  static Future<void> seedNewCairoPlaces() async {
    final firestore = FirebaseFirestore.instance;
    final batch = firestore.batch();
    final collection = firestore.collection(_collectionPath);

    final List<Map<String, dynamic>> newCairoPlaces = [
      {
        'name': 'Cairo Festival City Mall',
        'description': 'Open-air mall with dining, shopping, and cinemas.',
        'lat': 30.0309,
        'lng': 31.4076,
        'category': 'Shopping',
        'rating': 4.6,
        'creatorUid': demoGoldUid,
      },
      {
        'name': 'The Spot Mall',
        'description': 'Lifestyle destination with cafes and restaurants.',
        'lat': 30.0157,
        'lng': 31.4190,
        'category': 'Food',
        'rating': 4.4,
        'creatorUid': demoSilverUid,
      },
      {
        'name': 'Point 90 Mall',
        'description': 'Modern mall with boutiques and restaurants.',
        'lat': 30.0245,
        'lng': 31.4726,
        'category': 'Shopping',
        'rating': 4.5,
        'creatorUid': demoGoldUid,
      },
      {
        'name': 'Arabella Plaza',
        'description': 'Family-friendly plaza with food and cafes.',
        'lat': 30.0150,
        'lng': 31.4560,
        'category': 'Cafes',
        'rating': 4.2,
        'creatorUid': demoBronzeUid,
      },
      {
        'name': 'Lake View',
        'description': 'Scenic lake area with walking paths.',
        'lat': 30.0258,
        'lng': 31.5106,
        'category': 'Nature',
        'rating': 4.3,
        'creatorUid': demoBronzeUid,
      },
      {
        'name': 'AUC New Cairo Campus',
        'description': 'Iconic campus architecture and open courtyards.',
        'lat': 30.0178,
        'lng': 31.4997,
        'category': 'Landmarks',
        'rating': 4.7,
        'creatorUid': demoSilverUid,
      },
      {
        'name': 'Mivida Boulevard',
        'description': 'Outdoor boulevard with dining and events.',
        'lat': 30.0035,
        'lng': 31.5294,
        'category': 'Outdoor',
        'rating': 4.4,
        'creatorUid': demoGoldUid,
      },
      {
        'name': 'Swan Lake Residences',
        'description': 'Lakeside community with calm walks.',
        'lat': 30.0109,
        'lng': 31.4914,
        'category': 'Parks',
        'rating': 4.1,
        'creatorUid': demoSilverUid,
      },
      {
        'name': 'Downtown Katameya',
        'description': 'Upscale mixed-use area with cafes and shops.',
        'lat': 30.0019,
        'lng': 31.4688,
        'category': 'Restaurants',
        'rating': 4.5,
        'creatorUid': demoGoldUid,
      },
      {
        'name': 'Wadi Degla Protectorate Gate',
        'description': 'Gateway to trails and desert hikes.',
        'lat': 29.9629,
        'lng': 31.3001,
        'category': 'Adventure',
        'rating': 4.6,
        'creatorUid': demoBronzeUid,
      },
    ];

    for (var place in newCairoPlaces) {
      place['geohash'] = GeoHashUtils.encode(
        place['lat'] as double,
        place['lng'] as double,
        precision: 5,
      );
      final existing =
          await collection.where('name', isEqualTo: place['name']).get();
      if (existing.docs.isEmpty) {
        final docRef = collection.doc();
        batch.set(docRef, place);
      }
    }

    await batch.commit();
    debugPrint(
        "🌆 Successfully seeded ${newCairoPlaces.length} places to New Cairo!");
  }

  static Future<void> seedWorldPlaces() async {
    final firestore = FirebaseFirestore.instance;
    final batch = firestore.batch();
    final collection = firestore.collection(_collectionPath);

    final List<Map<String, dynamic>> worldPlaces = [
      {
        'name': 'Eiffel Tower',
        'description': 'An iconic 19th-century iron landmark on the Champ de Mars in Paris, France.',
        'lat': 48.8584,
        'lng': 2.2945,
        'category': 'Historic',
        'rating': 4.8,
        'creatorUid': demoGoldUid,
      },
      {
        'name': 'Statue of Liberty',
        'description': 'Colossal neoclassical sculpture on Liberty Island in New York Harbor.',
        'lat': 40.6892,
        'lng': -74.0445,
        'category': 'Historic',
        'rating': 4.7,
        'creatorUid': demoSilverUid,
      },
      {
        'name': 'The Colosseum',
        'description': 'An iconic Roman amphitheater located in the heart of Rome, Italy.',
        'lat': 41.8902,
        'lng': 12.4922,
        'category': 'Historic',
        'rating': 4.9,
        'creatorUid': demoGoldUid,
      },
      {
        'name': 'Taj Mahal',
        'description': 'An immense mausoleum of white marble in Agra, Uttar Pradesh, India.',
        'lat': 27.1751,
        'lng': 78.0421,
        'category': 'Historic',
        'rating': 4.9,
        'creatorUid': demoSilverUid,
      },
      {
        'name': 'Sydney Opera House',
        'description': 'A multi-venue performing arts centre in Sydney, Australia.',
        'lat': -33.8568,
        'lng': 151.2153,
        'category': 'Landmarks',
        'rating': 4.8,
        'creatorUid': demoGoldUid,
      },
      {
        'name': 'Mount Fuji',
        'description': 'Japan\'s active volcano and tallest peak, famous for its symmetrical snow-capped cone.',
        'lat': 35.3606,
        'lng': 138.7274,
        'category': 'Nature',
        'rating': 4.9,
        'creatorUid': demoBronzeUid,
      },
      {
        'name': 'Machu Picchu',
        'description': 'An Incan citadel set high in the Andes Mountains in Peru.',
        'lat': -13.1631,
        'lng': -72.5450,
        'category': 'Historic',
        'rating': 4.9,
        'creatorUid': demoGoldUid,
      },
      {
        'name': 'Central Park',
        'description': 'An expansive and famous urban park in the center of Manhattan, New York.',
        'lat': 40.7851,
        'lng': -73.9682,
        'category': 'Parks',
        'rating': 4.7,
        'creatorUid': demoBronzeUid,
      },
      {
        'name': 'Grand Canyon National Park',
        'description': 'Powerful and inspiring landscape in Arizona, USA, with immense canyon views.',
        'lat': 36.0544,
        'lng': -112.1401,
        'category': 'Nature',
        'rating': 4.9,
        'creatorUid': demoSilverUid,
      },
      {
        'name': 'Christ the Redeemer',
        'description': 'Art Deco statue of Jesus Christ in Rio de Janeiro, Brazil.',
        'lat': -22.9519,
        'lng': -43.2105,
        'category': 'Landmarks',
        'rating': 4.8,
        'creatorUid': demoGoldUid,
      },
      {
        'name': 'Great Wall of China',
        'description': 'Ancient defensive walls built across the historical northern borders of China.',
        'lat': 40.4319,
        'lng': 116.5704,
        'category': 'Historic',
        'rating': 4.8,
        'creatorUid': demoSilverUid,
      },
      {
        'name': 'Table Mountain',
        'description': 'A flat-topped mountain forming a prominent landmark overlooking Cape Town in South Africa.',
        'lat': -33.9628,
        'lng': 18.4098,
        'category': 'Nature',
        'rating': 4.9,
        'creatorUid': demoBronzeUid,
      },
    ];

    for (var place in worldPlaces) {
      place['geohash'] = GeoHashUtils.encode(
        place['lat'] as double,
        place['lng'] as double,
        precision: 5,
      );
      final existing =
          await collection.where('name', isEqualTo: place['name']).get();
      if (existing.docs.isEmpty) {
        final docRef = collection.doc();
        batch.set(docRef, place);
      }
    }

    await batch.commit();
    debugPrint(
        "🌍 Successfully seeded ${worldPlaces.length} world-famous places!");
  }
}