import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wanderly/core/l10n/l10n.dart';
import 'package:wanderly/core/providers/locale_provider.dart';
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
        title: Text(context.l10n.profile),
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
                  label: context.l10n.email,
                  value: user.email,
                ),
                _ProfileInfoCard(
                  icon: Icons.local_offer_outlined,
                  label: context.l10n.interests,
                  content: user.preferredCategories.isEmpty
                      ? Text(context.l10n.noInterestsSelected,
                          style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant))
                      : Wrap(
                          spacing: WanderlySpacing.xs,
                          runSpacing: WanderlySpacing.xs,
                          children: user.preferredCategories
                              .map((c) => Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: cs.primaryContainer.withAlpha(50),
                                      borderRadius: WanderlyRadius.small,
                                    ),
                                    child: Text(
                                      c,
                                      style: tt.labelSmall?.copyWith(
                                        color: cs.onPrimaryContainer,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ))
                              .toList(),
                        ),
                ),
                _ProfileInfoCard(
                  icon: Icons.euro_symbol_rounded,
                  label: context.l10n.budgetRange,
                  value: user.budgetRange.isEmpty ? context.l10n.notSet : user.budgetRange,
                ),
                _LanguageCard(user: user),
                const SizedBox(height: WanderlySpacing.md),
                _ChatAvailabilityCard(userId: user.uid),
                const SizedBox(height: WanderlySpacing.lg),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: WanderlySpacing.lg),
                  child: Text(context.l10n.savedPlaces, style: tt.titleMedium),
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
                  child: Text(context.l10n.myPlaces, style: tt.titleMedium),
                ),
                const SizedBox(height: WanderlySpacing.sm),
                placesAsync.when(
                  data: (places) {
                    final mine = places.where((p) => p.creatorUid == user.uid).toList();
                    if (mine.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.all(WanderlySpacing.xl),
                        child: Center(
                          child: Text(context.l10n.noPlacesAdded,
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
                    label: context.l10n.logout,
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
                        Text(context.l10n.madeWithLove,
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
          message: context.l10n.errorLoadingProfile,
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
            label: context.l10n.editProfile,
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

// ─────────────────────────────────────────────────────────────────────────────
// Language picker card + bottom sheet
// ─────────────────────────────────────────────────────────────────────────────
class _LanguageCard extends ConsumerWidget {
  const _LanguageCard({required this.user});
  final UserModel user;

  void _openPicker(BuildContext context, WidgetRef ref) {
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
      builder: (_) => _LanguagePickerSheet(
        currentCode: user.preferredLanguage,
        onSelect: (code) async {
          await ref.read(profileNotifierProvider.notifier).updateProfile(
                preferredLanguage: code,
              );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final lang = languageByCode(user.preferredLanguage);
    final displayLabel = lang != null
        ? '${lang.flag}  ${lang.label}'
        : context.l10n.systemDefault;

    return GestureDetector(
      onTap: () => _openPicker(context, ref),
      child: Container(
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
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: cs.primaryContainer.withAlpha(40),
                borderRadius: WanderlyRadius.small,
              ),
              child: Icon(Icons.language_rounded, color: cs.primary, size: 20),
            ),
            const SizedBox(width: WanderlySpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.language, style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
                  const SizedBox(height: 4),
                  Text(displayLabel,
                      style: tt.bodyLarge?.copyWith(fontWeight: FontWeight.w500)),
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

class _LanguagePickerSheet extends ConsumerStatefulWidget {
  const _LanguagePickerSheet({
    required this.currentCode,
    required this.onSelect,
  });

  final String currentCode;
  final Future<void> Function(String code) onSelect;

  @override
  ConsumerState<_LanguagePickerSheet> createState() =>
      _LanguagePickerSheetState();
}

class _LanguagePickerSheetState extends ConsumerState<_LanguagePickerSheet> {
  late String _selected;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selected = widget.currentCode;
  }

  Future<void> _apply() async {
    setState(() => _saving = true);
    try {
      await widget.onSelect(_selected);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              WanderlySpacing.lg, WanderlySpacing.lg,
              WanderlySpacing.lg, WanderlySpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.appLanguage, style: tt.titleLarge),
                const SizedBox(height: 4),
                Text(
                  context.l10n.languageSubtitle,
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // ── Language list ────────────────────────────────────────────────
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.55,
            ),
            child: ListView(
              shrinkWrap: true,
              children: [
                // System default option
                _LangTile(
                  flag: '🌐',
                  label: context.l10n.systemDefault,
                  selected: _selected.isEmpty,
                  onTap: () => setState(() => _selected = ''),
                ),
                const Divider(height: 1, indent: 56),
                for (final lang in kSupportedLanguages) ...[
                  _LangTile(
                    flag: lang.flag,
                    label: lang.label,
                    selected: _selected == lang.code,
                    onTap: () => setState(() => _selected = lang.code),
                  ),
                  if (lang != kSupportedLanguages.last)
                    const Divider(height: 1, indent: 56),
                ],
              ],
            ),
          ),
          // ── Apply button ─────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(WanderlySpacing.lg),
            child: WanderlyButton(
              label: context.l10n.apply,
              width: double.infinity,
              isLoading: _saving,
              onPressed: _apply,
            ),
          ),
        ],
      ),
    );
  }
}

class _LangTile extends StatelessWidget {
  const _LangTile({
    required this.flag,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String flag;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: WanderlySpacing.lg,
          vertical: WanderlySpacing.md,
        ),
        child: Row(
          children: [
            Text(flag, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: WanderlySpacing.md),
            Expanded(
              child: Text(
                label,
                style: tt.bodyLarge?.copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
                  color: selected ? cs.primary : cs.onSurface,
                ),
              ),
            ),
            if (selected)
              Icon(Icons.check_circle_rounded, color: cs.primary, size: 22),
          ],
        ),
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
    final status = schedule?.enabled == true ? context.l10n.scheduled : context.l10n.alwaysAvailable;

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
                Text(context.l10n.chatAvailability, style: tt.labelLarge),
                const SizedBox(height: 4),
                Text(
                  status,
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: WanderlySpacing.sm),
                WanderlyButton(
                  label: context.l10n.editSchedule,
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
      showDragHandle: true,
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
            Text(context.l10n.chatAvailability, style: tt.titleLarge),
            const SizedBox(height: WanderlySpacing.sm),
            Text(
              context.l10n.controlWhenOthersMessage,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: WanderlySpacing.lg),
            SwitchListTile.adaptive(
              value: _enabled,
              onChanged: (value) => setState(() => _enabled = value),
              title: Text(context.l10n.useSchedule),
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: WanderlySpacing.sm),
            DropdownButtonFormField<ChatAvailabilityBehavior>(
              initialValue: _behavior,
              decoration: InputDecoration(
                labelText: context.l10n.outsideSchedule,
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
            Text(context.l10n.weeklySchedule, style: tt.titleSmall),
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
              label: context.l10n.save,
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
            icon: const Icon(Icons.star_rounded, color: Color(0xFF00C853)),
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
        child: Text(context.l10n.noSavedPlaces,
            style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
      ),
    );
  }
}
