import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:wanderly/core/services/connectivity_service.dart';
import 'package:wanderly/core/services/notification_service.dart';
import 'package:wanderly/features/chat/domain/chat_meta.dart';
import 'package:wanderly/features/chat/presentation/providers/chat_provider.dart';
import 'package:wanderly/core/l10n/l10n.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/features/chat/presentation/screens/chat_list_screen.dart';
import 'package:wanderly/features/chatbot/presentation/screens/chatbot_screen.dart';
import 'package:wanderly/features/home/presentation/providers/shell_providers.dart';
import 'package:wanderly/features/maps/data/place_repository.dart';
import 'package:wanderly/features/maps/presentation/explore_screen.dart';
import 'package:wanderly/features/maps/presentation/providers/map_interaction_provider.dart';
import 'package:wanderly/features/notifications/data/proximity_service.dart';
import 'package:wanderly/features/notifications/data/place_reminder_service.dart';
import 'package:wanderly/features/notifications/presentation/providers/place_reminder_provider.dart';
import 'package:wanderly/features/profile/presentation/screens/leaderboard_screen.dart';
import 'package:wanderly/features/profile/presentation/screens/profile_screen.dart';
import 'package:wanderly/core/utils/geohash_utils.dart';
import 'package:wanderly/shared/models/place_model.dart';
import 'package:wanderly/shared/models/place_reminder.dart';

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  StreamSubscription<String>? _tapSub;
  final Set<String> _geohashBackfilled = {};

  /// Tracks the last-known `lastMessageAt` per chatId so we can detect
  /// genuinely new incoming messages without re-notifying on app resume.
  Map<String, DateTime>? _knownChats;

// No static const destinations since we translate labels dynamically.

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initProximity());
  }

  @override
  void dispose() {
    _tapSub?.cancel();
    super.dispose();
  }

  Future<void> _initProximity() async {
    if (!mounted) return;

    // Only start if location permission is already granted — ExploreScreen
    // handles the initial permission request so we don't double-prompt.
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }

    await ref.read(notificationServiceProvider).requestPermissions();

    final places = ref.read(rawPlacesProvider).valueOrNull ?? [];
    ref.read(proximityServiceProvider).start(places);
    ref.read(placeReminderServiceProvider).start();

    _tapSub = ref
        .read(notificationServiceProvider)
        .tapStream
        .listen(_onNotificationTap);
  }

  void _onNotificationTap(String placeId) {
    if (placeId.startsWith('reminder:')) {
      placeId = placeId.substring('reminder:'.length);
    }
    final places = ref.read(rawPlacesProvider).valueOrNull ?? [];
    final place = places.where((p) => p.id == placeId).firstOrNull;
    if (place == null) return;

    ref.read(selectedPlaceProvider.notifier).state = place;
    ref.read(currentTabProvider.notifier).state = 0;
  }

  void _handleChatUpdate(List<ChatMeta> chats) {
    final currentUid = FirebaseAuth.instance.currentUser?.uid ?? '';

    if (_knownChats == null) {
      // First emission — snapshot current state; no notifications.
      _knownChats = {for (final c in chats) c.id: c.lastMessageAt};
      return;
    }

    for (final chat in chats) {
      final known = _knownChats![chat.id];
      final isNew = known == null || chat.lastMessageAt.isAfter(known);
      final isFromOther =
          chat.lastSenderId != null && chat.lastSenderId != currentUid;

      if (isNew && isFromOther && chat.lastMessage.isNotEmpty) {
        final title = chat.placeName?.isNotEmpty == true
            ? 'Re: ${chat.placeName}'
            : 'New Message';
        ref.read(notificationServiceProvider).showChatNotification(
              chatId: chat.id,
              title: title,
              body: chat.lastMessage,
            );
      }
      _knownChats![chat.id] = chat.lastMessageAt;
    }
  }

  void _openChatbot(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => const ChatbotScreen(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(currentTabProvider);
    final isOffline = ref.watch(isOfflineProvider);

    // Keep the proximity service in sync with live Firestore place data.
    ref.listen<AsyncValue<List<PlaceModel>>>(rawPlacesProvider, (_, next) {
      final places = next.valueOrNull;
      if (places != null) {
        ref.read(proximityServiceProvider).updatePlaces(places);
        for (final place in places) {
          if (place.geohash.isNotEmpty) continue;
          if (!_geohashBackfilled.add(place.id)) continue;
          final hash = GeoHashUtils.encode(
            place.lat,
            place.lng,
            precision: 5,
          );
          ref
              .read(placeRepositoryProvider)
              .updatePlaceGeohash(placeId: place.id, geohash: hash);
        }
      }
    });

    ref.listen<AsyncValue<List<PlaceReminder>>>(userRemindersProvider,
        (_, next) {
      final reminders = next.valueOrNull;
      if (reminders != null) {
        ref.read(placeReminderServiceProvider).updateReminders(reminders);
      }
    });

    // Fire a local notification when a new message arrives from someone else.
    ref.listen<AsyncValue<List<ChatMeta>>>(chatListProvider, (_, next) {
      next.whenData(_handleChatUpdate);
    });

    final destinations = [
      NavigationDestination(
        icon: const Icon(Icons.map_outlined),
        selectedIcon: const Icon(Icons.map_rounded),
        label: context.l10n.explore,
      ),
      NavigationDestination(
        icon: const Icon(Icons.leaderboard_outlined),
        selectedIcon: const Icon(Icons.leaderboard_rounded),
        label: context.l10n.leaderboard,
      ),
      NavigationDestination(
        icon: const Icon(Icons.forum_outlined),
        selectedIcon: const Icon(Icons.forum_rounded),
        label: context.l10n.messages,
      ),
      NavigationDestination(
        icon: const Icon(Icons.person_outline_rounded),
        selectedIcon: const Icon(Icons.person_rounded),
        label: context.l10n.profile,
      ),
    ];

    return Scaffold(
      body: Column(
        children: [
          _OfflineBanner(visible: isOffline),
          Expanded(
            child: IndexedStack(
              index: currentIndex,
              children: const [
                ExploreScreen(),
                LeaderboardScreen(),
                ChatListScreen(),
                ProfileScreen(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (i) =>
            ref.read(currentTabProvider.notifier).state = i,
        destinations: destinations,
      ),
      floatingActionButton: _ChatbotBall(onTap: () => _openChatbot(context)),
      floatingActionButtonLocation: FloatingActionButtonLocation.endTop,
    );
  }
}

// ─── Offline banner ───────────────────────────────────────────────────────────

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner({required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      height: visible ? null : 0,
      color: cs.errorContainer,
      child: visible
          ? SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: WanderlySpacing.lg,
                  vertical: WanderlySpacing.sm,
                ),
                child: Row(
                  children: [
                    Icon(Icons.wifi_off_rounded,
                        size: 16, color: cs.onErrorContainer),
                    const SizedBox(width: WanderlySpacing.sm),
                    Expanded(
                      child: Text(
                        'No internet connection — showing cached data',
                        style: tt.labelMedium
                            ?.copyWith(color: cs.onErrorContainer),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}

// ─── Floating chatbot ball ────────────────────────────────────────────────────

class _ChatbotBall extends StatelessWidget {
  const _ChatbotBall({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              WanderlyColors.primaryContainer,
              WanderlyColors.primary,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: cs.primary.withAlpha(80),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Icon(
          Icons.auto_awesome_rounded,
          color: WanderlyColors.onPrimary,
          size: 26,
        ),
      ),
    );
  }
}

