import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/features/chat/data/chat_repository.dart';
import 'package:wanderly/features/chat/presentation/screens/conversation_screen.dart';
import 'package:wanderly/features/maps/presentation/screens/add_place_screen.dart';
import 'package:wanderly/features/profile/presentation/providers/user_provider.dart';
import 'package:wanderly/features/reviews/presentation/providers/review_provider.dart';
import 'package:wanderly/shared/models/place_model.dart';
import 'package:wanderly/shared/models/review_model.dart';
import 'package:wanderly/shared/models/user_model.dart';
import 'package:wanderly/shared/widgets/wanderly_button.dart';

class PlaceDetailsSheet extends ConsumerStatefulWidget {
  const PlaceDetailsSheet({super.key, required this.place});

  final PlaceModel place;

  @override
  ConsumerState<PlaceDetailsSheet> createState() => _PlaceDetailsSheetState();
}

class _PlaceDetailsSheetState extends ConsumerState<PlaceDetailsSheet> {
  final _commentController = TextEditingController();
  int _selectedStars = 0;
  bool _isSubmitting = false;
  bool _isStartingChat = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _launchDirections() async {
    final lat = widget.place.lat;
    final lng = widget.place.lng;
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _startChat(UserModel currentUser) async {
    final creatorUid = widget.place.creatorUid;
    if (creatorUid == null) return;
    setState(() => _isStartingChat = true);
    try {
      final chatId = await ref.read(chatRepositoryProvider).getOrCreateChat(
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
      if (mounted) setState(() => _isStartingChat = false);
    }
  }

  Future<void> _submitReview(UserModel user) async {
    final comment = _commentController.text.trim();
    if (_selectedStars == 0 || comment.isEmpty) return;

    setState(() => _isSubmitting = true);
    try {
      await ref.read(addReviewNotifierProvider.notifier).submit(
            widget.place.id,
            ReviewModel(
              id: '',
              userId: user.uid,
              userName: user.displayName ?? user.email.split('@').first,
              userPhotoUrl: user.photoUrl,
              rating: _selectedStars.toDouble(),
              comment: comment,
              createdAt: DateTime.now(),
            ),
          );
      if (mounted) {
        _commentController.clear();
        setState(() => _selectedStars = 0);
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final userAsync = ref.watch(currentUserProvider);
    final user = userAsync.valueOrNull;
    final isFavorited = user?.favoriteIds.contains(widget.place.id) ?? false;
    final reviewsAsync = ref.watch(reviewsProvider(widget.place.id));
    final isOwner = user != null && widget.place.creatorUid == user.uid;

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Drag handle ─────────────────────────────────────────────
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: WanderlySpacing.md),
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: cs.outlineVariant.withAlpha(100),
                    borderRadius: WanderlyRadius.pill,
                  ),
                ),
              ),
            ),

