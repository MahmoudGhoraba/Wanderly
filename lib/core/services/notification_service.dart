import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notification_service.g.dart';

@Riverpod(keepAlive: true)
NotificationService notificationService(NotificationServiceRef ref) =>
    NotificationService.instance;

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  final _tapController = StreamController<String>.broadcast();

  /// Emits a placeId each time the user taps a proximity notification.
  Stream<String> get tapStream => _tapController.stream;

  Future<void> init() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _plugin.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
      onDidReceiveNotificationResponse: _onTap,
    );

    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        'proximity_alerts',
        'Nearby Places',
        description: 'Alerts when you are near a top-rated place.',
        importance: Importance.high,
      ),
    );

    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        'chat_messages',
        'Messages',
        description: 'Notifications for new chat messages.',
        importance: Importance.high,
      ),
    );

    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        'place_reminders',
        'Place Reminders',
        description: 'Reminders triggered by location rules.',
        importance: Importance.high,
      ),
    );

    debugPrint('[Notifications] ✓ Initialized');
  }

  Future<void> requestPermissions() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  Future<void> showProximityAlert({
    required String placeId,
    required String placeName,
  }) async {
    debugPrint('[Notifications] 🔔 Alert: "$placeName"');
    await _plugin.show(
      placeId.hashCode & 0x7FFFFFFF,
      'Hidden Gem Nearby!',
      "You're close to $placeName. Tap to see it on the map.",
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'proximity_alerts',
          'Nearby Places',
          channelDescription: 'Alerts when you are near a top-rated place.',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: false,
          presentSound: true,
        ),
      ),
      payload: placeId,
    );
  }

  Future<void> showChatNotification({
    required String chatId,
    required String title,
    required String body,
  }) async {
    await _plugin.show(
      chatId.hashCode & 0x7FFFFFFF,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'chat_messages',
          'Messages',
          channelDescription: 'Notifications for new chat messages.',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: 'chat:$chatId',
    );
  }

  Future<void> showPlaceReminder({
    required String placeId,
    required String placeName,
    required String eventLabel,
    String? message,
  }) async {
    final title = message != null && message.isNotEmpty
        ? message
        : 'Reminder';
    final body = '$placeName • $eventLabel';
    await _plugin.show(
      placeId.hashCode & 0x7FFFFFFF,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'place_reminders',
          'Place Reminders',
          channelDescription: 'Reminders triggered by location rules.',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: false,
          presentSound: true,
        ),
      ),
      payload: 'reminder:$placeId',
    );
  }

  void _onTap(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null || payload.isEmpty) return;
    if (payload.startsWith('chat:')) {
      // chat tap — not used yet but payload is available for future routing
      return;
    }
    _tapController.add(payload);
  }
}
