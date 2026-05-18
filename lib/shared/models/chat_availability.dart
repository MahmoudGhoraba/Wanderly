enum ChatAvailabilityBehavior {
  allow,
  offline,
  block,
}

extension ChatAvailabilityBehaviorX on ChatAvailabilityBehavior {
  String get key {
    switch (this) {
      case ChatAvailabilityBehavior.allow:
        return 'allow';
      case ChatAvailabilityBehavior.offline:
        return 'offline';
      case ChatAvailabilityBehavior.block:
        return 'block';
    }
  }

  String get label {
    switch (this) {
      case ChatAvailabilityBehavior.allow:
        return 'Always allow';
      case ChatAvailabilityBehavior.offline:
        return 'Mark offline';
      case ChatAvailabilityBehavior.block:
        return 'Block messages';
    }
  }

  static ChatAvailabilityBehavior fromKey(String value) {
    switch (value) {
      case 'block':
        return ChatAvailabilityBehavior.block;
      case 'offline':
        return ChatAvailabilityBehavior.offline;
      case 'allow':
      default:
        return ChatAvailabilityBehavior.allow;
    }
  }
}

class ChatAvailabilityWindow {
  const ChatAvailabilityWindow({
    required this.dayOfWeek,
    required this.startMinutes,
    required this.endMinutes,
    required this.enabled,
  });

  final int dayOfWeek; // 1 = Monday, 7 = Sunday
  final int startMinutes;
  final int endMinutes;
  final bool enabled;

  ChatAvailabilityWindow copyWith({
    int? dayOfWeek,
    int? startMinutes,
    int? endMinutes,
    bool? enabled,
  }) {
    return ChatAvailabilityWindow(
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      startMinutes: startMinutes ?? this.startMinutes,
      endMinutes: endMinutes ?? this.endMinutes,
      enabled: enabled ?? this.enabled,
    );
  }

  Map<String, dynamic> toMap() => {
        'dayOfWeek': dayOfWeek,
        'startMinutes': startMinutes,
        'endMinutes': endMinutes,
        'enabled': enabled,
      };

  factory ChatAvailabilityWindow.fromMap(Map<String, dynamic> map) {
    return ChatAvailabilityWindow(
      dayOfWeek: (map['dayOfWeek'] as num).toInt(),
      startMinutes: (map['startMinutes'] as num).toInt(),
      endMinutes: (map['endMinutes'] as num).toInt(),
      enabled: (map['enabled'] as bool?) ?? false,
    );
  }
}

class ChatAvailabilitySchedule {
  const ChatAvailabilitySchedule({
    required this.enabled,
    required this.behavior,
    required this.timeZoneOffsetMinutes,
    required this.windows,
  });

  final bool enabled;
  final ChatAvailabilityBehavior behavior;
  final int timeZoneOffsetMinutes;
  final List<ChatAvailabilityWindow> windows;

  static ChatAvailabilitySchedule defaults({int? timeZoneOffsetMinutes}) {
    return ChatAvailabilitySchedule(
      enabled: false,
      behavior: ChatAvailabilityBehavior.allow,
      timeZoneOffsetMinutes:
          timeZoneOffsetMinutes ?? DateTime.now().timeZoneOffset.inMinutes,
      windows: List<ChatAvailabilityWindow>.generate(7, (index) {
        return ChatAvailabilityWindow(
          dayOfWeek: index + 1,
          startMinutes: 9 * 60,
          endMinutes: 18 * 60,
          enabled: false,
        );
      }),
    );
  }

  bool isAvailable(DateTime now) {
    if (!enabled) return true;
    final adjusted = now.toUtc().add(
          Duration(minutes: timeZoneOffsetMinutes),
        );
    final day = adjusted.weekday;
    final minutes = adjusted.hour * 60 + adjusted.minute;

    for (final window in windows) {
      if (!window.enabled || window.dayOfWeek != day) continue;
      if (window.startMinutes == window.endMinutes) continue;
      if (window.endMinutes > window.startMinutes) {
        if (minutes >= window.startMinutes && minutes < window.endMinutes) {
          return true;
        }
      } else {
        if (minutes >= window.startMinutes || minutes < window.endMinutes) {
          return true;
        }
      }
    }
    return false;
  }

  Map<String, dynamic> toMap() => {
        'enabled': enabled,
        'behavior': behavior.key,
        'timeZoneOffsetMinutes': timeZoneOffsetMinutes,
        'windows': windows.map((w) => w.toMap()).toList(),
      };

  factory ChatAvailabilitySchedule.fromMap(Map<String, dynamic> map) {
    return ChatAvailabilitySchedule(
      enabled: (map['enabled'] as bool?) ?? false,
      behavior: ChatAvailabilityBehaviorX.fromKey(
        (map['behavior'] as String?) ?? 'allow',
      ),
      timeZoneOffsetMinutes:
          (map['timeZoneOffsetMinutes'] as num?)?.toInt() ??
              DateTime.now().timeZoneOffset.inMinutes,
      windows: (map['windows'] as List<dynamic>? ?? [])
          .map((item) =>
              ChatAvailabilityWindow.fromMap(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
