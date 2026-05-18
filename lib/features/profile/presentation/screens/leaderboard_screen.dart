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
        title: Text(
          context.l10n.leaderboard,
          style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: -0.5),
        ),
        centerTitle: true,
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
            // Area Banner Picker
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: WanderlySpacing.lg, vertical: WanderlySpacing.sm),
              child: _AreaSummary(
                label: area?.label ?? context.l10n.allUsers,
                radiusKm: area?.radiusKm ?? 0,
                onTap: _openAreaPicker,
              ),
            ),

            // Navigation filter bar card
            Padding(
              padding: const EdgeInsets.fromLTRB(WanderlySpacing.lg, 0, WanderlySpacing.lg, WanderlySpacing.sm),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: WanderlySpacing.md, vertical: WanderlySpacing.sm),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerLow,
                  borderRadius: WanderlyRadius.medium,
                  border: Border.all(color: cs.outlineVariant.withOpacity(0.1)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => ref.read(leaderboardAllUsersProvider.notifier).state = true,
                            borderRadius: WanderlyRadius.pill,
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: showAll ? cs.primary : Colors.transparent,
                                borderRadius: WanderlyRadius.pill,
                              ),
                              child: Text(
                                context.l10n.allUsers,
                                style: tt.labelLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: showAll ? Colors.white : cs.onSurfaceVariant,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: WanderlySpacing.sm),
                        Expanded(
                          child: InkWell(
                            onTap: () => ref.read(leaderboardAllUsersProvider.notifier).state = false,
                            borderRadius: WanderlyRadius.pill,
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: !showAll ? cs.primary : Colors.transparent,
                                borderRadius: WanderlyRadius.pill,
                              ),
                              child: Text(
                                context.l10n.superUsers,
                                style: tt.labelLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: !showAll ? Colors.white : cs.onSurfaceVariant,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 12, thickness: 0.5),
                    Row(
                      children: [
                        Icon(Icons.location_searching_rounded, size: 18, color: cs.onSurfaceVariant.withOpacity(0.6)),
                        const SizedBox(width: WanderlySpacing.sm),
                        Expanded(
                          child: Text(
                            context.l10n.customArea,
                            style: tt.labelLarge?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Switch(
                          value: area != null,
                          activeThumbColor: cs.primary,
                          onChanged: (value) {
                            if (!value) {
                              ref.read(leaderboardAreaProvider.notifier).state = null;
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
                        style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    );
                  }

                  final yourRank = currentUser == null
                      ? null
                      : users.indexWhere((u) => u.uid == currentUser.uid);

                  return ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      WanderlySpacing.lg,
                      WanderlySpacing.sm,
                      WanderlySpacing.lg,
                      WanderlySpacing.lg,
                    ),
                    itemCount: users.length + 1,
                    separatorBuilder: (_, __) => const SizedBox(height: WanderlySpacing.sm),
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

    return Container(
      margin: const EdgeInsets.only(bottom: WanderlySpacing.xs),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [cs.primary.withOpacity(0.9), cs.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: WanderlyRadius.large,
        boxShadow: [
          BoxShadow(
            color: cs.primary.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: WanderlyRadius.large,
          child: Padding(
            padding: const EdgeInsets.all(WanderlySpacing.lg),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.white,
                  child: Text(
                    user?.displayName?.isNotEmpty == true
                        ? user!.displayName![0].toUpperCase()
                        : 'Y',
                    style: tt.labelLarge?.copyWith(color: cs.primary, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: WanderlySpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.yourPosition,
                        style: tt.labelLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        rank == null ? context.l10n.notRankedInArea : '#$rank Place',
                        style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.tune_rounded, color: Colors.white),
              ],
            ),
          ),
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

    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: WanderlyRadius.medium,
        border: Border.all(color: cs.outlineVariant.withOpacity(0.1)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: WanderlyRadius.medium,
          child: Padding(
            padding: const EdgeInsets.all(WanderlySpacing.md),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(WanderlySpacing.sm),
                  decoration: BoxDecoration(
                    color: cs.primary.withOpacity(0.1),
                    borderRadius: WanderlyRadius.small,
                  ),
                  child: Icon(Icons.near_me_rounded, color: cs.primary),
                ),
                const SizedBox(width: WanderlySpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: tt.labelLarge?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(
                        radiusKm > 0
                            ? context.l10n.kmRadius(radiusKm.toStringAsFixed(1))
                            : context.l10n.showingEveryone,
                        style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant.withOpacity(0.8)),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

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
    bg: Color(0xFFE8F5E9),
    fg: Color(0xFF2E7D32),
  ),
  'Helpful Reviewer': _BadgeMeta(
    icon: Icons.rate_review_rounded,
    bg: Color(0xFFE8EAF6),
    fg: Color(0xFF283593),
  ),
  'Chat Helper': _BadgeMeta(
    icon: Icons.forum_rounded,
    bg: Color(0xFFF3E5F5),
    fg: Color(0xFF6A1B9A),
  ),
  'Community Helper': _BadgeMeta(
    icon: Icons.volunteer_activism_rounded,
    bg: Color(0xFFFBE9E7),
    fg: Color(0xFFD84315),
  ),
  'Rising Star': _BadgeMeta(
    icon: Icons.auto_awesome_rounded,
    bg: Color(0xFFFFF8E1),
    fg: Color(0xFFFF8F00),
  ),
};

_BadgeMeta _badgeMeta(String label) =>
    _badgeMetaMap[label] ??
    const _BadgeMeta(
      icon: Icons.workspace_premium_rounded,
      bg: Color(0xFFECEFF1),
      fg: Color(0xFF37474F),
    );

class _LeaderboardTile extends StatelessWidget {
  const _LeaderboardTile({required this.user, required this.rank});

  final UserModel user;
  final int rank;

  Widget _buildRankBadge(ColorScheme cs) {
    if (rank == 1) {
      return Container(
        width: 26,
        height: 26,
        decoration: const BoxDecoration(
          color: Color(0xFFFFD700),
          shape: BoxShape.circle,
        ),
        child: const Center(
          child: Icon(Icons.emoji_events_rounded, color: Colors.white, size: 15),
        ),
      );
    } else if (rank == 2) {
      return Container(
        width: 26,
        height: 26,
        decoration: const BoxDecoration(
          color: Color(0xFFC0C0C0),
          shape: BoxShape.circle,
        ),
        child: const Center(
          child: Icon(Icons.emoji_events_rounded, color: Colors.white, size: 15),
        ),
      );
    } else if (rank == 3) {
      return Container(
        width: 26,
        height: 26,
        decoration: const BoxDecoration(
          color: Color(0xFFCD7F32),
          shape: BoxShape.circle,
        ),
        child: const Center(
          child: Icon(Icons.emoji_events_rounded, color: Colors.white, size: 15),
        ),
      );
    }
    return SizedBox(
      width: 26,
      child: Text(
        rank.toString(),
        style: TextStyle(
          color: cs.onSurfaceVariant.withOpacity(0.6),
          fontWeight: FontWeight.w900,
          fontSize: 14,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final initial = user.displayName?.isNotEmpty == true
        ? user.displayName![0].toUpperCase()
        : (user.email.isNotEmpty ? user.email[0].toUpperCase() : '?');

    return Material(
      color: cs.surfaceContainerLow,
      borderRadius: WanderlyRadius.medium,
      borderOnForeground: false,
      child: InkWell(
        borderRadius: WanderlyRadius.medium,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => UserProfileScreen(userId: user.uid),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: WanderlySpacing.md, vertical: WanderlySpacing.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildRankBadge(cs),
              const SizedBox(width: WanderlySpacing.md),

              // Avatar
              CircleAvatar(
                radius: 22,
                backgroundColor: cs.primary.withOpacity(0.15),
                backgroundImage:
                    (user.photoUrl != null && user.photoUrl!.isNotEmpty)
                        ? CachedNetworkImageProvider(user.photoUrl!)
                        : null,
                child: (user.photoUrl == null || user.photoUrl!.isEmpty)
                    ? Text(
                        initial,
                        style: TextStyle(color: cs.primary, fontWeight: FontWeight.bold),
                      )
                    : null,
              ),
              const SizedBox(width: WanderlySpacing.md),

              // Name + super user + badges
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (user.isSuperUser) ...[
                          const Icon(
                            Icons.star_rounded,
                            color: Color(0xFFFFD700),
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                        ],
                        Flexible(
                          child: Text(
                            user.displayName ?? user.email,
                            style: tt.labelLarge?.copyWith(fontWeight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),

                    if (user.isSuperUser) ...[
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD700).withOpacity(0.15),
                          border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.5)),
                          borderRadius: WanderlyRadius.pill,
                        ),
                        child: Text(
                          context.l10n.superUser.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFC5A059),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],

                    if (user.isSuperUser && user.superBadges.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: WanderlySpacing.xs,
                        runSpacing: WanderlySpacing.xs,
                        children: user.superBadges
                            .take(2)
                            .map((b) => _BadgeChip(label: b))
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(width: WanderlySpacing.sm),

              // Score
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${user.contributionScore} ${context.l10n.pts}',
                    style: tt.labelLarge?.copyWith(color: cs.primary, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${user.placesCount} ${context.l10n.places}',
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant.withOpacity(0.7)),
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
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: meta.bg,
        borderRadius: WanderlyRadius.pill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(meta.icon, size: 10, color: meta.fg),
          const SizedBox(width: 3),
          Text(
            translatedLabel,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: meta.fg,
            ),
          ),
        ],
      ),
    );
  }
}
