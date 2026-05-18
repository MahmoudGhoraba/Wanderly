import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wanderly/shared/models/chat_availability.dart';

class ChatAvailabilityRepository {
  ChatAvailabilityRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _scheduleDoc(String uid) => _firestore
      .collection('users')
      .doc(uid)
      .collection('chat_settings')
      .doc('availability');

  Stream<ChatAvailabilitySchedule?> watchSchedule(String uid) {
    return _scheduleDoc(uid).snapshots().map((doc) {
      final data = doc.data();
      if (data == null) return null;
      return ChatAvailabilitySchedule.fromMap(data);
    });
  }

  Future<void> saveSchedule(String uid, ChatAvailabilitySchedule schedule) async {
    await _scheduleDoc(uid).set(schedule.toMap(), SetOptions(merge: true));
  }
}
