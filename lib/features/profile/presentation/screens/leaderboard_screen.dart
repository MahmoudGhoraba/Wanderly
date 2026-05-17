import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
        title: const Text('Leaderboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.place_rounded),
            tooltip: 'Change area',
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
                label: area?.label ?? 'All users',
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
                          label: const Text('All users'),
                          selected: showAll,
                          onSelected: (_) => ref
                              .read(leaderboardAllUsersProvider.notifier)
                              .state = true,
                        ),
                        const SizedBox(width: WanderlySpacing.sm),
                        ChoiceChip(
                          label: const Text('Super users'),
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
                            'Custom area',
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
                    'Could not load leaderboard.',
                    style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ),
                data: (users) {
                  if (users.isEmpty) {
                    return Center(
                      child: Text(
                        area == null
                            ? (showAll
                                ? 'No users yet.'
                                : 'No super users yet.')
                            : (showAll
                                ? 'No users in this area yet.'
                                : 'No super users in this area yet.'),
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
                  Text('Your position', style: tt.labelLarge),
                  Text(
                    rank == null ? 'Not ranked in this area' : '#$rank',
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
                        ? '${radiusKm.toStringAsFixed(1)} km radius'
                        : 'Showing everyone',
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
            children: [
              Text(
                rank.toString(),
                style: tt.labelLarge?.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(width: WanderlySpacing.md),
              CircleAvatar(
                radius: 20,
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.displayName ?? user.email,
                      style: tt.labelLarge,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (user.isSuperUser) ...[
                      const SizedBox(height: 2),
                      Wrap(
                        spacing: WanderlySpacing.xs,
                        children: [
                          if (user.superTier.isNotEmpty)
                            _BadgeChip(label: user.superTier),
                          for (final badge in user.superBadges.take(2))
                            _BadgeChip(label: badge),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${user.contributionScore} pts',
                    style: tt.labelLarge?.copyWith(color: cs.primary),
                  ),
                  Text(
                    '${user.placesCount} places',
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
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
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: WanderlySpacing.xs,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: cs.secondaryContainer,
        borderRadius: WanderlyRadius.extraSmall,
      ),
      child: Text(
        label,
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: cs.onSecondaryContainer),
      ),
    );
  }
}
