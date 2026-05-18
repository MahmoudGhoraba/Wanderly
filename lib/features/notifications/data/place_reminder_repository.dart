import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wanderly/shared/models/place_reminder.dart';

class PlaceReminderRepository {
  PlaceReminderRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _reminders(String uid) => _firestore
      .collection('users')
      .doc(uid)
      .collection('place_reminders');

  Stream<List<PlaceReminder>> watchReminders(String uid) {
    return _reminders(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(PlaceReminder.fromFirestore).toList());
  }

  Future<void> addReminder(String uid, PlaceReminder reminder) async {
    await _reminders(uid).add(reminder.toFirestore());
  }

  Future<void> updateReminder(
    String uid,
    String reminderId, {
    required ReminderTrigger trigger,
    required double radiusMeters,
    required String note,
    required bool enabled,
    required List<int> activeDays,
  }) async {
    await _reminders(uid).doc(reminderId).update({
      'triggerType': trigger.key,
      'radiusMeters': radiusMeters,
      'message': note,
      'isActive': enabled,
      'activeDays': activeDays,
    });
  }

  Future<void> deleteReminder(String uid, String reminderId) async {
    await _reminders(uid).doc(reminderId).delete();
  }
}
