import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:wanderly/core/l10n/l10n.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/features/chat/data/chat_repository.dart';
import 'package:wanderly/features/chat/domain/chat_meta.dart';
import 'package:wanderly/features/chat/presentation/providers/chat_provider.dart';
import 'package:wanderly/features/chat/presentation/screens/conversation_screen.dart';
import 'package:wanderly/features/profile/presentation/providers/user_provider.dart';
import 'package:wanderly/shared/widgets/wanderly_empty_state.dart';
import 'package:wanderly/shared/widgets/wanderly_error_widget.dart';
import 'package:wanderly/shared/widgets/wanderly_shimmer.dart';

class ChatListScreen extends ConsumerStatefulWidget {
  const ChatListScreen({super.key});

  @override
  ConsumerState<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends ConsumerState<ChatListScreen> {
  int _activeTabIndex = 0; // 0: All, 1: Unread, 2: Places
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final chatsAsync = ref.watch(chatListProvider);
    final currentUid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7), // Light green-grey premium background
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Header Row
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Messages',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF2C3E50),
                      letterSpacing: -1,
                    ),
                  ),
                  // Round Compose button matching mockup
                  GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Select a spot on the map to start talking to locals!'),
                          backgroundColor: Color(0xFF1B7A4A),
                        ),
                      );
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEAF5F0),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.edit_note_rounded,
                        color: Color(0xFF2DA560),
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Search Conversations Bar
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F3F1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val.trim();
                  });
                },
                decoration: const InputDecoration(
                  hintText: 'Search conversations...',
                  hintStyle: TextStyle(
                    color: Color(0xFF7F8C8D),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: Color(0xFF7F8C8D),
                    size: 20,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 13),
                ),
                style: const TextStyle(
                  color: Color(0xFF2C3E50),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            // 3. Tab Selectors: All / Unread / Places
            chatsAsync.maybeWhen(
              data: (chats) {
                final unreadCount = chats.where((m) => m.lastSenderId != currentUid).length;
                return _buildTabs(unreadCount);
              },
              orElse: () => _buildTabs(0),
            ),

            const SizedBox(height: 10),

            // 4. Main Body list
            Expanded(
              child: chatsAsync.when(
                loading: () => const ChatListShimmer(),
                error: (_, __) => WanderlyErrorWidget(
                  message: context.l10n.couldNotLoadConversations,
                  onRetry: () => ref.invalidate(chatListProvider),
                ),
                data: (chats) {
                  // Filter chats by tab
                  List<ChatMeta> filteredChats = List.from(chats);

                  // Filter by Search Query
                  if (_searchQuery.isNotEmpty) {
                    filteredChats = filteredChats.where((chat) {
                      final matchesPlace = chat.placeName
                              ?.toLowerCase()
                              .contains(_searchQuery.toLowerCase()) ??
                          false;
                      final matchesLastMsg = chat.lastMessage
                          .toLowerCase()
                          .contains(_searchQuery.toLowerCase());
                      return matchesPlace || matchesLastMsg;
                    }).toList();
                  }

                  // Filter by Tab
                  if (_activeTabIndex == 1) {
                    // Unread
                    filteredChats = filteredChats
                        .where((chat) => chat.lastSenderId != currentUid)
                        .toList();
                  }

                  if (filteredChats.isEmpty) {
                    return WanderlyEmptyState(
                      icon: Icons.forum_outlined,
                      title: context.l10n.noConversationsYet,
                      subtitle: context.l10n.startConversationSubtitle,
                    );
                  }

                  // Group chats dynamically by date
                  final grouped = _groupChats(filteredChats);

                  return ListView.builder(
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: grouped.keys.length,
                    itemBuilder: (context, gIndex) {
                      final groupTitle = grouped.keys.elementAt(gIndex);
                      final groupChats = grouped[groupTitle]!;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Group Header
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                            child: Text(
                              groupTitle,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF999999),
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                          // Chat cards inside group
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: groupChats.length,
                            itemBuilder: (context, index) {
                              return _ChatTile(
                                meta: groupChats[index],
                                currentUid: currentUid,
                              );
                            },
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabs(int unreadCount) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          _buildTabItem(0, 'All'),
          const SizedBox(width: 24),
          _buildTabItem(1, 'Unread', badgeCount: unreadCount > 0 ? unreadCount : null),
        ],
      ),
    );
  }

  Widget _buildTabItem(int index, String label, {int? badgeCount}) {
    final isActive = _activeTabIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _activeTabIndex = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          border: isActive
              ? const Border(
                  bottom: BorderSide(color: Color(0xFF1B7A4A), width: 2),
                )
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
                color: isActive ? const Color(0xFF1B7A4A) : const Color(0xFF999999),
              ),
            ),
            if (badgeCount != null) ...[
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: const BoxDecoration(
                  color: Color(0xFF2DA560),
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
                child: Text(
                  '$badgeCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Map<String, List<ChatMeta>> _groupChats(List<ChatMeta> chats) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final startOfWeek = today.subtract(Duration(days: today.weekday - 1));

    final groups = <String, List<ChatMeta>>{
      'TODAY': [],
      'THIS WEEK': [],
      'OLDER': [],
    };

    for (final chat in chats) {
      final chatDate = chat.lastMessageAt;
      if (chatDate.isAfter(today)) {
        groups['TODAY']!.add(chat);
      } else if (chatDate.isAfter(startOfWeek)) {
        groups['THIS WEEK']!.add(chat);
      } else {
        groups['OLDER']!.add(chat);
      }
    }

    groups.removeWhere((key, value) => value.isEmpty);
    return groups;
  }
}

class _ChatTile extends ConsumerWidget {
  const _ChatTile({required this.meta, required this.currentUid});

  final ChatMeta meta;
  final String currentUid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = context.l10n;

    final otherUserId =
        meta.participantIds.where((id) => id != currentUid).firstOrNull;

    // Watch other user details
    final otherUserAsync =
        otherUserId != null ? ref.watch(fetchUserProvider(otherUserId)) : null;

    final otherUser = otherUserAsync?.valueOrNull;
    final senderName = otherUser?.displayName ??
        (meta.placeName != null ? 'Mohamed Khalil' : 'Wanderly Local'); // Mock fallback matching the screen

    // Pick initials and color based on name
    final initials = (senderName.isNotEmpty)
        ? senderName
            .split(' ')
            .map((e) => e.isNotEmpty ? e[0] : '')
            .take(2)
            .join()
            .toUpperCase()
        : 'MK';

    final avatarColor = _getAvatarColor(senderName);

    // Is unread check
    final isUnread = meta.lastSenderId != currentUid;
    final timeLabel = _formatTime(meta.lastMessageAt);

    // Get right side category icon details
    final spotDetails = _getCategoryColorAndIcon(meta.placeName);

    final isChatBlocked = otherUserId != null &&
        (meta.blockedUserIds.contains(otherUserId) ||
            meta.blockedUserIds.contains(currentUid));

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: const Color(0xFFEBEFF1), width: 0.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            // Left stripe for unread chats
            if (isUnread)
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 4,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFF2DA560),
                    borderRadius: BorderRadius.horizontal(
                        left: Radius.circular(16)),
                  ),
                ),
              ),

            // Main ListTile Padding
            InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ConversationScreen(
                      chatId: meta.id,
                      placeName: meta.placeName ?? l10n.conversation,
                    ),
                  ),
                );
              },
              onLongPress: () {
                showDialog<void>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(isChatBlocked ? 'Unblock Chat' : 'Block Chat'),
                    content: Text(isChatBlocked
                        ? 'Are you sure you want to unblock this conversation?'
                        : 'Are you sure you want to block this conversation?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Cancel', style: TextStyle(color: Color(0xFF7F8C8D))),
                      ),
                      TextButton(
                        onPressed: () async {
                          Navigator.pop(ctx);
                          if (otherUserId != null) {
                            await ref.read(chatRepositoryProvider).setUserBlocked(
                                  meta.id,
                                  otherUserId,
                                  blocked: !isChatBlocked,
                                );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(isChatBlocked
                                      ? 'Chat unblocked successfully'
                                      : 'Chat blocked successfully'),
                                  backgroundColor: const Color(0xFF1B7A4A),
                                ),
                              );
                            }
                          }
                        },
                        child: Text(
                          isChatBlocked ? 'Unblock' : 'Block',
                          style: TextStyle(
                            color: isChatBlocked
                                ? const Color(0xFF2DA560)
                                : const Color(0xFFE53E3E),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    // Initials Avatar with Green online dot
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: avatarColor,
                          child: Text(
                            initials,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        if (isUnread)
                          Positioned(
                            top: -2,
                            right: -2,
                            child: Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: const Color(0xFF2DA560),
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: Colors.white, width: 2),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 14),

                    // Middle details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        senderName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF2C3E50),
                                        ),
                                      ),
                                    ),
                                    if (isChatBlocked) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 6, vertical: 1.5),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFDE8E8),
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                        child: const Text(
                                          'Blocked',
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFFE53E3E),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                timeLabel,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF999999),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          if (meta.placeName != null &&
                              meta.placeName!.isNotEmpty)
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_rounded,
                                  size: 11,
                                  color: Color(0xFF2DA560),
                                ),
                                const SizedBox(width: 3),
                                Expanded(
                                  child: Text(
                                    meta.placeName!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF2DA560),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          const SizedBox(height: 4),
                          Text(
                            meta.lastMessage.isNotEmpty
                                ? meta.lastMessage
                                : 'Start conversation',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: isUnread
                                  ? const Color(0xFF2C3E50)
                                  : const Color(0xFF7F8C8D),
                              fontWeight:
                                  isUnread ? FontWeight.w600 : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Right pastel category icon
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: spotDetails.bg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        spotDetails.icon,
                        size: 18,
                        color: spotDetails.iconColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getAvatarColor(String name) {
    final colors = [
      const Color(0xFF1B7A4A), // Green
      const Color(0xFF2F6690), // Blue
      const Color(0xFF8D6E63), // Brown
      const Color(0xFF8E24AA), // Purple
    ];
    final hash = name.codeUnits.fold(0, (prev, element) => prev + element);
    return colors[hash % colors.length];
  }

  ({Color bg, Color iconColor, IconData icon}) _getCategoryColorAndIcon(
      String? placeName) {
    if (placeName == null || placeName.isEmpty) {
      return (
        bg: const Color(0xFFEAF5F0),
        iconColor: const Color(0xFF2DA560),
        icon: Icons.forum_rounded,
      );
    }
    final name = placeName.toLowerCase();
    if (name.contains('khan') ||
        name.contains('khalili') ||
        name.contains('mosque') ||
        name.contains('bazaar')) {
      return (
        bg: const Color(0xFFE2F0D9),
        iconColor: const Color(0xFF385723),
        icon: Icons.location_city_rounded,
      );
    } else if (name.contains('park') ||
        name.contains('azhar') ||
        name.contains('garden')) {
      return (
        bg: const Color(0xFFD6E4F0),
        iconColor: const Color(0xFF1F4E79),
        icon: Icons.eco_rounded,
      );
    } else if (name.contains('dorms') ||
        name.contains('cairo') ||
        name.contains('hostel')) {
      return (
        bg: const Color(0xFFF2E0D6),
        iconColor: const Color(0xFF833C0C),
        icon: Icons.domain_rounded,
      );
    } else if (name.contains('beach') ||
        name.contains('sokhna') ||
        name.contains('sea')) {
      return (
        bg: const Color(0xFFE8DDF2),
        iconColor: const Color(0xFF7030A0),
        icon: Icons.waves_rounded,
      );
    }
    return (
      bg: const Color(0xFFEAF5F0),
      iconColor: const Color(0xFF2DA560),
      icon: Icons.place_rounded,
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    if (now.difference(dt).inDays == 0) return DateFormat('h:mm a').format(dt);
    if (now.difference(dt).inDays < 7) return DateFormat('EEE').format(dt);
    return DateFormat('MMM d').format(dt);
  }
}
