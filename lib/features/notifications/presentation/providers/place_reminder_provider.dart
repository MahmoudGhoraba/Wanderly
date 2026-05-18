import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wanderly/features/notifications/data/place_reminder_repository.dart';
import 'package:wanderly/features/profile/presentation/providers/user_provider.dart';
import 'package:wanderly/shared/models/place_reminder.dart';

final placeReminderRepositoryProvider =
    Provider<PlaceReminderRepository>((ref) => PlaceReminderRepository());

final userRemindersProvider =
    StreamProvider.autoDispose<List<PlaceReminder>>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null) return Stream.value(const <PlaceReminder>[]);
  return ref.watch(placeReminderRepositoryProvider).watchReminders(user.uid);
});