            // ── Place image ──────────────────────────────────────────────
            if (widget.place.imageUrl != null &&
                widget.place.imageUrl!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  WanderlySpacing.lg,
                  0,
                  WanderlySpacing.lg,
                  WanderlySpacing.md,
                ),
                child: ClipRRect(
                  borderRadius: WanderlyRadius.large,
                  child: Image.network(
                    widget.place.imageUrl!,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return Container(
                        height: 180,
                        color: cs.surfaceContainerHigh,
                        child: const Center(child: CircularProgressIndicator()),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 180,
                      color: cs.surfaceContainerHigh,
                      child: Icon(
                        Icons.broken_image_rounded,
                        size: 40,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),

            // ── Place info ───────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                WanderlySpacing.lg,
                0,
                WanderlySpacing.lg,
                WanderlySpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: WanderlySpacing.sm,
                      vertical: WanderlySpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: cs.secondaryContainer,
                      borderRadius: WanderlyRadius.extraSmall,
                    ),
                    child: Text(
                      widget.place.category,
                      style: tt.labelSmall
                          ?.copyWith(color: cs.onSecondaryContainer),
                    ),
                  ),
                  const SizedBox(height: WanderlySpacing.sm),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(widget.place.name,
                            style: tt.headlineSmall),
                      ),
                      IconButton(
                        icon: Icon(
                          isFavorited
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: isFavorited
                              ? Colors.red
                              : cs.onSurfaceVariant,
                        ),
                        onPressed: () => ref
                            .read(favoritesNotifierProvider.notifier)
                            .toggle(widget.place.id,
                                currentlyFavorited: isFavorited),
                      ),
                    ],
                  ),
                  const SizedBox(height: WanderlySpacing.xs),
                  Row(
                    children: [
                      Icon(Icons.star_rounded, size: 18, color: cs.primary),
                      const SizedBox(width: WanderlySpacing.xs),
                      Text(
                        widget.place.rating.toStringAsFixed(1),
                        style: tt.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      if (widget.place.budgetRange.isNotEmpty) ...[
                        const SizedBox(width: WanderlySpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: WanderlySpacing.xs,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHigh,
                            borderRadius: WanderlyRadius.extraSmall,
                          ),
                          child: Text(
                            widget.place.budgetRange,
                            style: tt.labelSmall
                                ?.copyWith(color: cs.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (widget.place.description.isNotEmpty) ...[
                    const SizedBox(height: WanderlySpacing.sm),
                    Text(
                      widget.place.description,
                      style: tt.bodyMedium
                          ?.copyWith(color: cs.onSurfaceVariant),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: WanderlySpacing.lg),
                  WanderlyButton(
                    label: 'Get Directions',
                    onPressed: _launchDirections,
                    width: double.infinity,
                    leadingIcon:
                        const Icon(Icons.directions_rounded, size: 18),
                  ),
                  if (isOwner) ...[
                    const SizedBox(height: WanderlySpacing.sm),
                    WanderlyButton(
                      label: 'Edit Place',
                      variant: WanderlyButtonVariant.secondary,
                      width: double.infinity,
                      leadingIcon:
                          const Icon(Icons.edit_rounded, size: 18),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => AddPlaceScreen(place: widget.place),
                        ),
                      ),
                    ),
                  ],
                  if (widget.place.creatorUid != null &&
                      user != null &&
                      widget.place.creatorUid != user.uid) ...[
                    const SizedBox(height: WanderlySpacing.sm),
                    WanderlyButton(
                      label: 'Message Owner',
                      variant: WanderlyButtonVariant.secondary,
                      isLoading: _isStartingChat,
                      width: double.infinity,
                      leadingIcon: const Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 18),
                      onPressed: () => _startChat(user),
                    ),
                  ],
                ],
              ),
            ),

              if (widget.place.tips.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    WanderlySpacing.lg,
                    0,
                    WanderlySpacing.lg,
                    WanderlySpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Local Tips', style: tt.titleMedium),
                      const SizedBox(height: WanderlySpacing.sm),
                      for (final tip in widget.place.tips)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: WanderlySpacing.xs,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.check_circle_rounded,
                                  size: 16, color: cs.primary),
                              const SizedBox(width: WanderlySpacing.sm),
                              Expanded(
                                child: Text(
                                  tip,
                                  style: tt.bodyMedium
                                      ?.copyWith(color: cs.onSurfaceVariant),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),

            // ── Reviews ──────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                WanderlySpacing.lg,
                0,
                WanderlySpacing.lg,
                WanderlySpacing.xxl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Divider(
                    color: cs.outlineVariant.withAlpha(38),
                    height: 1,
                  ),
                  const SizedBox(height: WanderlySpacing.lg),
                  Text('Reviews', style: tt.titleMedium),
                  const SizedBox(height: WanderlySpacing.md),

                  // ── Add review form ────────────────────────────────────
                  _StarSelector(
                    value: _selectedStars,
                    onChanged: (v) => setState(() => _selectedStars = v),
                  ),
                  const SizedBox(height: WanderlySpacing.sm),
                  TextFormField(
                    controller: _commentController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Share your experience…',
                    ),
                  ),
                  const SizedBox(height: WanderlySpacing.md),
                  WanderlyButton(
                    label: 'Submit Review',
                    isLoading: _isSubmitting,
                    width: double.infinity,
                    onPressed: user == null
                        ? null
                        : () => _submitReview(user),
                  ),

                  const SizedBox(height: WanderlySpacing.xl),

                  // ── Review list ────────────────────────────────────────
                  reviewsAsync.when(
                    loading: () => const Center(
                      child: Padding(
                        padding: EdgeInsets.all(WanderlySpacing.lg),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    error: (_, __) => const SizedBox.shrink(),
                    data: (reviews) => reviews.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: WanderlySpacing.lg),
                              child: Text(
                                'Be the first to review this place!',
                                style: tt.bodyMedium
                                    ?.copyWith(color: cs.onSurfaceVariant),
                              ),
                            ),
                          )
                        : Column(
                            children: [
                              for (final review in reviews)
                                _ReviewTile(review: review),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Star selector ────────────────────────────────────────────────────────────

class _StarSelector extends StatelessWidget {
  const _StarSelector({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (int i = 1; i <= 5; i++)
          GestureDetector(
            onTap: () => onChanged(i),
            child: Padding(
              padding: const EdgeInsets.only(right: WanderlySpacing.xs),
              child: Icon(
                i <= value ? Icons.star_rounded : Icons.star_border_rounded,
                color: i <= value ? cs.primary : cs.onSurfaceVariant,
                size: 32,
              ),
            ),
          ),
      ],
    );
  }
}

// ─── Single review tile ───────────────────────────────────────────────────────

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final ReviewModel review;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: WanderlySpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundImage: review.userPhotoUrl != null
                ? NetworkImage(review.userPhotoUrl!)
                : null,
            backgroundColor: cs.primaryContainer,
            child: review.userPhotoUrl == null
                ? Text(
                    review.userName.isNotEmpty
                        ? review.userName[0].toUpperCase()
                        : '?',
                    style: tt.labelMedium
                        ?.copyWith(color: cs.onPrimaryContainer),
                  )
                : null,
          ),
          const SizedBox(width: WanderlySpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(review.userName, style: tt.labelLarge),
                    ),
                    for (int i = 1; i <= 5; i++)
                      Icon(
                        i <= review.rating
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        size: 14,
                        color: i <= review.rating
                            ? cs.primary
                            : cs.outlineVariant,
                      ),
                  ],
                ),
                const SizedBox(height: WanderlySpacing.xs),
                Text(
                  review.comment,
                  style:
                      tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
