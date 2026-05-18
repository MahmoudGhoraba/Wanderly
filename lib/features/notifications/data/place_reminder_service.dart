import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wanderly/core/services/notification_service.dart';
import 'package:wanderly/features/notifications/data/place_reminder_repository.dart';
import 'package:wanderly/shared/models/place_reminder.dart';

final placeReminderServiceProvider = Provider<PlaceReminderService>((ref) {
  final service = PlaceReminderService(
    repository: PlaceReminderRepository(),
  );
  ref.onDispose(service.dispose);
  return service;
});

class PlaceReminderService {
  PlaceReminderService({required PlaceReminderRepository repository})
      : _repository = repository;

  final PlaceReminderRepository _repository;
  StreamSubscription<Position>? _positionSub;
  List<PlaceReminder> _reminders = [];

  final Map<String, bool> _insideState = {};
  final Map<String, String> _lastEvent = {};
  final Map<String, DateTime> _lastFiredAt = {};
  static const _eventCooldown = Duration(seconds: 60);

  void start() {
    if (_positionSub != null) return;
    _positionSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 50,
      ),
    ).listen(
      _onPosition,
      onError: (Object e) => debugPrint('[Reminders] ❌ $e'),
    );
    debugPrint('[Reminders] ▶ Stream started');
  }

  void updateReminders(List<PlaceReminder> reminders) {
    _reminders = reminders.where((r) => r.isActive).toList();
    final ids = _reminders.map((r) => r.id).toSet();
    _insideState.removeWhere((key, _) => !ids.contains(key));
    _lastEvent.removeWhere((key, _) => !ids.contains(key));
    _lastFiredAt.removeWhere((key, _) => !ids.contains(key));
  }

  void _onPosition(Position position) {
    final today = DateTime.now().weekday;
    for (final reminder in _reminders) {
      final distance = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        reminder.lat,
        reminder.lng,
      );
      final isInside = distance <= reminder.radiusMeters;
      if (!_insideState.containsKey(reminder.id)) {
        _insideState[reminder.id] = isInside;
        continue;
      }

      final wasInside = _insideState[reminder.id] ?? false;

      if (reminder.activeDays.isNotEmpty &&
          !reminder.activeDays.contains(today)) {
        _insideState[reminder.id] = isInside;
        continue;
      }

      if (reminder.trigger == ReminderTrigger.enter && !wasInside && isInside) {
        _fire(reminder, 'Entered area');
      } else if (reminder.trigger == ReminderTrigger.exit &&
          wasInside &&
          !isInside) {
        _fire(reminder, 'Exited area');
      }

      _insideState[reminder.id] = isInside;
    }
  }

  void _fire(PlaceReminder reminder, String eventLabel) {
    final lastEvent = _lastEvent[reminder.id];
    final lastTime = _lastFiredAt[reminder.id];
    if (lastEvent == eventLabel &&
        lastTime != null &&
        DateTime.now().difference(lastTime) < _eventCooldown) {
      return;
    }
    _lastEvent[reminder.id] = eventLabel;
    _lastFiredAt[reminder.id] = DateTime.now();

    NotificationService.instance.showPlaceReminder(
      placeId: reminder.placeId,
      placeName: reminder.placeName,
      eventLabel: eventLabel,
      message: reminder.message,
    );
    _disable(reminder);
    debugPrint('[Reminders] 🔔 $eventLabel ${reminder.placeName}');
  }

  void _disable(PlaceReminder reminder) {
    _reminders = _reminders
        .where((item) => item.id != reminder.id)
        .toList();
    _insideState.remove(reminder.id);
    _lastEvent.remove(reminder.id);
    _lastFiredAt.remove(reminder.id);
    _repository.updateReminder(
      reminder.userId,
      reminder.id,
      trigger: reminder.trigger,
      radiusMeters: reminder.radiusMeters,
      note: reminder.message,
      enabled: false,
      activeDays: reminder.activeDays,
    );
  }

  void dispose() {
    _positionSub?.cancel();
    debugPrint('[Reminders] ■ Stream stopped');
  }
}
