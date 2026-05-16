import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/features/auth/presentation/providers/auth_provider.dart';
import 'package:wanderly/features/maps/data/place_repository.dart';
import 'package:wanderly/features/maps/presentation/screens/add_place_screen.dart';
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
    final placesAsync = ref.watch(rawPlacesProvider);

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
      ),
      body: userAsync.when(
        data: (user) {
          if (user == null) return const Center(child: Text('User not found'));
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _UserHeaderCard(user: user),
                const SizedBox(height: WanderlySpacing.lg),
                _ProfileInfoCard(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  value: user.email,
                ),
                _ProfileInfoCard(
                  icon: Icons.local_offer_outlined,
                  label: 'Interests',
                  content: user.preferredCategories.isEmpty
                      ? Text('No interests selected',
                          style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant))
                      : Wrap(
                          spacing: 8,
                          children: user.preferredCategories
                              .map((c) => Chip(
                                    label: Text(c, style: tt.labelSmall),
                                    visualDensity: VisualDensity.compact,
                                  ))
                              .toList(),
                        ),
                ),
                _ProfileInfoCard(
                  icon: Icons.euro_symbol_rounded,
                  label: 'Budget Range',
                  value: user.budgetRange.isEmpty ? 'Not set' : user.budgetRange,
                ),
                const SizedBox(height: WanderlySpacing.lg),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: WanderlySpacing.lg),
                  child: Text('Saved Places', style: tt.titleMedium),
                ),
                const SizedBox(height: WanderlySpacing.sm),
                favoritesAsync.when(
                  data: (places) => places.isEmpty
                      ? _EmptyFavorites(cs: cs, tt: tt)
                      : ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: WanderlySpacing.lg),
                          itemCount: places.length,
                          separatorBuilder: (_, __) => const SizedBox(height: WanderlySpacing.sm),
                          itemBuilder: (_, i) => _FavoriteTile(place: places[i]),
                        ),
                  loading: () => const PlaceListShimmer(count: 2),
                  error: (_, __) => const SizedBox(),
                ),
                const SizedBox(height: WanderlySpacing.lg),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: WanderlySpacing.lg),
                  child: Text('My Places', style: tt.titleMedium),
                ),
                const SizedBox(height: WanderlySpacing.sm),
                placesAsync.when(
                  data: (places) {
                    final mine = places.where((p) => p.creatorUid == user.uid).toList();
                    if (mine.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.all(WanderlySpacing.xl),
                        child: Center(
                          child: Text('No places added yet',
                              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                        ),
                      );
                    }
                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: WanderlySpacing.lg),
                      itemCount: mine.length,
                      separatorBuilder: (_, __) => const SizedBox(height: WanderlySpacing.sm),
                      itemBuilder: (_, i) => _MyPlaceTile(place: mine[i]),
                    );
                  },
                  loading: () => const PlaceListShimmer(count: 2),
                  error: (_, __) => const SizedBox(),
                ),
                Padding(
                  padding: const EdgeInsets.all(WanderlySpacing.lg),
                  child: WanderlyButton(
                    label: 'Logout',
                    variant: WanderlyButtonVariant.ghost,
                    width: double.infinity,
                    leadingIcon: const Icon(Icons.logout_rounded, size: 18),
                    onPressed: () => ref.read(authNotifierProvider.notifier).signOut(),
                  ),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: WanderlySpacing.xl),
                    child: Column(
                      children: [
                        Text('Wanderly v1.0.0',
                            style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
                        Text('Made with ❤️ for travelers',
                            style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => WanderlyErrorWidget(
          message: 'Error loading profile',
          onRetry: () => ref.invalidate(currentUserProvider),
        ),
      ),
    );
  }
}

class _UserHeaderCard extends StatelessWidget {
  const _UserHeaderCard({required this.user});
  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Container(
      margin: const EdgeInsets.all(WanderlySpacing.lg),
      padding: const EdgeInsets.all(WanderlySpacing.xl),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: WanderlyRadius.large,
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withAlpha(10),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              _Avatar(photoUrl: user.photoUrl, displayName: user.displayName),
              const SizedBox(width: WanderlySpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.displayName ?? 'New Traveler',
                      style: tt.headlineSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      user.email,
                      style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: WanderlySpacing.xl),
          WanderlyButton(
            label: 'Edit Profile',
            width: double.infinity,
            leadingIcon: const Icon(Icons.edit_outlined, size: 18),
            onPressed: () => context.push('/edit-profile'),
          ),
        ],
      ),
    );
  }
}

class _ProfileInfoCard extends StatelessWidget {
  const _ProfileInfoCard({
    required this.icon,
    required this.label,
    this.value,
    this.content,
  });

  final IconData icon;
  final String label;
  final String? value;
  final Widget? content;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: WanderlySpacing.lg,
        vertical: WanderlySpacing.xs,
      ),
      padding: const EdgeInsets.all(WanderlySpacing.lg),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: WanderlyRadius.medium,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: cs.primaryContainer.withAlpha(40),
              borderRadius: WanderlyRadius.small,
            ),
            child: Icon(icon, color: cs.primary, size: 20),
          ),
          const SizedBox(width: WanderlySpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
                const SizedBox(height: 4),
                if (value != null)
                  Text(value!, style: tt.bodyLarge?.copyWith(fontWeight: FontWeight.w500))
                else if (content != null)
                  content!,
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
    final initial = (displayName?.isNotEmpty == true) ? displayName![0].toUpperCase() : '?';

    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: cs.outlineVariant.withAlpha(50), width: 2),
      ),
      child: ClipOval(
        child: photoUrl != null && photoUrl!.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: photoUrl!,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(color: cs.surfaceContainer),
                errorWidget: (context, url, error) => _InitialAvatar(initial: initial, cs: cs),
              )
            : _InitialAvatar(initial: initial, cs: cs),
      ),
    );
  }
}

class _InitialAvatar extends StatelessWidget {
  const _InitialAvatar({required this.initial, required this.cs});
  final String initial;
  final ColorScheme cs;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: cs.primaryContainer,
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          color: cs.onPrimaryContainer,
          fontWeight: FontWeight.bold,
          fontSize: 24,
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
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(left: Radius.circular(WanderlyRadius.lg)),
            child: place.imageUrl != null && place.imageUrl!.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: place.imageUrl!,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                  )
                : Container(width: 80, height: 80, color: cs.surfaceContainerHigh),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: WanderlySpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(place.name, style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                  Text(place.category, style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
                ],
              ),
            ),
          ),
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

class _MyPlaceTile extends StatelessWidget {
  const _MyPlaceTile({required this.place});
  final PlaceModel place;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: WanderlyRadius.large,
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(left: Radius.circular(WanderlyRadius.lg)),
            child: place.imageUrl != null && place.imageUrl!.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: place.imageUrl!,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                  )
                : Container(width: 80, height: 80, color: cs.surfaceContainerHigh),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: WanderlySpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(place.name, style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                  Text(place.category, style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
                ],
              ),
            ),
          ),
          IconButton(
            icon: Icon(Icons.edit_rounded, color: cs.primary),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AddPlaceScreen(place: place),
              ),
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
    return Padding(
      padding: const EdgeInsets.all(WanderlySpacing.xl),
      child: Center(
        child: Text('No saved places yet',
            style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
      ),
    );
  }
}
