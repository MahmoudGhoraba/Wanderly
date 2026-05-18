import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final aiChatCallsProvider = StateNotifierProvider<AiChatCallsNotifier, int>((ref) {
  return AiChatCallsNotifier();
});

class AiChatCallsNotifier extends StateNotifier<int> {
  AiChatCallsNotifier() : super(0) {
    _load();
  }

  static const _key = 'ai_chat_calls_count';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getInt(_key) ?? 0;
  }

  Future<void> increment() async {
    final prefs = await SharedPreferences.getInstance();
    final next = state + 1;
    await prefs.setInt(_key, next);
    state = next;
  }
}
