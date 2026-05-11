import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/features/auth/presentation/providers/auth_provider.dart';
import 'package:wanderly/features/profile/presentation/providers/user_provider.dart';
import 'package:wanderly/shared/models/place_model.dart';
import 'package:wanderly/shared/models/user_model.dart';
import 'package:wanderly/shared/widgets/wanderly_button.dart';
import 'package:wanderly/shared/widgets/wanderly_error_widget.dart';
import 'package:wanderly/shared/widgets/wanderly_shimmer.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final userAsync = ref.watch(currentUserProvider);
    final favoritesAsync = ref.watch(favoritePlacesProvider);

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ─────────────────────────────────────────────────────
            userAsync.when(
              data: (user) =>
                  user != null ? _UserHeader(user: user) : const SizedBox(),
              loading: () => const Padding(
                padding: EdgeInsets.all(WanderlySpacing.xl),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, __) => const SizedBox(),
            ),

            // ── Saved places label ─────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                WanderlySpacing.lg,
                WanderlySpacing.lg,
                WanderlySpacing.lg,
                WanderlySpacing.sm,
              ),
              child: Text('Saved Places', style: tt.titleMedium),
            ),

            // ── Favorites list ─────────────────────────────────────────────
            Expanded(
              child: favoritesAsync.when(
                data: (places) => places.isEmpty
                    ? _EmptyFavorites(cs: cs, tt: tt)
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: WanderlySpacing.lg,
                        ),
                        itemCount: places.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: WanderlySpacing.sm),
                        itemBuilder: (_, i) => _FavoriteTile(place: places[i]),
                      ),
                loading: () => const PlaceListShimmer(count: 4),
                error: (_, __) => WanderlyErrorWidget(
                  message: 'Could not load saved places.',
                  onRetry: () => ref.invalidate(favoritePlacesProvider),
                ),
              ),
            ),

            // ── Sign out ────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(WanderlySpacing.lg),
              child: WanderlyButton(
                label: 'Sign Out',
                variant: WanderlyButtonVariant.ghost,
                width: double.infinity,
                leadingIcon: const Icon(Icons.logout_rounded, size: 18),
                onPressed: () =>
                    ref.read(authNotifierProvider.notifier).signOut(),
              ),
            ),
          ],
        ),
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

    return Container(
      padding: const EdgeInsets.all(WanderlySpacing.lg),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withAlpha(60),
        border: Border(
          bottom: BorderSide(
            color: cs.outlineVariant.withAlpha(38),
          ),
        ),
      ),
      child: Row(
        children: [
          _Avatar(photoUrl: user.photoUrl, displayName: user.displayName),
          const SizedBox(width: WanderlySpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (user.displayName != null && user.displayName!.isNotEmpty)
                  Text(
                    user.displayName!,
                    style: tt.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                Text(
                  user.email,
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (user.isPremium && user.contributionScore > 50) ...[
                  const SizedBox(height: WanderlySpacing.xs),
                  _SuperUserBadge(score: user.contributionScore),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({this.photoUrl, this.displayName});

  final String? photoUrl;
  final String? displayName;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final initial = (displayName?.isNotEmpty == true)
        ? displayName![0].toUpperCase()
        : '?';

    if (photoUrl != null && photoUrl!.isNotEmpty) {
      return CircleAvatar(
        radius: 28,
        backgroundImage: CachedNetworkImageProvider(photoUrl!),
        backgroundColor: cs.primaryContainer,
      );
    }
    return CircleAvatar(
      radius: 28,
      backgroundColor: cs.primaryContainer,
      child: Text(
        initial,
        style: TextStyle(
          color: cs.onPrimaryContainer,
          fontWeight: FontWeight.w600,
          fontSize: 20,
        ),
      ),
    );
  }
}

class _FavoriteTile extends ConsumerWidget {
  const _FavoriteTile({required this.place});

  final PlaceModel place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: WanderlyRadius.large,
      ),
      child: Row(
        children: [
          // Thumbnail
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(WanderlyRadius.lg),
            ),
            child: place.imageUrl != null && place.imageUrl!.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: place.imageUrl!,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => _ImagePlaceholder(cs: cs),
                  )
                : _ImagePlaceholder(cs: cs),
          ),
          // Info
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: WanderlySpacing.md,
                vertical: WanderlySpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: WanderlySpacing.xs),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: WanderlySpacing.xs,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: cs.secondaryContainer,
                          borderRadius: WanderlyRadius.extraSmall,
                        ),
                        child: Text(
                          place.category,
                          style: tt.labelSmall
                              ?.copyWith(color: cs.onSecondaryContainer),
                        ),
                      ),
                      const SizedBox(width: WanderlySpacing.sm),
                      Icon(Icons.star_rounded, size: 14, color: cs.primary),
                      const SizedBox(width: 2),
                      Text(
                        place.rating.toStringAsFixed(1),
                        style: tt.labelSmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Unfavorite button
          IconButton(
            icon: const Icon(Icons.favorite_rounded, color: Colors.red),
            onPressed: () => ref
                .read(favoritesNotifierProvider.notifier)
                .toggle(place.id, currentlyFavorited: true),
          ),
        ],
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder({required this.cs});

  final ColorScheme cs;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      height: 80,
      color: cs.surfaceContainerHigh,
      child: Icon(Icons.place_rounded, color: cs.onSurfaceVariant, size: 28),
    );
  }
}

class _SuperUserBadge extends StatelessWidget {
  const _SuperUserBadge({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: WanderlySpacing.sm,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: WanderlyRadius.pill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.workspace_premium_rounded,
              size: 13, color: cs.onPrimaryContainer),
          const SizedBox(width: 4),
          Text(
            'Super User · $score pts',
            style: tt.labelSmall?.copyWith(
              color: cs.onPrimaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites({required this.cs, required this.tt});

  final ColorScheme cs;
  final TextTheme tt;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: cs.primaryContainer,
              borderRadius: WanderlyRadius.large,
            ),
            child: Icon(
              Icons.favorite_border_rounded,
              color: cs.onPrimaryContainer,
              size: 36,
            ),
          ),
          const SizedBox(height: WanderlySpacing.lg),
          Text('No saved places yet', style: tt.titleMedium),
          const SizedBox(height: WanderlySpacing.xs),
          Text(
            'Tap the heart on any place to save it.',
            style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
