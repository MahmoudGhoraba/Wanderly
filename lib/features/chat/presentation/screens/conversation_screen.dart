import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:wanderly/core/l10n/l10n.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/features/chat/data/chat_repository.dart';
import 'package:wanderly/features/chat/domain/chat_message.dart';
import 'package:wanderly/features/chat/presentation/providers/chat_availability_provider.dart';
import 'package:wanderly/features/chat/presentation/providers/chat_provider.dart';
import 'package:wanderly/shared/models/chat_availability.dart';
import 'package:wanderly/shared/widgets/translated_text.dart';

class ConversationScreen extends ConsumerStatefulWidget {
  const ConversationScreen({
    super.key,
    required this.chatId,
    required this.placeName,
  });

  final String chatId;
  final String placeName;

  @override
  ConsumerState<ConversationScreen> createState() =>
      _ConversationScreenState();
}

class _ConversationScreenState extends ConsumerState<ConversationScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  bool _isSending = false;

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send() async {
    final text = _textController.text.trim();
    if (text.isEmpty || _isSending) return;
    setState(() => _isSending = true);
    _textController.clear();
    try {
      await ref
          .read(sendMessageNotifierProvider.notifier)
          .send(widget.chatId, text);
      _scrollToBottom();
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  Future<void> _setBlocked({
    required String chatId,
    required String userId,
    required bool blocked,
  }) async {
    await ref
        .read(chatRepositoryProvider)
        .setUserBlocked(chatId, userId, blocked: blocked);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final targetLanguage = Localizations.localeOf(context).languageCode;
    final currentUid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final messagesAsync =
        ref.watch(chatMessagesProvider(widget.chatId));
    final metaAsync = ref.watch(chatMetaProvider(widget.chatId));
    final meta = metaAsync.valueOrNull;
    final ownerId = meta?.ownerId;
    final otherUserId = meta?.participantIds
      .where((id) => id != currentUid)
      .firstOrNull;
    final isOwner = ownerId != null && ownerId == currentUid;
    final isBlocked = meta?.blockedUserIds.isNotEmpty == true;
    final availabilityAsync = ownerId != null && ownerId != currentUid
      ? ref.watch(chatAvailabilityProvider(ownerId))
      : null;
    final availability = availabilityAsync?.valueOrNull;
    final isAvailable = availability?.isAvailable(DateTime.now()) ?? true;
    final behavior = availability?.behavior ?? ChatAvailabilityBehavior.allow;
    final shouldBlockBySchedule = !isAvailable &&
      (behavior == ChatAvailabilityBehavior.block);
    final showOffline = !isAvailable &&
      (behavior == ChatAvailabilityBehavior.offline ||
        behavior == ChatAvailabilityBehavior.allow);
    final canSend = !isBlocked && !shouldBlockBySchedule;

    // Auto-scroll whenever new messages arrive.
    ref.listen(chatMessagesProvider(widget.chatId), (_, next) {
      if (next.hasValue && next.requireValue.isNotEmpty) {
        _scrollToBottom();
      }
    });

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.placeName, style: tt.titleMedium),
            Text(
              l10n.conversation,
              style: tt.labelSmall
                  ?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ),
        actions: [
          if (otherUserId != null)
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'block') {
                  _setBlocked(
                    chatId: widget.chatId,
                    userId: otherUserId,
                    blocked: true,
                  );
                } else if (value == 'unblock') {
                  _setBlocked(
                    chatId: widget.chatId,
                    userId: otherUserId,
                    blocked: false,
                  );
                }
              },
              itemBuilder: (context) {
                final isBlockedUser =
                    meta?.blockedUserIds.contains(otherUserId) == true;
                return [
                  PopupMenuItem(
                    value: isBlockedUser ? 'unblock' : 'block',
                    child: Text(
                      isBlockedUser ? l10n.unblockUser : l10n.blockUser,
                    ),
                  ),
                ];
              },
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messagesAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (_, __) => Center(
                child: Text(
                  l10n.couldNotLoadMessages,
                  style: tt.bodyMedium
                      ?.copyWith(color: cs.onSurfaceVariant),
                ),
              ),
              data: (messages) {
                if (messages.isEmpty) {
                  return Center(
                    child: Padding(
                      padding:
                          const EdgeInsets.all(WanderlySpacing.xxxl),
                      child: Text(
                        l10n.sayHello,
                        style: tt.bodyMedium
                            ?.copyWith(color: cs.onSurfaceVariant),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: WanderlySpacing.md,
                    vertical: WanderlySpacing.md,
                  ),
                  itemCount: messages.length,
                  itemBuilder: (_, i) => _MessageBubble(
                    message: messages[i],
                    isMine: messages[i].senderId == currentUid,
                    targetLanguage: targetLanguage,
                  ),
                );
              },
            ),
          ),
          if (isBlocked)
            _StatusBanner(
              message: meta?.blockedUserIds.contains(otherUserId) == true
                  ? 'You have blocked this conversation'
                  : 'This conversation is blocked',
              color: const Color(0xFFFDE8E8),
              textColor: const Color(0xFFE53E3E),
            )
          else if (shouldBlockBySchedule)
            _StatusBanner(
              message: l10n.ownerUnavailableNow,
              color: cs.surfaceContainerHigh,
              textColor: cs.onSurfaceVariant,
            )
          else if (showOffline)
            _StatusBanner(
              message: l10n.ownerOffline,
              color: cs.surfaceContainerHigh,
              textColor: cs.onSurfaceVariant,
            ),
          _InputBar(
            controller: _textController,
            isSending: _isSending,
            enabled: canSend,
            hintText: isBlocked
                ? l10n.messagingDisabled
                : shouldBlockBySchedule
                    ? l10n.ownerUnavailable
                    : l10n.typeMessage,
            onSend: _send,
          ),
        ],
      ),
    );
  }
}

