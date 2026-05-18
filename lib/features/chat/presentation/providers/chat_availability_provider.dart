import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wanderly/features/chat/data/chat_availability_repository.dart';
import 'package:wanderly/shared/models/chat_availability.dart';

final chatAvailabilityRepositoryProvider =
    Provider<ChatAvailabilityRepository>((ref) => ChatAvailabilityRepository());

final chatAvailabilityProvider =
    StreamProvider.autoDispose.family<ChatAvailabilitySchedule, String>(
  (ref, uid) {
    return ref
        .watch(chatAvailabilityRepositoryProvider)
        .watchSchedule(uid)
        .map((schedule) =>
            schedule ?? ChatAvailabilitySchedule.defaults());
  },
);
