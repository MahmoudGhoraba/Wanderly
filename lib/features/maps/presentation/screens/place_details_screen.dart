import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wanderly/core/l10n/l10n.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/core/services/location_service.dart';
import 'package:wanderly/features/chat/data/chat_repository.dart';
import 'package:wanderly/features/chat/presentation/screens/conversation_screen.dart';
import 'package:wanderly/features/notifications/presentation/providers/place_reminder_provider.dart';
import 'package:wanderly/features/maps/presentation/widgets/place_details_sheet.dart';
import 'package:wanderly/features/profile/presentation/providers/user_provider.dart';
import 'package:wanderly/features/reviews/presentation/providers/review_provider.dart';
import 'package:wanderly/shared/models/place_model.dart';
import 'package:wanderly/shared/models/place_reminder.dart';
import 'package:wanderly/shared/models/review_model.dart';
import 'package:wanderly/shared/models/user_model.dart';
import 'package:wanderly/shared/widgets/translated_text.dart';
import 'package:wanderly/features/maps/presentation/providers/map_interaction_provider.dart';
import 'package:wanderly/features/home/presentation/providers/shell_providers.dart';

class PlaceDetailsScreen extends ConsumerStatefulWidget {
  const PlaceDetailsScreen({super.key, required this.place});

  final PlaceModel place;

  @override
  ConsumerState<PlaceDetailsScreen> createState() => _PlaceDetailsScreenState();
}

class _PlaceDetailsScreenState extends ConsumerState<PlaceDetailsScreen> {
  bool _isStartingChat = false;

  Future<void> _startChat(UserModel currentUser) async {
    final creatorUid = widget.place.creatorUid;
    if (creatorUid == null) return;
    setState(() => _isStartingChat = true);
    try {
      final chatId = await ref.read(chatRepositoryProvider).getOrCreateChat(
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
      if (mounted) setState(() => _isStartingChat = false);
    }
  }

  PlaceReminder? _findReminder(List<PlaceReminder> reminders) {
    for (final reminder in reminders) {
      if (reminder.placeId == widget.place.id) return reminder;
    }
    return null;
  }

  void _openReminderSheet({
    required PlaceModel place,
    required String userId,
    PlaceReminder? reminder,
  }) {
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
      builder: (_) => PlaceReminderSheet(
        place: place,
        userId: userId,
        reminder: reminder,
      ),
    );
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

  void _sharePlace() {
    final l10n = context.l10n;
    Share.share(
      l10n.sharePlace(widget.place.name, widget.place.description),
    );
  }

  void _showAddReviewSheet(UserModel currentUser) {
    double selectedRating = 5.0;
    final commentController = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(WanderlyRadius.xl)),
      ),
      builder: (context) {
        final cs = Theme.of(context).colorScheme;
        final tt = Theme.of(context).textTheme;
        final l10n = context.l10n;

        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                left: WanderlySpacing.lg,
                right: WanderlySpacing.lg,
                bottom: MediaQuery.of(context).viewInsets.bottom + WanderlySpacing.xl,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.writeReview,
                    style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: WanderlySpacing.sm),
                  Text(
                    l10n.shareExperienceWithCommunity,
                    style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: WanderlySpacing.lg),

