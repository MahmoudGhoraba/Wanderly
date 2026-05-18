import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:wanderly/core/l10n/l10n.dart';
import 'package:wanderly/core/services/location_service.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/features/home/presentation/providers/shell_providers.dart';
import 'package:wanderly/features/chat/data/chat_repository.dart';
import 'package:wanderly/features/chat/presentation/screens/conversation_screen.dart';
import 'package:wanderly/features/maps/data/place_repository.dart';
import 'package:wanderly/features/maps/presentation/providers/category_filter_provider.dart';
import 'package:wanderly/features/maps/presentation/providers/map_interaction_provider.dart';
import 'package:wanderly/features/maps/presentation/providers/search_filters_provider.dart';
import 'package:wanderly/features/maps/presentation/providers/search_recommendations_provider.dart';
import 'package:wanderly/features/maps/presentation/providers/search_results_provider.dart';
import 'package:wanderly/features/profile/presentation/providers/user_provider.dart';
import 'package:wanderly/shared/models/place_model.dart';
import 'package:wanderly/shared/widgets/wanderly_empty_state.dart';
import 'package:wanderly/shared/widgets/wanderly_error_widget.dart';
import 'package:wanderly/shared/widgets/wanderly_shimmer.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  bool _hasText = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _selectPlace(PlaceModel place) {
    HapticFeedback.lightImpact();
    ref.read(selectedPlaceProvider.notifier).state = place;
    ref.read(currentTabProvider.notifier).state = 0;
  }

  void _onTextChanged(String query) {
    setState(() => _hasText = query.isNotEmpty);
    ref.read(searchQueryProvider.notifier).update(query);
  }

  void _clearSearch() {
    _controller.clear();
    setState(() => _hasText = false);
    ref.read(searchQueryProvider.notifier).clear();
  }

  double? _distanceTo(PlaceModel place, Position? position) {
    if (position == null) return null;
    return Geolocator.distanceBetween(
        position.latitude, position.longitude, place.lat, place.lng);
  }

  void _openFiltersSheet() {
    final currentFilters = ref.read(searchFiltersProvider);
    final currentCategory = ref.read(categoryFilterProvider);
    final l10n = context.l10n;

    var budget = currentFilters.budgetRange;
    var minRating = currentFilters.minRating;
    var maxDistanceKm = currentFilters.maxDistanceKm;
    var category = List<String>.from(currentCategory);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(WanderlyRadius.xl),
        ),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final cs = Theme.of(ctx).colorScheme;
          final tt = Theme.of(ctx).textTheme;
          final clampedDistance = maxDistanceKm.clamp(0.5, 500.0);

          return SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                left: WanderlySpacing.lg,
                right: WanderlySpacing.lg,
                top: WanderlySpacing.lg,
                bottom: MediaQuery.of(ctx).viewInsets.bottom +
                    WanderlySpacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(l10n.filters, style: tt.titleMedium),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: WanderlySpacing.sm),
                  Text(l10n.category, style: tt.labelLarge),
                  const SizedBox(height: WanderlySpacing.sm),
                  Wrap(
                    spacing: WanderlySpacing.sm,
                    runSpacing: WanderlySpacing.sm,
                    children: [
                      for (final cat in kCategories)
                        _FilterChip(
                          label: l10n.translateCategory(cat),
                          selected: category.contains(cat),
                          onTap: () => setModalState(() {
                            if (cat == 'All') {
                              category = ['All'];
                            } else {
                              category.remove('All');
                              if (category.contains(cat)) {
                                category.remove(cat);
                              } else {
                                category.add(cat);
                              }
                              if (category.isEmpty) {
                                category = ['All'];
                              }
                            }
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: WanderlySpacing.lg),
                  Text(l10n.budget, style: tt.labelLarge),
                  const SizedBox(height: WanderlySpacing.sm),
                  Row(
                    children: [
                      _BudgetChip(
                        label: '€',
                        selected: budget == '€',
                        onTap: () =>
                            setModalState(() => budget = budget == '€' ? '' : '€'),
                      ),
                      const SizedBox(width: WanderlySpacing.sm),
                      _BudgetChip(
                        label: '€€',
                        selected: budget == '€€',
                        onTap: () =>
                            setModalState(() => budget = budget == '€€' ? '' : '€€'),
                      ),
                      const SizedBox(width: WanderlySpacing.sm),
                      _BudgetChip(
                        label: '€€€',
                        selected: budget == '€€€',
                        onTap: () => setModalState(
                            () => budget = budget == '€€€' ? '' : '€€€'),
                      ),
                    ],
                  ),
                  const SizedBox(height: WanderlySpacing.lg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(l10n.minimumRating, style: tt.labelLarge),
                      Text(
                        minRating <= 0
                            ? l10n.any
                            : '${minRating.toStringAsFixed(1)}+',
                        style: tt.labelSmall?.copyWith(color: cs.primary),
                      ),
                    ],
                  ),
                  Slider(
                    value: minRating.clamp(0, 5),
                    min: 0,
                    max: 5,
                    divisions: 10,
                    label: minRating <= 0
                        ? l10n.any
                        : '${minRating.toStringAsFixed(1)}+',
                    onChanged: (value) =>
                        setModalState(() => minRating = value),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(l10n.maximumDistance, style: tt.labelLarge),
                      Text(
                        clampedDistance >= 500
                            ? l10n.any
                            : l10n.kmRadius(clampedDistance.toStringAsFixed(1)),
                        style: tt.labelSmall?.copyWith(color: cs.primary),
                      ),
                    ],
                  ),
                  Slider(
                    value: clampedDistance,
                    min: 0.5,
                    max: 500,
                    label: clampedDistance >= 500
                        ? l10n.any
                        : '${clampedDistance.toStringAsFixed(1)} km',
                    onChanged: (value) =>
                        setModalState(() => maxDistanceKm = value),
                  ),
                  const SizedBox(height: WanderlySpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setModalState(() {
                            budget = '';
                            minRating = 0;
                            maxDistanceKm = 500;
                            category = ['All'];
                          }),
                          child: Text(l10n.reset),
                        ),
                      ),
                      const SizedBox(width: WanderlySpacing.sm),
                      Expanded(
                        child: FilledButton(
                          onPressed: () async {
                            ref
                                .read(searchFiltersProvider.notifier)
                                .setBudgetRange(budget);
                            ref
                                .read(searchFiltersProvider.notifier)
                                .setMinRating(minRating);
                            ref
                                .read(searchFiltersProvider.notifier)
                                .setMaxDistanceKm(maxDistanceKm);
                            ref
                                .read(categoryFilterProvider.notifier)
                                .set(category);

                            await ref
                                .read(profileNotifierProvider.notifier)
                                .updateProfile(
                                  budgetRange: budget,
                                  preferredCategories:
                                      category.contains('All') ? [] : category,
                                  minRating: minRating,
                                  maxDistanceKm: maxDistanceKm,
                                );
                            if (!ctx.mounted) return;
                            Navigator.of(ctx).pop();
                          },
                          child: Text(l10n.applyFilters),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openSortSheet() {
    final current = ref.read(searchFiltersProvider).sortOption;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(WanderlyRadius.xl),
        ),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(WanderlySpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.sortBy, style: Theme.of(ctx).textTheme.titleMedium),
                const SizedBox(height: WanderlySpacing.sm),
                _SortOptionTile(
                  title: context.l10n.nearest,
                  subtitle: context.l10n.nearestSubtitle,
                  selected: current == SearchSortOption.nearest,
                  onTap: () {
                    ref
                        .read(searchFiltersProvider.notifier)
                        .setSortOption(SearchSortOption.nearest);
                    Navigator.of(ctx).pop();
                  },
                ),
                _SortOptionTile(
                  title: context.l10n.highestRated,
                  subtitle: context.l10n.highestRatedSubtitle,
                  selected: current == SearchSortOption.highestRated,
                  onTap: () {
                    ref
                        .read(searchFiltersProvider.notifier)
                        .setSortOption(SearchSortOption.highestRated);
                    Navigator.of(ctx).pop();
                  },
                ),
                _SortOptionTile(
                  title: context.l10n.mostPopular,
                  subtitle: context.l10n.mostPopularSubtitle,
                  selected: current == SearchSortOption.mostPopular,
                  onTap: () {
                    ref
                        .read(searchFiltersProvider.notifier)
                        .setSortOption(SearchSortOption.mostPopular);
                    Navigator.of(ctx).pop();
                  },
                ),
                _SortOptionTile(
                  title: context.l10n.superUserPostsFirst,
                  subtitle: context.l10n.superUserPostsFirstSubtitle,
                  selected: current == SearchSortOption.superUserFirst,
                  onTap: () {
                    ref
                        .read(searchFiltersProvider.notifier)
                        .setSortOption(SearchSortOption.superUserFirst);
                    Navigator.of(ctx).pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final placesAsync = ref.watch(searchResultsProvider);
    final filters = ref.watch(searchFiltersProvider);
    final recommendationsAsync = ref.watch(aiRecommendationsProvider);
    final query = ref.watch(searchQueryProvider);
    final selectedCategory = ref.watch(categoryFilterProvider);
    final position = ref.watch(userLocationProvider).valueOrNull;
    final hasActiveFilters = !selectedCategory.contains('All') ||
      filters.budgetRange.isNotEmpty ||
      filters.minRating > 0 ||
      filters.maxDistanceKm < 500;

    ref.listen<AsyncValue<Position?>>(userLocationProvider, (_, next) {
      final pos = next.valueOrNull;
      if (pos == null) return;
      final current = ref.read(nearbyCenterProvider);
      if (current == null) {
        ref.read(nearbyCenterProvider.notifier).state =
            LatLng(pos.latitude, pos.longitude);
      }
    });

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Name search bar ────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: WanderlySpacing.lg,
                vertical: WanderlySpacing.lg,
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: WanderlySpacing.sm),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.search,
                      onChanged: _onTextChanged,
                      onSubmitted: (_) {
                        placesAsync.whenData((places) {
                          if (places.length == 1) _selectPlace(places.first);
                        });
                      },
                      decoration: InputDecoration(
                        hintText: context.l10n.searchPlaces,
                        prefixIcon: const Icon(Icons.search_rounded),
                        filled: true,
                        fillColor: cs.surfaceContainerHigh,
                        contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: WanderlySpacing.md),
                        border: OutlineInputBorder(
                          borderRadius: WanderlyRadius.pill,
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: WanderlyRadius.pill,
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: WanderlyRadius.pill,
                          borderSide: BorderSide(color: cs.primary, width: 2),
                        ),
                        suffixIcon: _hasText
                            ? IconButton(
                                icon: const Icon(Icons.close_rounded),
                                tooltip: 'Clear',
                                onPressed: _clearSearch,
                              )
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(
                WanderlySpacing.lg,
                WanderlySpacing.xs,
                WanderlySpacing.lg,
                WanderlySpacing.sm,
              ),
              child: Row(
                children: [
                  _ActionPill(
                    icon: Icons.tune_rounded,
                    label: context.l10n.filters,
                    isActive: hasActiveFilters,
                    onTap: _openFiltersSheet,
                  ),
                  const SizedBox(width: WanderlySpacing.sm),
                  _ActionPill(
                    icon: Icons.swap_vert_rounded,
                    label: context.l10n.sort,
                    isActive: filters.sortOption != SearchSortOption.nearest,
                    onTap: _openSortSheet,
                  ),
                  const Spacer(),
                  if (hasActiveFilters || query.isNotEmpty)
                    TextButton(
                      onPressed: () async {
                        ref
                            .read(searchFiltersProvider.notifier)
                            .setBudgetRange('');
                        ref
                            .read(searchFiltersProvider.notifier)
                            .setMinRating(0);
                        ref
                            .read(searchFiltersProvider.notifier)
                            .setMaxDistanceKm(500);
                        ref
                            .read(searchFiltersProvider.notifier)
                            .setSortOption(SearchSortOption.nearest);
                        ref.read(categoryFilterProvider.notifier).set(const ['All']);
                        _clearSearch();

                        await ref
                            .read(profileNotifierProvider.notifier)
                            .updateProfile(
                              budgetRange: '',
                              preferredCategories: const [],
                              minRating: 0,
                              maxDistanceKm: 500,
                            );
                      },
                      child: Text(context.l10n.clearAll),
                    ),
                ],
              ),
            ),

            // ── For You (AI) ───────────────────────────────────────────
            if (query.isEmpty)
              recommendationsAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
                data: (items) {
                  if (items.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          WanderlySpacing.lg,
                          WanderlySpacing.sm,
                          WanderlySpacing.lg,
                          WanderlySpacing.xs,
                        ),
                        child: Row(
                          children: [
                            Text(context.l10n.forYou, style: tt.titleSmall),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 152,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(
                            horizontal: WanderlySpacing.lg,
                          ),
                          scrollDirection: Axis.horizontal,
                          itemBuilder: (_, i) => _ForYouCard(
                            place: items[i],
                            onTap: () => _selectPlace(items[i]),
                            distance: _distanceTo(items[i], position),
                          ),
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: WanderlySpacing.sm),
                          itemCount: items.length,
                        ),
                      ),
                    ],
                  );
                },
              ),

            // ── Results header ─────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                WanderlySpacing.lg,
                WanderlySpacing.md,
                WanderlySpacing.lg,
                WanderlySpacing.xs,
              ),
              child: placesAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
                data: (places) => Text(
                  context.l10n.placesFound(places.length.toString()),
                  style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ),
            ),

            // ── Results list ───────────────────────────────────────────
            Expanded(
              child: placesAsync.when(
                loading: () => const PlaceListShimmer(),
                error: (_, __) => WanderlyErrorWidget(
                  message: 'Could not load places.',
                  onRetry: () => ref.invalidate(rawPlacesProvider),
                ),
                data: (rawPlaces) {
                  if (rawPlaces.isEmpty) {
                    return SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: WanderlySpacing.xl),
                        child: WanderlyEmptyState(
                          icon: Icons.search_off_rounded,
                          title: query.isNotEmpty
                              ? context.l10n.noResultsFound
                              : context.l10n.noPlacesInCategory,
                          subtitle: query.isNotEmpty
                              ? context.l10n.tryDifferentName
                              : context.l10n.switchToAll,
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      WanderlySpacing.lg,
                      WanderlySpacing.xs,
                      WanderlySpacing.lg,
                      WanderlySpacing.lg,
                    ),
                      itemCount: rawPlaces.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: WanderlySpacing.xs),
                    itemBuilder: (_, i) => _ResultTile(
                      place: rawPlaces[i],
                      distance: _distanceTo(rawPlaces[i], position),
                      onTap: () => _selectPlace(rawPlaces[i]),
                    ),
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

// ── Category filter chip ───────────────────────────────────────────────────────

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(
          horizontal: WanderlySpacing.md,
          vertical: WanderlySpacing.sm,
        ),
        decoration: BoxDecoration(
          color: selected ? cs.primaryContainer : cs.surfaceContainerHigh,
          borderRadius: WanderlyRadius.pill,
        ),
        child: Text(
          label,
          style: tt.labelMedium?.copyWith(
            color: selected ? cs.onPrimaryContainer : cs.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: WanderlyRadius.pill,
      child: Ink(
        padding: const EdgeInsets.symmetric(
          horizontal: WanderlySpacing.md,
          vertical: WanderlySpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isActive ? cs.primaryContainer : cs.surfaceContainerHigh,
          borderRadius: WanderlyRadius.pill,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 16,
                color: isActive ? cs.onPrimaryContainer : cs.onSurfaceVariant),
            const SizedBox(width: WanderlySpacing.xs),
            Text(
              label,
              style: tt.labelMedium?.copyWith(
                color:
                    isActive ? cs.onPrimaryContainer : cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BudgetChip extends StatelessWidget {
  const _BudgetChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: WanderlyRadius.medium,
      child: Ink(
        padding: const EdgeInsets.symmetric(
          horizontal: WanderlySpacing.md,
          vertical: WanderlySpacing.sm,
        ),
        decoration: BoxDecoration(
          color: selected ? cs.primaryContainer : cs.surfaceContainerHigh,
          borderRadius: WanderlyRadius.medium,
        ),
        child: Text(
          label,
          style: tt.labelMedium?.copyWith(
            color: selected ? cs.onPrimaryContainer : cs.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _SortOptionTile extends StatelessWidget {
  const _SortOptionTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title, style: tt.labelLarge),
      subtitle:
          Text(subtitle, style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
      trailing:
          selected ? Icon(Icons.check_rounded, color: cs.primary) : null,
      onTap: onTap,
    );
  }
}

class _ForYouCard extends StatelessWidget {
  const _ForYouCard({
    required this.place,
    required this.onTap,
    this.distance,
  });

  final PlaceModel place;
  final VoidCallback onTap;
  final double? distance;

  String _formatDistance(double metres) {
    if (metres < 1000) return '${metres.round()} m';
    return '${(metres / 1000).toStringAsFixed(1)} km';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: WanderlyRadius.large,
      child: Ink(
        width: 180,
        padding: const EdgeInsets.all(WanderlySpacing.sm),
        decoration: BoxDecoration(
          color: cs.surfaceContainerLow,
          borderRadius: WanderlyRadius.large,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: WanderlyRadius.medium,
                child: place.imageUrl != null && place.imageUrl!.isNotEmpty
                    ? Image.network(
                        place.imageUrl!,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        width: double.infinity,
                        color: cs.primaryContainer,
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.place_rounded,
                          color: cs.onPrimaryContainer,
                          size: 28,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: WanderlySpacing.sm),
            Text(
              place.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tt.labelLarge,
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Icon(Icons.star_rounded, size: 12, color: cs.primary),
                const SizedBox(width: 2),
                Text(
                  place.rating.toStringAsFixed(1),
                  style: tt.labelSmall,
                ),
                if (distance != null) ...[
                  const SizedBox(width: WanderlySpacing.xs),
                  Text(
                    '• ${_formatDistance(distance!)}',
                    style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 4),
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
                style: tt.labelSmall?.copyWith(color: cs.onSecondaryContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Result tile ────────────────────────────────────────────────────────────────

class _ResultTile extends ConsumerStatefulWidget {
  const _ResultTile({
    required this.place,
    required this.onTap,
    this.distance,
  });

  final PlaceModel place;
  final VoidCallback onTap;

  /// Metres from the user's position; null when location is unavailable.
  final double? distance;

  @override
  ConsumerState<_ResultTile> createState() => _ResultTileState();
}

class _ResultTileState extends ConsumerState<_ResultTile> {
  bool _startingChat = false;

  String _formatDistance(double metres) {
    if (metres < 1000) return '${metres.round()} m';
    return '${(metres / 1000).toStringAsFixed(1)} km';
  }

  Future<void> _startChat() async {
    final currentUser = ref.read(currentUserProvider).valueOrNull;
    final creatorUid = widget.place.creatorUid;
    if (currentUser == null || creatorUid == null) return;

    setState(() => _startingChat = true);
    try {
      final chatId =
          await ref.read(chatRepositoryProvider).getOrCreateChat(
                currentUid: currentUser.uid,
                otherUid: creatorUid,
                ownerUid: creatorUid,
                placeId: widget.place.id,
                placeName: widget.place.name,
              );
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ConversationScreen(
            chatId: chatId,
            placeName: widget.place.name,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _startingChat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final currentUser = ref.watch(currentUserProvider).valueOrNull;

    final canMessage = widget.place.creatorUid != null &&
        currentUser != null &&
        widget.place.creatorUid != currentUser.uid;

    return Material(
      color: cs.surfaceContainerLow,
      borderRadius: WanderlyRadius.large,
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: WanderlyRadius.large,
        child: Padding(
          padding: const EdgeInsets.all(WanderlySpacing.md),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: WanderlyRadius.medium,
                ),
                child: Icon(
                  Icons.place_rounded,
                  color: cs.onPrimaryContainer,
                  size: 22,
                ),
              ),
              const SizedBox(width: WanderlySpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.place.name,
                      style: tt.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: WanderlySpacing.xs),
                    Row(
                      children: [
                        // Category badge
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
                            widget.place.category,
                            style: tt.labelSmall?.copyWith(
                              color: cs.onSecondaryContainer,
                            ),
                          ),
                        ),
                        const SizedBox(width: WanderlySpacing.sm),
                        // Rating
                        Icon(Icons.star_rounded,
                            size: 12, color: cs.primary),
                        const SizedBox(width: 2),
                        Text(
                          widget.place.rating.toStringAsFixed(1),
                          style: tt.labelSmall,
                        ),
                        // Distance (only when location is available)
                        if (widget.distance != null) ...[
                          const SizedBox(width: WanderlySpacing.sm),
                          Icon(Icons.near_me_rounded,
                              size: 12, color: cs.onSurfaceVariant),
                          const SizedBox(width: 2),
                          Text(
                            _formatDistance(widget.distance!),
                            style: tt.labelSmall
                                ?.copyWith(color: cs.onSurfaceVariant),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              // Message icon — only shown when there is a different owner to chat with
              if (canMessage)
                _startingChat
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: cs.primary,
                        ),
                      )
                    : IconButton(
                        icon: Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 20,
                          color: cs.primary,
                        ),
                        tooltip: 'Message owner',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: _startChat,
                      )
              else
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: cs.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
