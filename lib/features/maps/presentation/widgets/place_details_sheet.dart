import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/features/chat/data/chat_repository.dart';
import 'package:wanderly/features/chat/presentation/screens/conversation_screen.dart';
import 'package:wanderly/features/maps/presentation/screens/add_place_screen.dart';
import 'package:wanderly/features/notifications/presentation/providers/place_reminder_provider.dart';
import 'package:wanderly/features/profile/presentation/providers/user_provider.dart';
import 'package:wanderly/features/reviews/presentation/providers/review_provider.dart';
import 'package:wanderly/shared/models/place_model.dart';
import 'package:wanderly/shared/models/place_reminder.dart';
import 'package:wanderly/shared/models/review_model.dart';
import 'package:wanderly/shared/models/user_model.dart';
import 'package:wanderly/shared/widgets/wanderly_button.dart';
import 'package:wanderly/shared/widgets/wanderly_input.dart';
import 'package:wanderly/shared/widgets/translated_text.dart';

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
  ReviewModel? _editingReview;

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

  Future<void> _submitReview(UserModel user) async {
    final comment = _commentController.text.trim();
    if (_selectedStars == 0 || comment.isEmpty) return;

    setState(() => _isSubmitting = true);
    try {
      final notifier = ref.read(addReviewNotifierProvider.notifier);
      final editingReview = _editingReview;
      if (editingReview != null) {
        await notifier.updateReview(
          widget.place.id,
          editingReview.id,
          rating: _selectedStars.toDouble(),
          comment: comment,
        );
      } else {
        await notifier.submit(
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
      }
      if (mounted) {
        _commentController.clear();
        setState(() {
          _selectedStars = 0;
          _editingReview = null;
        });
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _startEditReview(ReviewModel review) {
    setState(() {
      _editingReview = review;
      _selectedStars = review.rating.round();
      _commentController.text = review.comment;
      _commentController.selection = TextSelection.collapsed(
        offset: _commentController.text.length,
      );
    });
  }

  void _cancelEditReview() {
    _commentController.clear();
    setState(() {
      _editingReview = null;
      _selectedStars = 0;
    });
  }

  ReviewModel? _findUserReview(List<ReviewModel> reviews, String uid) {
    for (final review in reviews) {
      if (review.userId == uid) return review;
    }
    return null;
  }

  Future<void> _deleteReview(ReviewModel review) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete review?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete != true) return;

    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(addReviewNotifierProvider.notifier)
          .remove(widget.place.id, review.id);
      if (mounted && _editingReview?.id == review.id) {
        _cancelEditReview();
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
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
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(WanderlyRadius.xl),
        ),
      ),
      builder: (_) => _PlaceReminderSheet(
        place: place,
        userId: userId,
        reminder: reminder,
      ),
    );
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
    final currentUserId = user?.uid;
    final remindersAsync = ref.watch(userRemindersProvider);
    final existingReminder = _findReminder(
      remindersAsync.valueOrNull ?? const <PlaceReminder>[],
    );
    final targetLanguage = (user?.preferredLanguage.isNotEmpty == true)
        ? user!.preferredLanguage
        : Localizations.localeOf(context).languageCode;
    final existingReview = user == null
        ? null
        : reviewsAsync.maybeWhen(
            data: (reviews) => _findUserReview(reviews, user.uid),
            orElse: () => null,
          );
    final canCreateReview = existingReview == null || _editingReview != null;

    return SafeArea(
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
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
                    TranslatedText(
                      text: widget.place.description,
                      targetLanguage: targetLanguage,
                      style:
                          tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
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
                  if (user != null) ...[
                    const SizedBox(height: WanderlySpacing.sm),
                    WanderlyButton(
                      label: existingReminder == null
                          ? 'Add Reminder'
                          : 'Edit Reminder',
                      variant: WanderlyButtonVariant.secondary,
                      width: double.infinity,
                      onPressed: isFavorited
                          ? () => _openReminderSheet(
                                place: widget.place,
                                userId: user.uid,
                                reminder: existingReminder,
                              )
                          : null,
                    ),
                    if (!isFavorited) ...[
                      const SizedBox(height: WanderlySpacing.xs),
                      Text(
                        'Save this place to enable reminders.',
                        style: tt.bodySmall
                            ?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ],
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
                                child: TranslatedText(
                                  text: tip,
                                  targetLanguage: targetLanguage,
                                  style: tt.bodyMedium?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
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
                  if (user != null && existingReview != null &&
                      _editingReview == null) ...[
                    Text(
                      'You already reviewed this place. Use the menu on your review to edit.',
                      style: tt.bodySmall
                          ?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ] else ...[
                    if (_editingReview != null)
                      Padding(
                        padding:
                            const EdgeInsets.only(bottom: WanderlySpacing.sm),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Editing your review',
                                style: tt.labelLarge
                                    ?.copyWith(color: cs.primary),
                              ),
                            ),
                            WanderlyButton(
                              label: 'Cancel',
                              variant: WanderlyButtonVariant.ghost,
                              onPressed: _cancelEditReview,
                            ),
                          ],
                        ),
                      ),
                    _StarSelector(
                      value: _selectedStars,
                      onChanged: (v) => setState(() => _selectedStars = v),
                    ),
                    const SizedBox(height: WanderlySpacing.sm),
                    TextFormField(
                      controller: _commentController,
                      maxLines: 3,
                      scrollPadding: EdgeInsets.only(
                        bottom: MediaQuery.of(context).viewInsets.bottom +
                            WanderlySpacing.xl,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Share your experience…',
                      ),
                    ),
                    const SizedBox(height: WanderlySpacing.md),
                    WanderlyButton(
                      label: _editingReview == null
                          ? 'Submit Review'
                          : 'Update Review',
                      isLoading: _isSubmitting,
                      width: double.infinity,
                      onPressed: user == null || !canCreateReview
                          ? null
                          : () => _submitReview(user),
                    ),
                  ],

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
                                _ReviewTile(
                                  review: review,
                                  canModify: review.userId == currentUserId,
                                  targetLanguage: targetLanguage,
                                  onEdit: () => _startEditReview(review),
                                  onDelete: () => _deleteReview(review),
                                ),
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
  const _ReviewTile({
    required this.review,
    required this.canModify,
    required this.targetLanguage,
    required this.onEdit,
    required this.onDelete,
  });

  final ReviewModel review;
  final bool canModify;
  final String targetLanguage;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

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
                    if (canModify)
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'edit') {
                            onEdit();
                          } else if (value == 'delete') {
                            onDelete();
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Text('Edit'),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Text('Delete'),
                          ),
                        ],
                        icon: Icon(
                          Icons.more_vert_rounded,
                          color: cs.onSurfaceVariant,
                          size: 18,
                        ),
                      ),
                  ],
                ),
                Row(
                  children: [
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
                TranslatedText(
                  text: review.comment,
                  targetLanguage: targetLanguage,
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Place reminder sheet ───────────────────────────────────────────────────

class _PlaceReminderSheet extends ConsumerStatefulWidget {
  const _PlaceReminderSheet({
    required this.place,
    required this.userId,
    this.reminder,
  });

  final PlaceModel place;
  final String userId;
  final PlaceReminder? reminder;

  @override
  ConsumerState<_PlaceReminderSheet> createState() =>
      _PlaceReminderSheetState();
}

class _PlaceReminderSheetState extends ConsumerState<_PlaceReminderSheet> {
  late ReminderTrigger _trigger;
  late double _radiusMeters;
  late bool _enabled;
  late TextEditingController _noteController;
  late Set<int> _activeDays;
  bool _isSaving = false;

  static const _dayLabels = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  void initState() {
    super.initState();
    final reminder = widget.reminder;
    _trigger = reminder?.trigger ?? ReminderTrigger.enter;
    _radiusMeters = reminder?.radiusMeters ?? 250;
    _enabled = reminder?.isActive ?? true;
    _noteController = TextEditingController(text: reminder?.message ?? '');
    _activeDays = reminder?.activeDays.toSet() ??
      {1, 2, 3, 4, 5, 6, 7};
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      final repo = ref.read(placeReminderRepositoryProvider);
      final message = _noteController.text.trim();
      final activeDays = _activeDays.toList()..sort();
      final reminder = widget.reminder;
      if (reminder == null) {
        await repo.addReminder(
          widget.userId,
          PlaceReminder(
            id: '',
            userId: widget.userId,
            placeId: widget.place.id,
            placeName: widget.place.name,
            lat: widget.place.lat,
            lng: widget.place.lng,
            radiusMeters: _radiusMeters,
            trigger: _trigger,
            message: message,
            isActive: _enabled,
            activeDays: activeDays,
            createdAt: DateTime.now(),
          ),
        );
      } else {
        await repo.updateReminder(
          widget.userId,
          reminder.id,
          trigger: _trigger,
          radiusMeters: _radiusMeters,
          note: message,
          enabled: _enabled,
          activeDays: activeDays,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _delete() async {
    final reminder = widget.reminder;
    if (reminder == null) return;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete reminder?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete != true) return;

    setState(() => _isSaving = true);
    try {
      await ref
          .read(placeReminderRepositoryProvider)
          .deleteReminder(widget.userId, reminder.id);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.only(
          left: WanderlySpacing.lg,
          right: WanderlySpacing.lg,
          top: WanderlySpacing.lg,
          bottom: MediaQuery.of(context).viewInsets.bottom +
              WanderlySpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Place Reminder', style: tt.titleLarge),
            const SizedBox(height: WanderlySpacing.sm),
            Text(
              widget.place.name,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: WanderlySpacing.lg),
            DropdownButtonFormField<ReminderTrigger>(
              value: _trigger,
              items: [
                for (final trigger in ReminderTrigger.values)
                  DropdownMenuItem(
                    value: trigger,
                    child: Text(trigger.label),
                  ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _trigger = value);
              },
              decoration: const InputDecoration(labelText: 'Trigger'),
            ),
            const SizedBox(height: WanderlySpacing.md),
            Text(
              'Radius: ${_radiusMeters.toStringAsFixed(0)} m',
              style: tt.labelLarge,
            ),
            Slider(
              value: _radiusMeters,
              min: 100,
              max: 2000,
              divisions: 19,
              label: '${_radiusMeters.toStringAsFixed(0)} m',
              onChanged: (value) =>
                  setState(() => _radiusMeters = value),
            ),
            const SizedBox(height: WanderlySpacing.md),
            Text('Active days', style: tt.titleSmall),
            const SizedBox(height: WanderlySpacing.sm),
            Wrap(
              spacing: WanderlySpacing.sm,
              runSpacing: WanderlySpacing.sm,
              children: [
                for (int i = 0; i < _dayLabels.length; i++)
                  FilterChip(
                    label: Text(_dayLabels[i]),
                    selected: _activeDays.contains(i + 1),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _activeDays.add(i + 1);
                        } else if (_activeDays.length > 1) {
                          _activeDays.remove(i + 1);
                        }
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: WanderlySpacing.md),
            WanderlyInput(
              label: 'Message (optional)',
              controller: _noteController,
            ),
            const SizedBox(height: WanderlySpacing.md),
            SwitchListTile.adaptive(
              value: _enabled,
              onChanged: (value) => setState(() => _enabled = value),
              title: const Text('Enabled'),
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: WanderlySpacing.lg),
            WanderlyButton(
              label: widget.reminder == null ? 'Save Reminder' : 'Update',
              width: double.infinity,
              isLoading: _isSaving,
              onPressed: _save,
            ),
            if (widget.reminder != null) ...[
              const SizedBox(height: WanderlySpacing.sm),
              WanderlyButton(
                label: 'Delete Reminder',
                variant: WanderlyButtonVariant.ghost,
                width: double.infinity,
                onPressed: _isSaving ? null : _delete,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