// ─── Message bubble ───────────────────────────────────────────────────────────

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.isMine,
    required this.targetLanguage,
  });

  final ChatMessage message;
  final bool isMine;
  final String targetLanguage;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final timeStr = DateFormat('h:mm a').format(message.timestamp);

    return Padding(
      padding: const EdgeInsets.only(bottom: WanderlySpacing.sm),
      child: Row(
        mainAxisAlignment:
            isMine ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMine) ...[
            CircleAvatar(
              radius: 14,
              backgroundColor: cs.secondaryContainer,
              child: Icon(
                Icons.person_rounded,
                size: 16,
                color: cs.onSecondaryContainer,
              ),
            ),
            const SizedBox(width: WanderlySpacing.xs),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: WanderlySpacing.md,
                vertical: WanderlySpacing.sm,
              ),
              decoration: BoxDecoration(
                color: isMine ? cs.primary : cs.surfaceContainerLowest,
                border: isMine
                    ? null
                    : Border.all(
                        color: cs.outlineVariant.withAlpha(60),
                        width: 1,
                      ),
                borderRadius: BorderRadius.only(
                  topLeft:
                      const Radius.circular(WanderlyRadius.sm),
                  topRight:
                      const Radius.circular(WanderlyRadius.sm),
                  bottomLeft: Radius.circular(
                      isMine ? WanderlyRadius.sm : WanderlyRadius.xs),
                  bottomRight: Radius.circular(
                      isMine ? WanderlyRadius.xs : WanderlyRadius.sm),
                ),
              ),
              child: Column(
                crossAxisAlignment: isMine
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  if (isMine)
                    Text(
                      message.text,
                      style: tt.bodyMedium?.copyWith(color: cs.onPrimary),
                    )
                  else
                    TranslatedText(
                      text: message.text,
                      targetLanguage: targetLanguage,
                      style: tt.bodyMedium?.copyWith(color: cs.onSurface),
                    ),
                  const SizedBox(height: 2),
                  Text(
                    timeStr,
                    style: tt.labelSmall?.copyWith(
                      color: isMine
                          ? cs.onPrimary.withAlpha(160)
                          : cs.onSurfaceVariant,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isMine) const SizedBox(width: WanderlySpacing.xs),
        ],
      ),
    );
  }
}

// ─── Input bar ────────────────────────────────────────────────────────────────

class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.controller,
    required this.isSending,
    required this.enabled,
    required this.hintText,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool isSending;
  final bool enabled;
  final String hintText;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SafeArea(
      child: ColoredBox(
        color: cs.surfaceContainerLow,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            WanderlySpacing.md,
            WanderlySpacing.sm,
            WanderlySpacing.md,
            WanderlySpacing.md,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  minLines: 1,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  enabled: enabled,
                  decoration: InputDecoration(
                    hintText: hintText,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: WanderlySpacing.lg,
                      vertical: WanderlySpacing.md,
                    ),
                  ),
                  onSubmitted: (_) => onSend(),
                ),
              ),
              const SizedBox(width: WanderlySpacing.sm),
              Material(
                color: cs.primary,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: isSending || !enabled ? null : onSend,
                  customBorder: const CircleBorder(),
                  child: Padding(
                    padding: const EdgeInsets.all(WanderlySpacing.md),
                    child: isSending
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: cs.onPrimary,
                            ),
                          )
                        : Icon(
                            Icons.send_rounded,
                            color: cs.onPrimary,
                            size: 20,
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({
    required this.message,
    required this.color,
    required this.textColor,
  });

  final String message;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      color: color,
      padding: const EdgeInsets.symmetric(
        horizontal: WanderlySpacing.lg,
        vertical: WanderlySpacing.sm,
      ),
      child: Text(
        message,
        style: tt.bodySmall?.copyWith(color: textColor),
      ),
    );
  }
}
