import 'package:cloud_firestore/cloud_firestore.dart';

enum ReminderTrigger {
  enter,
  exit,
}

extension ReminderTriggerX on ReminderTrigger {
  String get key {
    switch (this) {
      case ReminderTrigger.enter:
        return 'enter';
      case ReminderTrigger.exit:
        return 'exit';
    }
  }

  String get label {
    switch (this) {
      case ReminderTrigger.enter:
        return 'Enter area';
      case ReminderTrigger.exit:
        return 'Exit area';
    }
  }

  static ReminderTrigger fromKey(String value) {
    switch (value) {
      case 'enter':
        return ReminderTrigger.enter;
      case 'exit':
        return ReminderTrigger.exit;
      default:
        return ReminderTrigger.enter;
    }
  }
}

class PlaceReminder {
  const PlaceReminder({
    required this.id,
    required this.userId,
    required this.placeId,
    required this.placeName,
    required this.lat,
    required this.lng,
    required this.radiusMeters,
    required this.trigger,
    required this.message,
    required this.isActive,
    required this.activeDays,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String placeId;
  final String placeName;
  final double lat;
  final double lng;
  final double radiusMeters;
  final ReminderTrigger trigger;
  final String message;
  final bool isActive;
  final List<int> activeDays; // 1 = Monday, 7 = Sunday
  final DateTime createdAt;

  factory PlaceReminder.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;
    final triggerKey = (data['triggerType'] as String?) ??
        (data['trigger'] as String?) ??
        'enter';
    final rawDays = data['activeDays'] as List<dynamic>?;
    final activeDays = rawDays == null || rawDays.isEmpty
      ? const [1, 2, 3, 4, 5, 6, 7]
      : rawDays.map((d) => (d as num).toInt()).toList();
    return PlaceReminder(
      id: doc.id,
      userId: data['userId'] as String,
      placeId: data['placeId'] as String,
      placeName: (data['placeName'] as String?) ?? '',
      lat: (data['lat'] as num).toDouble(),
      lng: (data['lng'] as num).toDouble(),
      radiusMeters: (data['radiusMeters'] as num?)?.toDouble() ?? 250,
      trigger: ReminderTriggerX.fromKey(triggerKey),
      message: (data['message'] as String?) ??
          (data['note'] as String?) ??
          '',
      isActive: (data['isActive'] as bool?) ??
          (data['enabled'] as bool?) ??
          true,
      activeDays: activeDays,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'userId': userId,
        'placeId': placeId,
        'placeName': placeName,
        'lat': lat,
        'lng': lng,
        'radiusMeters': radiusMeters,
        'triggerType': trigger.key,
        'message': message,
        'isActive': isActive,
        'activeDays': activeDays,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}
