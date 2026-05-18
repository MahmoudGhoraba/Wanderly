import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/features/auth/presentation/providers/auth_provider.dart';
import 'package:wanderly/features/chat/presentation/providers/chat_availability_provider.dart';
import 'package:wanderly/features/maps/data/place_repository.dart';
import 'package:wanderly/features/maps/presentation/screens/add_place_screen.dart';
import 'package:wanderly/features/profile/presentation/providers/user_provider.dart';
import 'package:wanderly/shared/models/chat_availability.dart';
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
                const SizedBox(height: WanderlySpacing.md),
                _ChatAvailabilityCard(userId: user.uid),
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

class _ChatAvailabilityCard extends ConsumerWidget {
  const _ChatAvailabilityCard({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final scheduleAsync = ref.watch(chatAvailabilityProvider(userId));
    final schedule = scheduleAsync.valueOrNull;
    final status = schedule?.enabled == true ? 'Scheduled' : 'Always available';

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
            child: Icon(Icons.schedule_rounded, color: cs.primary, size: 20),
          ),
          const SizedBox(width: WanderlySpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Chat Availability', style: tt.labelLarge),
                const SizedBox(height: 4),
                Text(
                  status,
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: WanderlySpacing.sm),
                WanderlyButton(
                  label: 'Edit Schedule',
                  variant: WanderlyButtonVariant.secondary,
                  onPressed: () => _openAvailabilitySheet(
                    context,
                    schedule ?? ChatAvailabilitySchedule.defaults(),
                    userId,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openAvailabilitySheet(
    BuildContext context,
    ChatAvailabilitySchedule schedule,
    String userId,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(WanderlyRadius.xl),
        ),
      ),
      builder: (_) => _ChatAvailabilitySheet(
        userId: userId,
        schedule: schedule,
      ),
    );
  }
}

class _ChatAvailabilitySheet extends ConsumerStatefulWidget {
  const _ChatAvailabilitySheet({
    required this.userId,
    required this.schedule,
  });

  final String userId;
  final ChatAvailabilitySchedule schedule;

  @override
  ConsumerState<_ChatAvailabilitySheet> createState() =>
      _ChatAvailabilitySheetState();
}

class _ChatAvailabilitySheetState
    extends ConsumerState<_ChatAvailabilitySheet> {
  late bool _enabled;
  late ChatAvailabilityBehavior _behavior;
  late List<ChatAvailabilityWindow> _windows;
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
    _enabled = widget.schedule.enabled;
    _behavior = widget.schedule.behavior;
    _windows = widget.schedule.windows.isNotEmpty
        ? List<ChatAvailabilityWindow>.from(widget.schedule.windows)
        : ChatAvailabilitySchedule.defaults().windows;
  }

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      final updated = ChatAvailabilitySchedule(
        enabled: _enabled,
        behavior: _behavior,
        timeZoneOffsetMinutes: DateTime.now().timeZoneOffset.inMinutes,
        windows: _windows,
      );
      await ref
          .read(chatAvailabilityRepositoryProvider)
          .saveSchedule(widget.userId, updated);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _pickTime(int index, bool isStart) async {
    final window = _windows[index];
    final minutes = isStart ? window.startMinutes : window.endMinutes;
    final initial = TimeOfDay(
      hour: minutes ~/ 60,
      minute: minutes % 60,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked == null) return;
    final newMinutes = picked.hour * 60 + picked.minute;
    setState(() {
      _windows[index] = window.copyWith(
        startMinutes: isStart ? newMinutes : window.startMinutes,
        endMinutes: isStart ? window.endMinutes : newMinutes,
      );
    });
  }

  String _formatMinutes(int minutes) {
    final hour = minutes ~/ 60;
    final minute = minutes % 60;
    final time = TimeOfDay(hour: hour, minute: minute);
    return time.format(context);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(
          WanderlySpacing.lg,
          WanderlySpacing.lg,
          WanderlySpacing.lg,
          WanderlySpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Chat Availability', style: tt.titleLarge),
            const SizedBox(height: WanderlySpacing.sm),
            Text(
              'Control when others can message you.',
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: WanderlySpacing.lg),
            SwitchListTile.adaptive(
              value: _enabled,
              onChanged: (value) => setState(() => _enabled = value),
              title: const Text('Use schedule'),
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: WanderlySpacing.sm),
            DropdownButtonFormField<ChatAvailabilityBehavior>(
              value: _behavior,
              decoration: const InputDecoration(
                labelText: 'Outside schedule',
              ),
              items: [
                for (final behavior in ChatAvailabilityBehavior.values)
                  DropdownMenuItem(
                    value: behavior,
                    child: Text(behavior.label),
                  ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _behavior = value);
              },
            ),
            const SizedBox(height: WanderlySpacing.lg),
            Text('Weekly schedule', style: tt.titleSmall),
            const SizedBox(height: WanderlySpacing.sm),
            for (int i = 0; i < _windows.length; i++)
              _DayWindowRow(
                label: _dayLabels[i],
                window: _windows[i],
                onToggle: (value) => setState(() {
                  _windows[i] = _windows[i].copyWith(enabled: value);
                }),
                onPickStart: () => _pickTime(i, true),
                onPickEnd: () => _pickTime(i, false),
                formatMinutes: _formatMinutes,
              ),
            const SizedBox(height: WanderlySpacing.lg),
            WanderlyButton(
              label: 'Save',
              width: double.infinity,
              isLoading: _isSaving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _DayWindowRow extends StatelessWidget {
  const _DayWindowRow({
    required this.label,
    required this.window,
    required this.onToggle,
    required this.onPickStart,
    required this.onPickEnd,
    required this.formatMinutes,
  });

  final String label;
  final ChatAvailabilityWindow window;
  final ValueChanged<bool> onToggle;
  final VoidCallback onPickStart;
  final VoidCallback onPickEnd;
  final String Function(int) formatMinutes;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: WanderlySpacing.sm),
      child: Row(
        children: [
          SizedBox(
            width: 42,
            child: Text(label, style: tt.labelMedium),
          ),
          Switch(
            value: window.enabled,
            onChanged: onToggle,
          ),
          const SizedBox(width: WanderlySpacing.sm),
          Expanded(
            child: Row(
              children: [
                TextButton(
                  onPressed: window.enabled ? onPickStart : null,
                  child: Text(formatMinutes(window.startMinutes)),
                ),
                Text(
                  ' - ',
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
                TextButton(
                  onPressed: window.enabled ? onPickEnd : null,
                  child: Text(formatMinutes(window.endMinutes)),
                ),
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
