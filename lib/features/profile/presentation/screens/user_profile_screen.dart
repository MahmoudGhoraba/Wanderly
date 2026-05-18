import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wanderly/core/l10n/l10n.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/features/chat/data/chat_repository.dart';
import 'package:wanderly/features/chat/presentation/screens/conversation_screen.dart';
import 'package:wanderly/features/profile/data/user_repository.dart';
import 'package:wanderly/features/profile/presentation/providers/user_provider.dart';
import 'package:wanderly/shared/models/user_model.dart';
import 'package:wanderly/shared/widgets/wanderly_button.dart';

class UserProfileScreen extends ConsumerWidget {
  const UserProfileScreen({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final currentUser = ref.watch(currentUserProvider).valueOrNull;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(title: Text(l10n.profile)),
      body: FutureBuilder<UserModel?>(
        future: ref.read(userRepositoryProvider).getUser(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final user = snapshot.data;
          if (user == null) {
            return Center(
              child: Text(
                l10n.userNotFound,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
            );
          }

          final canChat = currentUser != null && currentUser.uid != user.uid;

          return ListView(
            padding: const EdgeInsets.all(WanderlySpacing.lg),
            children: [
              _UserHeader(user: user),
              const SizedBox(height: WanderlySpacing.lg),
              if (canChat)
                WanderlyButton(
                  label: l10n.chatWithUser,
                  leadingIcon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                  onPressed: () async {
                    final chatId = await ref.read(chatRepositoryProvider).getOrCreateChat(
                          currentUid: currentUser.uid,
                          otherUid: user.uid,
                          ownerUid: user.uid,
                        );
                    if (!context.mounted) return;
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ConversationScreen(
                          chatId: chatId,
                          placeName: l10n.conversation,
                        ),
                      ),
                    );
                  },
                ),
              if (canChat) const SizedBox(height: WanderlySpacing.lg),
              _InfoCard(
                label: l10n.contributionScore,
                value: l10n.pointsValue(user.contributionScore.toString()),
              ),
              _InfoCard(
                label: l10n.places,
                value: user.placesCount.toString(),
              ),
              _InfoCard(
                label: l10n.reviews,
                value: user.reviewsCount.toString(),
              ),
              _InfoCard(
                label: l10n.chats,
                value: user.chatsCount.toString(),
              ),
              const SizedBox(height: WanderlySpacing.md),
              if (user.superBadges.isNotEmpty || user.superTier.isNotEmpty)
                _BadgesCard(user: user),
            ],
          );
        },
      ),
    );
  }
}

class _UserHeader extends StatelessWidget {
  const _UserHeader({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final initial = user.displayName?.isNotEmpty == true
        ? user.displayName![0].toUpperCase()
        : (user.email.isNotEmpty ? user.email[0].toUpperCase() : '?');

    return Container(
      padding: const EdgeInsets.all(WanderlySpacing.xl),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: WanderlyRadius.large,
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withAlpha(10),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: cs.primaryContainer,
            backgroundImage: user.photoUrl != null && user.photoUrl!.isNotEmpty
                ? CachedNetworkImageProvider(user.photoUrl!)
                : null,
            child: user.photoUrl == null || user.photoUrl!.isEmpty
                ? Text(
                    initial,
                    style: tt.headlineSmall
                        ?.copyWith(color: cs.onPrimaryContainer),
                  )
                : null,
          ),
          const SizedBox(width: WanderlySpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.displayName ?? user.email,
                  style: tt.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Container(
      margin: const EdgeInsets.only(bottom: WanderlySpacing.sm),
      padding: const EdgeInsets.all(WanderlySpacing.lg),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: WanderlyRadius.medium,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
          Text(value, style: tt.labelLarge),
        ],
      ),
    );
  }
}

class _BadgesCard extends StatelessWidget {
  const _BadgesCard({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(WanderlySpacing.lg),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: WanderlyRadius.medium,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.badges, style: tt.labelLarge),
          const SizedBox(height: WanderlySpacing.sm),
          Wrap(
            spacing: WanderlySpacing.sm,
            runSpacing: WanderlySpacing.xs,
            children: [
              if (user.superTier.isNotEmpty)
                _BadgeChip(label: user.superTier),
              for (final badge in user.superBadges) _BadgeChip(label: badge),
            ],
          ),
        ],
      ),
    );
  }
}

class _BadgeChip extends StatelessWidget {
  const _BadgeChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: WanderlySpacing.sm,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: cs.secondaryContainer,
        borderRadius: WanderlyRadius.extraSmall,
      ),
      child: Text(
        label,
        style: tt.labelSmall?.copyWith(color: cs.onSecondaryContainer),
      ),
    );
  }
}