                  // Rating Star Selector
                  Center(
                    child: Column(
                      children: [
                        Text(
                          selectedRating.toStringAsFixed(1),
                          style: tt.displaySmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: Colors.amber[700],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(5, (index) {
                            final starRating = index + 1.0;
                            final isSelected = starRating <= selectedRating;
                            return GestureDetector(
                              onTap: () => setState(() => selectedRating = starRating),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                                child: Icon(
                                  isSelected ? Icons.star_rounded : Icons.star_border_rounded,
                                  size: 40,
                                  color: Colors.amber[700],
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: WanderlySpacing.lg),

                  // Comment TextField
                  TextField(
                    controller: commentController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: l10n.reviewHint,
                      hintStyle: TextStyle(color: cs.onSurfaceVariant.withOpacity(0.5)),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: WanderlySpacing.xl),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: () async {
                        Navigator.of(context).pop(); // dismiss sheet
                        final review = ReviewModel(
                          id: '',
                          userId: currentUser.uid,
                          userName: currentUser.displayName ?? 'Wanderer',
                          userPhotoUrl: currentUser.photoUrl,
                          rating: selectedRating,
                          comment: commentController.text.trim(),
                          createdAt: DateTime.now(),
                        );
                        await ref.read(addReviewNotifierProvider.notifier).submit(
                              widget.place.id,
                              review,
                            );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF00C853), // Premium green
                        shape: RoundedRectangleBorder(
                          borderRadius: WanderlyRadius.large,
                        ),
                      ),
                      child: Text(
                        l10n.submitReview,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showEditReviewSheet(UserModel currentUser, ReviewModel review) {
    double selectedRating = review.rating;
    final commentController = TextEditingController(text: review.comment);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(WanderlyRadius.xl)),
      ),
      builder: (context) {
        final cs = Theme.of(context).colorScheme;
        final tt = Theme.of(context).textTheme;
        final l10n = context.l10n;

        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                left: WanderlySpacing.lg,
                right: WanderlySpacing.lg,
                bottom: MediaQuery.of(context).viewInsets.bottom + WanderlySpacing.xl,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.editingYourReview,
                    style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: WanderlySpacing.sm),
                  Text(
                    l10n.shareExperienceWithCommunity,
                    style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: WanderlySpacing.lg),

                  // Rating Star Selector
                  Center(
                    child: Column(
                      children: [
                        Text(
                          selectedRating.toStringAsFixed(1),
                          style: tt.displaySmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: Colors.amber[700],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(5, (index) {
                            final starRating = index + 1.0;
                            final isSelected = starRating <= selectedRating;
                            return GestureDetector(
                              onTap: () => setState(() => selectedRating = starRating),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                                child: Icon(
                                  isSelected ? Icons.star_rounded : Icons.star_border_rounded,
                                  size: 40,
                                  color: Colors.amber[700],
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: WanderlySpacing.lg),

                  // Comment TextField
                  TextField(
                    controller: commentController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: l10n.reviewHint,
                      hintStyle: TextStyle(color: cs.onSurfaceVariant.withOpacity(0.5)),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: WanderlySpacing.xl),

                  // Update Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: () async {
                        Navigator.of(context).pop();
                        await ref.read(addReviewNotifierProvider.notifier).updateReview(
                              widget.place.id,
                              review.id,
                              rating: selectedRating,
                              comment: commentController.text.trim(),
                            );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF00C853),
                        shape: RoundedRectangleBorder(
                          borderRadius: WanderlyRadius.large,
                        ),
                      ),
                      child: Text(
                        l10n.updateReview,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final place = widget.place;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final targetLanguage = Localizations.localeOf(context).languageCode;

    final userAsync = ref.watch(currentUserProvider);
    final user = userAsync.valueOrNull;
    final isFavorited = user?.favoriteIds.contains(place.id) ?? false;
    final reviewsAsync = ref.watch(reviewsProvider(place.id));
    final position = ref.watch(userLocationProvider).valueOrNull;
    final remindersAsync = ref.watch(userRemindersProvider);
    final existingReminder = _findReminder(
      remindersAsync.valueOrNull ?? const <PlaceReminder>[],
    );

    // Calculate dynamic distance
    String distanceText = '';
    if (position != null) {
      final meters = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        place.lat,
        place.lng,
      );
      if (meters >= 1000) {
        distanceText = l10n.kmAway((meters / 1000).toStringAsFixed(1));
      } else {
        distanceText = l10n.mAway(meters.toStringAsFixed(0));
      }
    }

    return Scaffold(
      backgroundColor: cs.surface,
      body: Stack(
        children: [
          // ── Scrollable Content ──────────────────────────────────────────
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ── Slivers Header / Hero Image ─────────────────────────────
              SliverAppBar(
                expandedHeight: MediaQuery.of(context).size.height * 0.45,
                automaticallyImplyLeading: false,
                pinned: true,
                backgroundColor: cs.surface,
                elevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: 'place_image_${place.id}',
                        child: place.imageUrl != null && place.imageUrl!.isNotEmpty
                            ? Image.network(
                                place.imageUrl!,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      const Color(0xFF00C853).withOpacity(0.15),
                                      const Color(0xFF00C853).withOpacity(0.02),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.landscape_rounded,
                                        size: 80,
                                        color: const Color(0xFF00C853).withOpacity(0.6),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        l10n.wanderlySpot,
                                        style: tt.titleMedium?.copyWith(
                                          color: const Color(0xFF00C853).withOpacity(0.7),
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                      ),
                      // Smooth gradient overlay at the bottom of the image
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.black.withOpacity(0.4),
                                Colors.transparent,
                                Colors.transparent,
                                Colors.black.withOpacity(0.1),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Details Content ────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: WanderlySpacing.lg,
                    vertical: WanderlySpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category Pill (Premium soft green)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: WanderlySpacing.md,
                          vertical: WanderlySpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9), // Clean soft green
                          borderRadius: WanderlyRadius.pill,
                        ),
                        child: Text(
                          place.category,
                          style: tt.labelMedium?.copyWith(
                            color: const Color(0xFF00C853), // Premium dark green text
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: WanderlySpacing.md),

                      // Title
                      Text(
                        place.name,
                        style: tt.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: WanderlySpacing.sm),

                      // Rating + Distance Row
                      Row(
                        children: [
                          Icon(Icons.star_rounded, size: 20, color: Colors.amber[700]),
                          const SizedBox(width: 4),
                          reviewsAsync.maybeWhen(
                            data: (reviews) {
                              final double avg;
                              if (reviews.isEmpty) {
                                avg = place.rating;
                              } else {
                                final total = reviews.map((r) => r.rating).reduce((a, b) => a + b);
                                avg = total / reviews.length;
                              }
                              return Text(
                                '${avg.toStringAsFixed(1)} ★ (${l10n.reviewsCount(reviews.length.toString())})',
                                style: tt.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: cs.onSurface,
                                ),
                              );
                            },
                            orElse: () => Text(
                              '${place.rating.toStringAsFixed(1)} ★',
                              style: tt.bodyMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: cs.onSurface,
                              ),
                            ),
                          ),
                          if (distanceText.isNotEmpty) ...[
                            const SizedBox(width: WanderlySpacing.md),
                            Icon(Icons.location_on_rounded, size: 18, color: cs.onSurfaceVariant),
                            const SizedBox(width: 4),
                            Text(
                              distanceText,
                              style: tt.bodyMedium?.copyWith(
                                color: cs.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: WanderlySpacing.xl),

                      // About Section
                      Text(
                        l10n.about,
                        style: tt.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: WanderlySpacing.sm),
                      if (place.description.isNotEmpty)
                        TranslatedText(
                          text: place.description,
                          targetLanguage: targetLanguage,
                          style: tt.bodyLarge?.copyWith(
                            color: cs.onSurfaceVariant,
                            height: 1.5,
                          ),
                        )
                      else
                        Text(
                          l10n.defaultPlaceDescription,
                          style: tt.bodyLarge?.copyWith(
                            color: cs.onSurfaceVariant,
                            height: 1.5,
                          ),
                        ),
                      const SizedBox(height: WanderlySpacing.xl),

                      // ── Interactive Actions (Chat & Reminders) ──────────────────────
                      if (user != null) ...[
                        Row(
                          children: [
                            // Proximity Reminder Button
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: isFavorited
                                    ? () => _openReminderSheet(
                                          place: place,
                                          userId: user.uid,
                                          reminder: existingReminder,
                                        )
                                    : null,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: isFavorited ? const Color(0xFF00C853) : cs.onSurfaceVariant.withOpacity(0.5),
                                  side: BorderSide(
                                    color: isFavorited ? const Color(0xFF00C853) : cs.outlineVariant.withOpacity(0.5),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: WanderlyRadius.large,
                                  ),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                ),
                                icon: Icon(
                                  existingReminder == null ? Icons.notifications_none_rounded : Icons.notifications_active_rounded,
                                  size: 18,
                                  color: isFavorited ? const Color(0xFF00C853) : cs.onSurfaceVariant.withOpacity(0.4),
                                ),
                                label: Text(
                                  existingReminder == null
                                      ? l10n.addReminder
                                      : l10n.editReminder,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isFavorited ? const Color(0xFF00C853) : cs.onSurfaceVariant.withOpacity(0.5),
                                  ),
                                ),
                              ),
                            ),
                            if (place.creatorUid != user.uid) ...[
                              const SizedBox(width: WanderlySpacing.sm),
                              // Message Owner (Chat) Button
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _isStartingChat ? null : () => _startChat(user),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF00C853),
                                    side: const BorderSide(color: Color(0xFF00C853)),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: WanderlyRadius.large,
                                    ),
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                  ),
                                  icon: _isStartingChat
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00C853)),
                                          ),
                                        )
                                      : const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                                  label: Text(
                                    l10n.chat,
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (!isFavorited) ...[
                          const SizedBox(height: 6),
                          Center(
                            child: Text(
                              l10n.saveToEnableReminders,
                              style: tt.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant.withOpacity(0.6),
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: WanderlySpacing.xl),
                      ],

                      // Local Tips Section
                      if (place.tips.isNotEmpty) ...[
                        Text(
                          l10n.localTips,
                          style: tt.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: cs.onSurface,
                          ),
                        ),
                        const SizedBox(height: WanderlySpacing.md),
                        ...place.tips.map((tip) => Padding(
                              padding: const EdgeInsets.only(bottom: WanderlySpacing.sm),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(WanderlySpacing.md),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F8E9), // Ultra-soft light green
                                  borderRadius: WanderlyRadius.medium,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Padding(
                                      padding: EdgeInsets.only(top: 4.0),
                                      child: Icon(
                                        Icons.circle,
                                        size: 8,
                                        color: Color(0xFF00C853), // Bold green dot
                                      ),
                                    ),
                                    const SizedBox(width: WanderlySpacing.md),
                                    Expanded(
                                      child: Text(
                                        tip,
                                        style: tt.bodyMedium?.copyWith(
                                          color: cs.onSurface,
                                          fontWeight: FontWeight.w500,
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )),
                        const SizedBox(height: WanderlySpacing.xl),
                      ],

                      // ── Community Reviews Section ──────────────────────────────────
                      reviewsAsync.when(
                        data: (reviewsList) {
                          final alreadyReviewed = user != null && reviewsList.any((r) => r.userId == user.uid);
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    l10n.communityReviews,
                                    style: tt.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                  if (user != null && !alreadyReviewed)
                                    TextButton.icon(
                                      onPressed: () => _showAddReviewSheet(user),
                                      icon: const Icon(Icons.rate_review_rounded, size: 18, color: Color(0xFF00C853)),
                                      label: Text(
                                        l10n.writeReview,
                                        style: const TextStyle(
                                          color: Color(0xFF00C853),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: WanderlySpacing.md),
                              if (reviewsList.isEmpty)
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(WanderlySpacing.xl),
                                  decoration: BoxDecoration(
                                    color: cs.surfaceContainerLow,
                                    borderRadius: WanderlyRadius.medium,
                                    border: Border.all(color: cs.outlineVariant.withOpacity(0.4)),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(Icons.star_border_rounded, size: 36, color: cs.onSurfaceVariant.withOpacity(0.5)),
                                      const SizedBox(height: WanderlySpacing.xs),
                                      Text(
                                        l10n.noReviewsYet,
                                        style: tt.titleMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        l10n.beFirstToReview,
                                        style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant.withOpacity(0.8)),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                )
                              else
                                ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: reviewsList.length,
                                  separatorBuilder: (_, __) => const SizedBox(height: WanderlySpacing.sm),
                                  itemBuilder: (context, index) {
                                    final r = reviewsList[index];
                                    final isMyReview = user?.uid == r.userId;
                                    return Container(
                                      padding: const EdgeInsets.all(WanderlySpacing.md),
                                      decoration: BoxDecoration(
                                        color: cs.surfaceContainerLow,
                                        borderRadius: WanderlyRadius.medium,
                                        border: Border.all(color: cs.outlineVariant.withOpacity(0.3)),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              CircleAvatar(
                                                radius: 18,
                                                backgroundImage: r.userPhotoUrl != null && r.userPhotoUrl!.isNotEmpty
                                                    ? NetworkImage(r.userPhotoUrl!)
                                                    : null,
                                                child: r.userPhotoUrl == null || r.userPhotoUrl!.isEmpty
                                                    ? const Icon(Icons.person_rounded, size: 18)
                                                    : null,
                                              ),
                                              const SizedBox(width: WanderlySpacing.sm),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    // Superuser Badge inline check
                                                    Consumer(
                                                      builder: (context, ref, child) {
                                                        final userDetailsAsync = ref.watch(fetchUserProvider(r.userId));
                                                        return userDetailsAsync.maybeWhen(
                                                          data: (u) {
                                                            if (u != null && u.isSuperUser) {
                                                              return Row(
                                                                mainAxisSize: MainAxisSize.min,
                                                                children: [
                                                                  Flexible(
                                                                    child: Text(
                                                                      r.userName,
                                                                      style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                                                                      maxLines: 1,
                                                                      overflow: TextOverflow.ellipsis,
                                                                    ),
                                                                  ),
                                                                  const SizedBox(width: WanderlySpacing.xs),
                                                                  Container(
                                                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                                    decoration: BoxDecoration(
                                                                      color: const Color(0xFFFFD700).withOpacity(0.15),
                                                                      borderRadius: BorderRadius.circular(4),
                                                                      border: Border.all(color: const Color(0xFFFFD700), width: 1),
                                                                    ),
                                                                    child: Row(
                                                                      mainAxisSize: MainAxisSize.min,
                                                                      children: [
                                                                        const Icon(Icons.star_rounded, size: 10, color: Color(0xFFD4AF37)),
                                                                        const SizedBox(width: 2),
                                                                        Text(
                                                                          u.superTier.isNotEmpty ? u.superTier : l10n.superUser,
                                                                          style: const TextStyle(
                                                                            fontSize: 8,
                                                                            fontWeight: FontWeight.bold,
                                                                            color: Color(0xFFD4AF37),
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ],
                                                              );
                                                            }
                                                            return Text(
                                                              r.userName,
                                                              style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                                                              maxLines: 1,
                                                              overflow: TextOverflow.ellipsis,
                                                            );
                                                          },
                                                          orElse: () => Text(
                                                            r.userName,
                                                            style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                                                            maxLines: 1,
                                                            overflow: TextOverflow.ellipsis,
                                                          ),
                                                        );
                                                      },
                                                    ),
                                                    Text(
                                                      '${r.createdAt.day}/${r.createdAt.month}/${r.createdAt.year}',
                                                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Row(
                                                children: List.generate(5, (starIdx) {
                                                  return Icon(
                                                    starIdx < r.rating.floor()
                                                        ? Icons.star_rounded
                                                        : Icons.star_border_rounded,
                                                    size: 16,
                                                    color: Colors.amber[700],
                                                  );
                                                }),
                                              ),
                                              if (isMyReview) ...[
                                                const SizedBox(width: WanderlySpacing.xs),
                                                IconButton(
                                                  icon: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF00C853)),
                                                  onPressed: user == null
                                                      ? null
                                                      : () => _showEditReviewSheet(user, r),
                                                ),
                                                IconButton(
                                                  icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Colors.red),
                                                  onPressed: () {
                                                    ref.read(addReviewNotifierProvider.notifier).remove(place.id, r.id);
                                                  },
                                                ),
                                              ],
                                            ],
                                          ),
                                          if (r.comment.isNotEmpty) ...[
                                            const SizedBox(height: WanderlySpacing.xs),
                                            TranslatedText(
                                              text: r.comment,
                                              targetLanguage: targetLanguage,
                                              style: tt.bodyMedium?.copyWith(color: cs.onSurface),
                                            ),
                                          ],
                                        ],
                                      ),
                                    );
                                  },
                                ),
                            ],
                          );
                        },
                        loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF00C853))),
                        error: (err, _) => Text(l10n.errorLoadingReviews(err.toString())),
                      ),
                      SizedBox(
                        height: 56 + (WanderlySpacing.lg * 2) + MediaQuery.of(context).padding.bottom,
                      ), // Space for bottom button bar + safe area
                    ],
                  ),
                ),
              ),
            ],
          ),

          // ── Premium Floating Top Header Bar ──────────────────────────────
          Positioned(
            top: MediaQuery.of(context).padding.top + WanderlySpacing.sm,
            left: WanderlySpacing.lg,
            right: WanderlySpacing.lg,
            child: Row(
              children: [
                // Back Button
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
                const Spacer(),
                // Favorite (Star) Button
                GestureDetector(
                  onTap: () {
                    ref.read(favoritesNotifierProvider.notifier).toggle(
                          place.id,
                          currentlyFavorited: isFavorited,
                        );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isFavorited ? Icons.star_rounded : Icons.star_border_rounded,
                      color: isFavorited ? const Color(0xFF00C853) : Colors.white,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(width: WanderlySpacing.sm),
                // Share Button
                GestureDetector(
                  onTap: _sharePlace,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.share_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Bottom Action Button Bar (Glassmorphic look) ───────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(WanderlySpacing.lg),
              decoration: BoxDecoration(
                color: cs.surface.withOpacity(0.9),
                border: Border(
                  top: BorderSide(
                    color: cs.outlineVariant.withOpacity(0.3),
                    width: 1,
                  ),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            ref.read(selectedPlaceProvider.notifier).state = widget.place;
                            ref.read(currentTabProvider.notifier).state = 0;
                            Navigator.of(context).popUntil((route) => route.isFirst);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF00C853),
                            side: const BorderSide(color: Color(0xFF00C853), width: 2),
                            shape: RoundedRectangleBorder(
                              borderRadius: WanderlyRadius.large,
                            ),
                          ),
                          icon: const Icon(Icons.map_rounded, size: 20),
                          label: const Text(
                            'Show in Map',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: WanderlySpacing.sm),
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: FilledButton.icon(
                          onPressed: _launchDirections,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF00C853), // Premium Green
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: WanderlyRadius.large,
                            ),
                            elevation: 4,
                          ),
                          icon: const Icon(Icons.directions_rounded, size: 20),
                          label: Text(
                            l10n.getDirections,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
