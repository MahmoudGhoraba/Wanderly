import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Active bottom-nav tab index. Write here to switch tabs from any widget.
final currentTabProvider = StateProvider<int>((ref) => 0);
