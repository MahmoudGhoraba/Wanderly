import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:wanderly/core/l10n/l10n.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/features/chat/domain/chat_meta.dart';
import 'package:wanderly/features/chat/presentation/providers/chat_provider.dart';
import 'package:wanderly/features/chat/presentation/screens/conversation_screen.dart';
import 'package:wanderly/shared/widgets/wanderly_empty_state.dart';
import 'package:wanderly/shared/widgets/wanderly_error_widget.dart';
import 'package:wanderly/shared/widgets/wanderly_shimmer.dart';

class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final chatsAsync = ref.watch(chatListProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.messages, style: tt.titleLarge),
      ),
      body: chatsAsync.when(
        loading: () => const ChatListShimmer(),
        error: (_, __) => WanderlyErrorWidget(
          message: context.l10n.couldNotLoadConversations,
          onRetry: () => ref.invalidate(chatListProvider),
        ),
        data: (chats) {
          if (chats.isEmpty) {
            return WanderlyEmptyState(
              icon: Icons.forum_outlined,
              title: context.l10n.noConversationsYet,
              subtitle: context.l10n.startConversationSubtitle,
            );
          }

          return ListView.separated(
            padding:
                const EdgeInsets.symmetric(vertical: WanderlySpacing.md),
            itemCount: chats.length,
            separatorBuilder: (_, __) => Divider(
              color: cs.outlineVariant.withAlpha(38),
              indent: WanderlySpacing.lg + 48 + WanderlySpacing.md,
              endIndent: WanderlySpacing.lg,
              height: 1,
            ),
            itemBuilder: (context, index) =>
                _ChatTile(meta: chats[index]),
          );
        },
      ),
    );
  }
}

class _ChatTile extends StatelessWidget {
  const _ChatTile({required this.meta});

  final ChatMeta meta;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final title = (meta.placeName?.isNotEmpty ?? false)
      ? l10n.rePlace(meta.placeName!)
      : l10n.conversation;
    final timeLabel = _formatTime(meta.lastMessageAt);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: WanderlySpacing.lg,
        vertical: WanderlySpacing.sm,
      ),
      leading: CircleAvatar(
        radius: 24,
        backgroundColor: cs.primaryContainer,
        child: Icon(Icons.forum_rounded,
            color: cs.onPrimaryContainer, size: 22),
      ),
      title: Text(title, style: tt.titleSmall),
      subtitle: meta.lastMessage.isNotEmpty
          ? Text(
              meta.lastMessage,
              style:
                  tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            )
          : Text(
              l10n.startConversationHint,
              style: tt.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),
      trailing: Text(
        timeLabel,
        style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
      ),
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
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    if (now.difference(dt).inDays == 0) return DateFormat('h:mm a').format(dt);
    if (now.difference(dt).inDays < 7) return DateFormat('EEE').format(dt);
    return DateFormat('MMM d').format(dt);
  }
}
