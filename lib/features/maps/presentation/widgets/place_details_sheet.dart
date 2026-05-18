import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wanderly/core/l10n/l10n.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/core/services/location_service.dart';
import 'package:wanderly/features/chat/data/chat_repository.dart';
import 'package:wanderly/features/chat/presentation/screens/conversation_screen.dart';
import 'package:wanderly/features/maps/presentation/screens/place_details_screen.dart';
import 'package:wanderly/features/notifications/presentation/providers/place_reminder_provider.dart';
import 'package:wanderly/features/profile/presentation/providers/user_provider.dart';
import 'package:wanderly/shared/models/place_model.dart';
import 'package:wanderly/shared/models/place_reminder.dart';
import 'package:wanderly/shared/models/user_model.dart';
import 'package:wanderly/shared/widgets/translated_text.dart';
import 'package:wanderly/shared/widgets/wanderly_input.dart';
import 'package:wanderly/shared/widgets/wanderly_button.dart';

class PlaceDetailsSheet extends ConsumerStatefulWidget {
  const PlaceDetailsSheet({super.key, required this.place});

  final PlaceModel place;

  @override
  ConsumerState<PlaceDetailsSheet> createState() => _PlaceDetailsSheetState();
}

class _PlaceDetailsSheetState extends ConsumerState<PlaceDetailsSheet> {
  bool _isExpanded = false;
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
    required int remindersCount,
    required bool isPremium,
  }) {
    if (reminder == null && !isPremium && remindersCount >= 5) {
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Limit Reached'),
          content: const Text('You have reached the free tier limit of 5 Location Reminders. Upgrade to Pro for unlimited reminders!'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Okay'),
            ),
          ],
        ),
      );
      return;
    }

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

  @override
  Widget build(BuildContext context) {
    final place = widget.place;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final targetLanguage = Localizations.localeOf(context).languageCode;
    final position = ref.watch(userLocationProvider).valueOrNull;
    final userAsync = ref.watch(currentUserProvider);
    final user = userAsync.valueOrNull;
    final isFavorited = user?.favoriteIds.contains(place.id) ?? false;
    final remindersAsync = ref.watch(userRemindersProvider);
    final existingReminder = _findReminder(
      remindersAsync.valueOrNull ?? const <PlaceReminder>[],
    );

    // Calculate distance
    String distanceText = '';
    if (position != null) {
      final meters = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        place.lat,
        place.lng,
      );
      if (meters >= 1000) {
        distanceText = '${(meters / 1000).toStringAsFixed(1)} km away';
      } else {
        distanceText = '${meters.toStringAsFixed(0)} m away';
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(WanderlyRadius.xl),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(
        WanderlySpacing.lg,
        WanderlySpacing.xs,
        WanderlySpacing.lg,
        WanderlySpacing.lg,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Place Image + Close Button ──────────────────────────────────
            Stack(
              children: [
                ClipRRect(
                  borderRadius: WanderlyRadius.large,
                  child: Hero(
                    tag: 'place_image_sheet_${place.id}',
                    child: place.imageUrl != null && place.imageUrl!.isNotEmpty
                        ? Image.network(
                            place.imageUrl!,
                            height: 180,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            height: 180,
                            width: double.infinity,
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
                                    size: 48,
                                    color: const Color(0xFF00C853).withOpacity(0.6),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Wanderly Spot',
                                    style: tt.labelLarge?.copyWith(
                                      color: const Color(0xFF00C853).withOpacity(0.7),
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),
                ),
                // Save (Star) bubble button top left of image
                Positioned(
                  top: WanderlySpacing.sm,
                  left: WanderlySpacing.sm,
                  child: GestureDetector(
                    onTap: () {
                      ref.read(favoritesNotifierProvider.notifier).toggle(
                            place.id,
                            currentlyFavorited: isFavorited,
                          );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isFavorited ? Icons.star_rounded : Icons.star_border_rounded,
                        color: isFavorited ? const Color(0xFF00C853) : Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                // Close ("X") bubble button top right of image
                Positioned(
                  top: WanderlySpacing.sm,
                  right: WanderlySpacing.sm,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: WanderlySpacing.md),

            // ── Category Pill (Soft Green) ──────────────────────────────────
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
            const SizedBox(height: WanderlySpacing.sm),

            // ── Place Title ──────────────────────────────────────────────────
            Text(
              place.name,
              style: tt.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: WanderlySpacing.xs),

            // ── Rating + Distance Row ────────────────────────────────────────
            Row(
              children: [
                Icon(Icons.star_rounded, size: 20, color: Colors.amber[700]),
                const SizedBox(width: 4),
                Text(
                  place.rating.toStringAsFixed(1),
                  style: tt.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: cs.onSurface,
                  ),
                ),
                if (distanceText.isNotEmpty) ...[
                  const SizedBox(width: WanderlySpacing.md),
                  Icon(Icons.location_on_rounded, size: 16, color: cs.onSurfaceVariant),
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
            const SizedBox(height: WanderlySpacing.sm),

            // ── Description ──────────────────────────────────────────────────
            if (place.description.isNotEmpty)
              TranslatedText(
                text: place.description,
                targetLanguage: targetLanguage,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: tt.bodyMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                  height: 1.4,
                ),
              )
            else
              Text(
                l10n.defaultPlaceDescription,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: tt.bodyMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            const SizedBox(height: WanderlySpacing.sm),

            // ── See More Expandable Option ───────────────────────────────────
            if (place.tips.isNotEmpty) ...[
              GestureDetector(
                onTap: () => setState(() => _isExpanded = !_isExpanded),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: WanderlySpacing.xs),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _isExpanded ? 'See less' : 'See more',
                        style: tt.labelLarge?.copyWith(
                          color: const Color(0xFF00C853), // Premium green
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        _isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                        color: const Color(0xFF00C853),
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),

              // Expandable Local Tips Section
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                child: _isExpanded
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: WanderlySpacing.xs),
                          Text(
                            'Local Tips',
                            style: tt.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: cs.onSurface,
                            ),
                          ),
                          const SizedBox(height: WanderlySpacing.xs),
                          ...place.tips.map((tip) => Padding(
                                padding: const EdgeInsets.only(bottom: 6.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Padding(
                                      padding: EdgeInsets.only(top: 6.0),
                                      child: Icon(
                                        Icons.circle,
                                        size: 6,
                                        color: Color(0xFF00C853),
                                      ),
                                    ),
                                    const SizedBox(width: WanderlySpacing.sm),
                                    Expanded(
                                      child: Text(
                                        tip,
                                        style: tt.bodyMedium?.copyWith(
                                          color: cs.onSurfaceVariant,
                                          height: 1.3,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
            ],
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
                                remindersCount: remindersAsync.valueOrNull?.length ?? 0,
                                isPremium: user.isPremium,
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
                        existingReminder == null ? 'Set Reminder' : 'Edit Reminder',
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
                        label: const Text(
                          'Chat',
                          style: TextStyle(fontWeight: FontWeight.bold),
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
                    '★ Save this place to enable proximity reminders',
                    style: tt.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant.withOpacity(0.6),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: WanderlySpacing.md),
            ],
            const SizedBox(height: WanderlySpacing.md),

            // ── View Details Action Button (Premium Green) ──────────────────
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Dismiss summary sheet
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PlaceDetailsScreen(place: place),
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF00C853), // Premium green
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: WanderlyRadius.large,
                  ),
                  elevation: 2,
                ),
                child: const Text(
                  'View Details',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Place reminder sheet ───────────────────────────────────────────────────

class PlaceReminderSheet extends ConsumerStatefulWidget {
  const PlaceReminderSheet({super.key, 
    required this.place,
    required this.userId,
    this.reminder,
  });

  final PlaceModel place;
  final String userId;
  final PlaceReminder? reminder;

  @override
  ConsumerState<PlaceReminderSheet> createState() =>
      PlaceReminderSheetState();
}

class PlaceReminderSheetState extends ConsumerState<PlaceReminderSheet> {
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
            Text('Place Reminder', style: tt.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: WanderlySpacing.sm),
            Text(
              widget.place.name,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: WanderlySpacing.lg),
            DropdownButtonFormField<ReminderTrigger>(
              initialValue: _trigger,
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
              decoration: const InputDecoration(
                labelText: 'Trigger Event',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: WanderlySpacing.md),
            Text(
              'Radius: ${_radiusMeters.toStringAsFixed(0)} m',
              style: tt.labelLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            Slider(
              value: _radiusMeters,
              min: 100,
              max: 2000,
              divisions: 19,
              activeColor: const Color(0xFF00C853),
              inactiveColor: const Color(0xFF00C853).withOpacity(0.2),
              label: '${_radiusMeters.toStringAsFixed(0)} m',
              onChanged: (value) =>
                  setState(() => _radiusMeters = value),
            ),
            const SizedBox(height: WanderlySpacing.md),
            Text('Active Days', style: tt.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: WanderlySpacing.sm),
            Wrap(
              spacing: WanderlySpacing.sm,
              runSpacing: WanderlySpacing.sm,
              children: [
                for (int i = 0; i < _dayLabels.length; i++)
                  FilterChip(
                    label: Text(_dayLabels[i]),
                    selected: _activeDays.contains(i + 1),
                    selectedColor: const Color(0xFF00C853).withOpacity(0.2),
                    checkmarkColor: const Color(0xFF00C853),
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
            SwitchListTile(
              value: _enabled,
              onChanged: (value) => setState(() => _enabled = value),
              title: const Text('Enable Reminder Notification', style: TextStyle(fontWeight: FontWeight.w500)),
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
