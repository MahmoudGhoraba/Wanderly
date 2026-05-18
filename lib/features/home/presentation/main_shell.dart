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
import 'package:wanderly/features/maps/presentation/screens/add_place_screen.dart';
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

    return Scaffold(
      body: Stack(
        children: [
          Column(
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
          _ChatbotBall(onTap: () => _openChatbot(context)),
        ],
      ),
      bottomNavigationBar: Container(
        height: 76,
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.map_outlined, Icons.map_rounded, context.l10n.explore, currentIndex),
              _buildNavItem(1, Icons.leaderboard_outlined, Icons.leaderboard_rounded, context.l10n.leaderboard, currentIndex),
              _buildCenterAddButton(context),
              _buildNavItem(2, Icons.forum_outlined, Icons.forum_rounded, context.l10n.messages, currentIndex),
              _buildNavItem(3, Icons.person_outline_rounded, Icons.person_rounded, context.l10n.profile, currentIndex),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData outlineIcon, IconData filledIcon, String label, int currentIndex) {
    final isSelected = index == currentIndex;
    final Color color = isSelected ? const Color(0xFF00C853) : Colors.grey[500]!;
    
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            ref.read(currentTabProvider.notifier).state = index;
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? filledIcon : outlineIcon,
                color: color,
                size: 24,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCenterAddButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const AddPlaceScreen(),
          ),
        );
      },
      child: Container(
        width: 48,
        height: 48,
        decoration: const BoxDecoration(
          color: Color(0xFF00C853), // Premium Bright Green
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0x3D00C853),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(
          Icons.add_rounded,
          color: Colors.white,
          size: 26,
        ),
      ),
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

class _ChatbotBall extends StatefulWidget {
  const _ChatbotBall({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_ChatbotBall> createState() => _ChatbotBallState();
}

class _ChatbotBallState extends State<_ChatbotBall> {
  double _offsetX = 16;
  double _offsetY = 100;
  final double _ballSize = 60;

  void _updatePosition(DragUpdateDetails details) {
    setState(() {
      _offsetX = (_offsetX + details.delta.dx).clamp(0, MediaQuery.of(context).size.width - _ballSize);
      _offsetY = (_offsetY + details.delta.dy).clamp(0, MediaQuery.of(context).size.height - _ballSize - 76);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Positioned(
      left: _offsetX,
      top: _offsetY,
      child: GestureDetector(
        onTap: widget.onTap,
        onPanUpdate: _updatePosition,
        child: Container(
          width: _ballSize,
          height: _ballSize,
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
      ),
    );
  }
}

