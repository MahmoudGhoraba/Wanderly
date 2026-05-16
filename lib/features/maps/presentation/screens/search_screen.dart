import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:wanderly/core/services/location_service.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/features/home/presentation/providers/shell_providers.dart';
import 'package:wanderly/features/chat/data/chat_repository.dart';
import 'package:wanderly/features/chat/presentation/screens/conversation_screen.dart';
import 'package:wanderly/features/maps/data/place_repository.dart';
import 'package:wanderly/features/maps/presentation/providers/category_filter_provider.dart';
import 'package:wanderly/features/maps/presentation/providers/map_interaction_provider.dart';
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

  /// Sorts [places] by distance from [position], falling back to alphabetical.
  List<PlaceModel> _sortByNearest(List<PlaceModel> places, Position? position) {
    final sorted = [...places];
    if (position != null) {
      sorted.sort((a, b) {
        final da = Geolocator.distanceBetween(
            position.latitude, position.longitude, a.lat, a.lng);
        final db = Geolocator.distanceBetween(
            position.latitude, position.longitude, b.lat, b.lng);
        return da.compareTo(db);
      });
    } else {
      sorted.sort((a, b) => a.name.compareTo(b.name));
    }
    return sorted;
  }

  double? _distanceTo(PlaceModel place, Position? position) {
    if (position == null) return null;
    return Geolocator.distanceBetween(
        position.latitude, position.longitude, place.lat, place.lng);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final placesAsync = ref.watch(placesProvider);
    final query = ref.watch(searchQueryProvider);
    final selectedCategory = ref.watch(categoryFilterProvider);
    final position = ref.watch(userLocationProvider).valueOrNull;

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
            // ── Title ──────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                WanderlySpacing.lg,
                WanderlySpacing.lg,
                WanderlySpacing.lg,
                WanderlySpacing.xs,
              ),
              child: Text('Search', style: tt.headlineSmall),
            ),

            // ── Name search bar ────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: WanderlySpacing.lg,
                vertical: WanderlySpacing.sm,
              ),
              child: TextField(
                controller: _controller,
                textInputAction: TextInputAction.search,
                onChanged: _onTextChanged,
                onSubmitted: (_) {
                  placesAsync.whenData((places) {
                    final sorted = _sortByNearest(places, position);
                    if (sorted.length == 1) _selectPlace(sorted.first);
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search by name…',
                  prefixIcon: const Icon(Icons.search_rounded),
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

            // ── Category filter chips ──────────────────────────────────
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: WanderlySpacing.lg,
                vertical: WanderlySpacing.xs,
              ),
              child: Row(
                children: [
                  for (final cat in kCategories)
                    Padding(
                      padding: const EdgeInsets.only(right: WanderlySpacing.sm),
                      child: _FilterChip(
                        label: cat,
                        selected: cat == selectedCategory,
                        onTap: () =>
                            ref.read(categoryFilterProvider.notifier).set(cat),
                      ),
                    ),
                ],
              ),
            ),

            // ── Sort label ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                WanderlySpacing.lg,
                WanderlySpacing.md,
                WanderlySpacing.lg,
                WanderlySpacing.xs,
              ),
              child: Row(
                children: [
                  Icon(
                    position != null
                        ? Icons.near_me_rounded
                        : Icons.sort_by_alpha_rounded,
                    size: 13,
                    color: cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: WanderlySpacing.xs),
                  Text(
                    position != null ? 'Nearest first' : 'Alphabetical',
                    style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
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
                  final places = _sortByNearest(rawPlaces, position);

                  if (places.isEmpty) {
                    return WanderlyEmptyState(
                      icon: Icons.search_off_rounded,
                      title: query.isNotEmpty
                          ? 'No results for "$query"'
                          : 'No places in this category',
                      subtitle: query.isNotEmpty
                          ? 'Try a different name or category.'
                          : 'Switch to "All" or add a new place.',
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      WanderlySpacing.lg,
                      WanderlySpacing.xs,
                      WanderlySpacing.lg,
                      WanderlySpacing.lg,
                    ),
                    itemCount: places.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: WanderlySpacing.xs),
                    itemBuilder: (_, i) => _ResultTile(
                      place: places[i],
                      distance: _distanceTo(places[i], position),
                      onTap: () => _selectPlace(places[i]),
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
