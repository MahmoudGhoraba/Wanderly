import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wanderly/core/l10n/l10n.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/features/profile/presentation/providers/leaderboard_provider.dart';
import 'package:wanderly/features/profile/presentation/providers/user_provider.dart';
import 'package:wanderly/features/profile/presentation/screens/leaderboard_area_picker_screen.dart';
import 'package:wanderly/features/profile/presentation/screens/user_profile_screen.dart';
import 'package:wanderly/shared/models/user_model.dart';

class LeaderboardScreen extends ConsumerStatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  ConsumerState<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends ConsumerState<LeaderboardScreen> {
  void _openAreaPicker() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const LeaderboardAreaPickerScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final area = ref.watch(leaderboardAreaProvider);
    final showAll = ref.watch(leaderboardAllUsersProvider);
    final usersAsync = ref.watch(leaderboardUsersProvider);
    final currentUser = ref.watch(currentUserProvider).valueOrNull;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text(context.l10n.leaderboard),
        actions: [
          IconButton(
            icon: const Icon(Icons.place_rounded),
            tooltip: context.l10n.changeArea,
            onPressed: _openAreaPicker,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                WanderlySpacing.lg,
                WanderlySpacing.sm,
                WanderlySpacing.lg,
                WanderlySpacing.sm,
              ),
              child: _AreaSummary(
                label: area?.label ?? context.l10n.allUsers,
                radiusKm: area?.radiusKm ?? 0,
                onTap: _openAreaPicker,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                WanderlySpacing.lg,
                0,
                WanderlySpacing.lg,
                WanderlySpacing.sm,
              ),
              child: Container(
                padding: const EdgeInsets.all(WanderlySpacing.sm),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerLow,
                  borderRadius: WanderlyRadius.large,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        ChoiceChip(
                          label: Text(context.l10n.allUsers),
                          selected: showAll,
                          onSelected: (_) => ref
                              .read(leaderboardAllUsersProvider.notifier)
                              .state = true,
                        ),
                        const SizedBox(width: WanderlySpacing.sm),
                        ChoiceChip(
                          label: Text(context.l10n.superUsers),
                          selected: !showAll,
                          onSelected: (_) => ref
                              .read(leaderboardAllUsersProvider.notifier)
                              .state = false,
                        ),
                      ],
                    ),
                    const SizedBox(height: WanderlySpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            context.l10n.customArea,
                            style: tt.labelLarge,
                          ),
                        ),
                        Switch(
                          value: area != null,
                          onChanged: (value) {
                            if (!value) {
                              ref
                                  .read(leaderboardAreaProvider.notifier)
                                  .state = null;
                              return;
                            }
                            _openAreaPicker();
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: usersAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => Center(
                  child: Text(
                    context.l10n.couldNotLoadLeaderboard,
                    style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ),
                data: (users) {
                  if (users.isEmpty) {
                    return Center(
                      child: Text(
                        area == null
                            ? (showAll
                                ? context.l10n.noUsersYet
                                : context.l10n.noSuperUsersYet)
                            : (showAll
                                ? context.l10n.noUsersInArea
                                : context.l10n.noSuperUsersInArea),
                        style: tt.bodyMedium
                            ?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    );
                  }

                  final yourRank = currentUser == null
                      ? null
                      : users.indexWhere((u) => u.uid == currentUser.uid);

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      WanderlySpacing.lg,
                      WanderlySpacing.sm,
                      WanderlySpacing.lg,
                      WanderlySpacing.lg,
                    ),
                    itemCount: users.length + 1,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: WanderlySpacing.sm),
                    itemBuilder: (_, i) {
                      if (i == 0) {
                        return _YourPositionCard(
                          user: currentUser,
                          rank: yourRank == null || yourRank == -1
                              ? null
                              : yourRank + 1,
                          onTap: _openAreaPicker,
                        );
                      }
                      final user = users[i - 1];
                      return _LeaderboardTile(user: user, rank: i);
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
}

class _YourPositionCard extends StatelessWidget {
  const _YourPositionCard({
    required this.user,
    required this.rank,
    required this.onTap,
  });

  final UserModel? user;
  final int? rank;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: WanderlyRadius.large,
      child: Ink(
        padding: const EdgeInsets.all(WanderlySpacing.lg),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: WanderlyRadius.large,
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: cs.primaryContainer,
              child: Text(
                user?.displayName?.isNotEmpty == true
                    ? user!.displayName![0].toUpperCase()
                    : 'Y',
                style: tt.labelLarge?.copyWith(color: cs.onPrimaryContainer),
              ),
            ),
            const SizedBox(width: WanderlySpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.yourPosition, style: tt.labelLarge),
                  Text(
                    rank == null ? context.l10n.notRankedInArea : '#$rank',
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Icon(Icons.tune_rounded, color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _AreaSummary extends StatelessWidget {
  const _AreaSummary({
    required this.label,
    required this.radiusKm,
    required this.onTap,
  });

  final String label;
  final double radiusKm;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: WanderlyRadius.large,
      child: Ink(
        padding: const EdgeInsets.all(WanderlySpacing.lg),
        decoration: BoxDecoration(
          color: cs.surfaceContainerLow,
          borderRadius: WanderlyRadius.large,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(WanderlySpacing.sm),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: WanderlyRadius.small,
              ),
              child: Icon(Icons.near_me_rounded, color: cs.onPrimaryContainer),
            ),
            const SizedBox(width: WanderlySpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: tt.labelLarge),
                  const SizedBox(height: 2),
                  Text(
                    radiusKm > 0
                        ? context.l10n.kmRadius(radiusKm.toStringAsFixed(1))
                        : context.l10n.showingEveryone,
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Badge metadata ── maps a badge key to its icon + colours
// ─────────────────────────────────────────────────────────────────────────────
class _BadgeMeta {
  const _BadgeMeta({
    required this.icon,
    required this.bg,
    required this.fg,
  });
  final IconData icon;
  final Color bg;
  final Color fg;
}

const Map<String, _BadgeMeta> _badgeMetaMap = {
  'Top Explorer': _BadgeMeta(
    icon: Icons.explore_rounded,
    bg: Color(0xFF1B4332), // deep-green
    fg: Color(0xFF52B788),
  ),
  'Helpful Reviewer': _BadgeMeta(
    icon: Icons.rate_review_rounded,
    bg: Color(0xFF1A237E), // deep-blue
    fg: Color(0xFF7986CB),
  ),
  'Chat Helper': _BadgeMeta(
    icon: Icons.forum_rounded,
    bg: Color(0xFF3E1F47), // deep-purple
    fg: Color(0xFFBA68C8),
  ),
  'Community Helper': _BadgeMeta(
    icon: Icons.volunteer_activism_rounded,
    bg: Color(0xFF7B1900), // deep-red/orange
    fg: Color(0xFFFF8A65),
  ),
  'Rising Star': _BadgeMeta(
    icon: Icons.auto_awesome_rounded,
    bg: Color(0xFF1A1200), // deep-amber
    fg: Color(0xFFFFD54F),
  ),
};

// Fallback for unknown badge names
_BadgeMeta _badgeMeta(String label) =>
    _badgeMetaMap[label] ??
    const _BadgeMeta(
      icon: Icons.workspace_premium_rounded,
      bg: Color(0xFF263238),
      fg: Color(0xFF90A4AE),
    );

// ─────────────────────────────────────────────────────────────────────────────
// Leaderboard tile
// ─────────────────────────────────────────────────────────────────────────────
class _LeaderboardTile extends StatelessWidget {
  const _LeaderboardTile({required this.user, required this.rank});

  final UserModel user;
  final int rank;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final initial = user.displayName?.isNotEmpty == true
        ? user.displayName![0].toUpperCase()
        : (user.email.isNotEmpty ? user.email[0].toUpperCase() : '?');

    return Material(
      color: cs.surfaceContainerLow,
      borderRadius: WanderlyRadius.large,
      child: InkWell(
        borderRadius: WanderlyRadius.large,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => UserProfileScreen(userId: user.uid),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(WanderlySpacing.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Rank number ──────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: SizedBox(
                  width: 24,
                  child: Text(
                    rank.toString(),
                    style:
                        tt.labelLarge?.copyWith(color: cs.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(width: WanderlySpacing.md),

              // ── Avatar ───────────────────────────────────────────────────
              CircleAvatar(
                radius: 22,
                backgroundColor: cs.primaryContainer,
                backgroundImage:
                    (user.photoUrl != null && user.photoUrl!.isNotEmpty)
                        ? CachedNetworkImageProvider(user.photoUrl!)
                        : null,
                child: (user.photoUrl == null || user.photoUrl!.isEmpty)
                    ? Text(
                        initial,
                        style: tt.labelLarge
                            ?.copyWith(color: cs.onPrimaryContainer),
                      )
                    : null,
              ),
              const SizedBox(width: WanderlySpacing.md),

              // ── Name + super-user label + badges ─────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name row ── with golden star for super users
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (user.isSuperUser) ...[
                          const Icon(
                            Icons.star_rounded,
                            color: Color(0xFFFFD700), // golden
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                        ],
                        Flexible(
                          child: Text(
                            user.displayName ?? user.email,
                            style: tt.labelLarge,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),

                    // "Super User" pill
                    if (user.isSuperUser) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD700).withAlpha(30),
                          border: Border.all(
                            color: const Color(0xFFFFD700).withAlpha(120),
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          context.l10n.superUser,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFFFD700),
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ],

                    // Badge chips
                    if (user.isSuperUser && user.superBadges.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: WanderlySpacing.xs,
                        runSpacing: WanderlySpacing.xs,
                        children: user.superBadges
                            .take(3)
                            .map((b) => _BadgeChip(label: b))
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(width: WanderlySpacing.sm),

              // ── Score ────────────────────────────────────────────────────
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${user.contributionScore} ${context.l10n.pts}',
                    style: tt.labelLarge?.copyWith(color: cs.primary),
                  ),
                  Text(
                    '${user.placesCount} ${context.l10n.places}',
                    style:
                        tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Badge chip with icon + colour per badge type
// ─────────────────────────────────────────────────────────────────────────────
class _BadgeChip extends StatelessWidget {
  const _BadgeChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final meta = _badgeMeta(label);

    String translatedLabel = label;
    if (label == 'Top Explorer') {
      translatedLabel = context.l10n.badgeTopExplorer;
    } else if (label == 'Helpful Reviewer') {
      translatedLabel = context.l10n.badgeHelpfulReviewer;
    } else if (label == 'Chat Helper') {
      translatedLabel = context.l10n.badgeChatHelper;
    } else if (label == 'Community Helper') {
      translatedLabel = context.l10n.badgeCommunityHelper;
    } else if (label == 'Rising Star') {
      translatedLabel = context.l10n.badgeRisingStar;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: meta.bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(meta.icon, size: 12, color: meta.fg),
          const SizedBox(width: 4),
          Text(
            translatedLabel,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: meta.fg,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
