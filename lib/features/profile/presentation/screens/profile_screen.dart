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
import 'package:wanderly/features/maps/presentation/screens/place_details_screen.dart';
import 'package:wanderly/features/notifications/data/proximity_service.dart';
import 'package:wanderly/features/profile/presentation/providers/user_provider.dart';
import 'package:wanderly/shared/models/chat_availability.dart';
import 'package:wanderly/features/profile/presentation/widgets/account_plan_card.dart';
import 'package:wanderly/shared/models/place_model.dart';
import 'package:wanderly/shared/models/user_model.dart';
import 'package:wanderly/shared/widgets/wanderly_button.dart';
import 'package:wanderly/shared/widgets/wanderly_error_widget.dart';
import 'package:wanderly/shared/widgets/wanderly_shimmer.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  int _activeTab = 0;

  @override
  Widget build(BuildContext context) {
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

          final createdCount = placesAsync.valueOrNull?.where((p) => p.creatorUid == user.uid).length ?? 0;
          final savedCount = user.favoriteIds.length;

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _UserHeaderCard(
                  user: user,
                  createdPlacesCount: createdCount,
                  savedPlacesCount: savedCount,
                ),
                const SizedBox(height: WanderlySpacing.xs),
                _ProfileTabs(
                  activeIndex: _activeTab,
                  onChanged: (idx) => setState(() => _activeTab = idx),
                  cs: cs,
                  tt: tt,
                  l10n: context.l10n,
                ),
                const SizedBox(height: WanderlySpacing.lg),
                // Render Active Tab Content
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: _buildActiveTabContent(
                    user: user,
                    favoritesAsync: favoritesAsync,
                    placesAsync: placesAsync,
                    cs: cs,
                    tt: tt,
                  ),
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

  Widget _buildBudgetCircle(String label, bool isActive) {
    return Container(
      width: 32,
      height: 32,
      margin: const EdgeInsets.only(right: 8),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive ? const Color(0xFF2DA560) : const Color(0xFFEAF5F0),
        border: isActive
            ? null
            : Border.all(color: const Color(0xFFC0E0D0), width: 1.5),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(
          color: isActive ? Colors.white : const Color(0xFF2DA560),
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _buildActiveTabContent({
    required UserModel user,
    required AsyncValue<List<PlaceModel>> favoritesAsync,
    required AsyncValue<List<PlaceModel>> placesAsync,
    required ColorScheme cs,
    required TextTheme tt,
  }) {
    switch (_activeTab) {
      case 0:
        return Column(
          key: const ValueKey(0),
          children: [
            AccountPlanCard(user: user),
            const SizedBox(height: WanderlySpacing.sm),
            _ProfileInfoCard(
              icon: Icons.email_outlined,
              label: context.l10n.email,
              value: user.email,
            ),
            _ProfileInfoCard(
              icon: Icons.local_offer_outlined,
              label: context.l10n.interests,
              onTap: () {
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
                  builder: (_) => _InterestsPickerSheet(
                    currentCategories: user.preferredCategories,
                    onSave: (categories) async {
                      await ref
                          .read(profileNotifierProvider.notifier)
                          .updateProfile(
                            preferredCategories: categories,
                          );
                    },
                  ),
                );
              },
              content: user.preferredCategories.isEmpty
                  ? Text(context.l10n.noInterestsSelected,
                      style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant))
                  : Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: user.preferredCategories
                            .map((c) => Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEAF5F0),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: const Color(0xFFC0E0D0),
                                      width: 0.5,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        _getCategoryIcon(c),
                                        size: 11,
                                        color: const Color(0xFF1B7A4A),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        c,
                                        style: const TextStyle(
                                          color: Color(0xFF1B7A4A),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ))
                            .toList(),
                      ),
                    ),
            ),
            _ProfileInfoCard(
              icon: Icons.euro_symbol_rounded,
              label: context.l10n.budgetRange,
              onTap: () {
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
                  builder: (_) => _BudgetPickerSheet(
                    currentBudgets: user.budgetRange
                        .split(',')
                        .map((e) => e.trim())
                        .where((e) => e.isNotEmpty)
                        .toList(),
                    onSave: (budgets) async {
                      await ref
                          .read(profileNotifierProvider.notifier)
                          .updateProfile(
                            budgetRange: budgets.join(', '),
                          );
                    },
                  ),
                );
              },
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _buildBudgetCircle('€', user.budgetRange.split(',').map((e) => e.trim()).contains('€')),
                      _buildBudgetCircle('€€', user.budgetRange.split(',').map((e) => e.trim()).contains('€€')),
                      _buildBudgetCircle('€€€', user.budgetRange.split(',').map((e) => e.trim()).contains('€€€')),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      case 1:
        return Column(
          key: const ValueKey(1),
          children: [
            _LanguageCard(user: user),
            _ChatAvailabilityCard(userId: user.uid),
            const _NearbyAlertsCard(),
          ],
        );
      case 2:
      default:
        return Column(
          key: const ValueKey(2),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: WanderlySpacing.lg),
              child: Text(context.l10n.savedPlaces, style: tt.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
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
              child: Text(context.l10n.myPlaces, style: tt.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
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
          ],
        );
    }
  }
}

class _ProfileTabs extends StatelessWidget {
  const _ProfileTabs({
    required this.activeIndex,
    required this.onChanged,
    required this.cs,
    required this.tt,
    required this.l10n,
  });

  final int activeIndex;
  final ValueChanged<int> onChanged;
  final ColorScheme cs;
  final TextTheme tt;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: WanderlySpacing.lg),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh.withAlpha(120),
        borderRadius: WanderlyRadius.large,
      ),
      child: Row(
        children: [
          _TabItem(
            index: 0,
            icon: Icons.person_outline_rounded,
            label: 'Account',
            isSelected: activeIndex == 0,
            onTap: () => onChanged(0),
            cs: cs,
            tt: tt,
          ),
          _TabItem(
            index: 1,
            icon: Icons.settings_outlined,
            label: 'Preferences',
            isSelected: activeIndex == 1,
            onTap: () => onChanged(1),
            cs: cs,
            tt: tt,
          ),
          _TabItem(
            index: 2,
            icon: Icons.bookmark_outline_rounded,
            label: 'Collections',
            isSelected: activeIndex == 2,
            onTap: () => onChanged(2),
            cs: cs,
            tt: tt,
          ),
        ],
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.index,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.cs,
    required this.tt,
  });

  final int index;
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final ColorScheme cs;
  final TextTheme tt;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(vertical: WanderlySpacing.md),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF00C853) : Colors.transparent,
            borderRadius: WanderlyRadius.large,
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: const Color(0xFF00C853).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected ? Colors.white : cs.onSurfaceVariant,
                size: 16,
              ),
              const SizedBox(width: WanderlySpacing.xs),
              Text(
                label,
                style: tt.labelMedium?.copyWith(
                  color: isSelected ? Colors.white : cs.onSurfaceVariant,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserHeaderCard extends ConsumerWidget {
  const _UserHeaderCard({
    required this.user,
    required this.createdPlacesCount,
    required this.savedPlacesCount,
  });

  final UserModel user;
  final int createdPlacesCount;
  final int savedPlacesCount;

  Future<void> _updateProfileImage(BuildContext context, WidgetRef ref, UserModel user) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (image == null) return;

    if (!context.mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: Color(0xFF2DA560)),
                SizedBox(height: 16),
                Text('Uploading new photo...', style: TextStyle(fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      final file = File(image.path);
      final bytes = await file.readAsBytes();
      final fileExt = file.path.split('.').last;
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${image.path.hashCode}.$fileExt';
      final filePath = 'avatars/${user.uid}/$fileName';

      await Supabase.instance.client.storage
          .from('place-images')
          .uploadBinary(filePath, bytes);

      final url = Supabase.instance.client.storage
          .from('place-images')
          .getPublicUrl(filePath);

      await ref.read(profileNotifierProvider.notifier).updateProfile(
            photoUrl: url,
          );

      if (context.mounted) {
        Navigator.pop(context); // Pop loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile photo updated successfully!'),
            backgroundColor: Color(0xFF2DA560),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // Pop loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update photo: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    // Split display name for initials
    final initials = (user.displayName?.isNotEmpty == true)
        ? (user.displayName!.split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join().toUpperCase())
        : 'AM';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Cover and overlapping Avatar section
        Stack(
          clipBehavior: Clip.none,
          children: [
            // 1. Cover Photo with Gradient
            Container(
              height: 100,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF1B7A4A),
                    Color(0xFF2DA560),
                    Color(0xFF6FCF8D),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            // 2. Avatar wrap with interactive gallery upload
            Positioned(
              bottom: -32,
              left: 16,
              child: GestureDetector(
                onTap: () => _updateProfileImage(context, ref, user),
                child: Stack(
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(20),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: user.photoUrl != null && user.photoUrl!.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: user.photoUrl!,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Container(color: cs.surfaceContainer),
                                errorWidget: (context, url, error) => Container(
                                  color: const Color(0xFF2DA560),
                                  alignment: Alignment.center,
                                  child: Text(
                                    initials,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 22,
                                    ),
                                  ),
                                ),
                              )
                            : Container(
                                color: const Color(0xFF2DA560),
                                alignment: Alignment.center,
                                child: Text(
                                  initials,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 22,
                                  ),
                                ),
                              ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Color(0xFF2DA560),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt_rounded,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // 3. Edit Profile button on the right
            Positioned(
              bottom: -24,
              right: 16,
              child: OutlinedButton.icon(
                onPressed: () => context.push('/edit-profile'),
                icon: const Icon(Icons.edit_rounded, size: 13, color: Color(0xFF2DA560)),
                label: const Text(
                  'Edit profile',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2DA560),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  side: const BorderSide(color: Color(0xFF2DA560), width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  backgroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 40),
        // Profile Info: Name and Handle
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: WanderlySpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.displayName ?? 'New Traveler',
                style: tt.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Text(
                    '@${user.displayName?.toLowerCase().replaceAll(' ', '') ?? 'traveler'}  ·  Cairo, Egypt',
                    style: tt.bodyMedium?.copyWith(
                      color: cs.onSurfaceVariant.withAlpha(153),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.location_on,
                    size: 13,
                    color: Color(0xFF2DA560),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: WanderlySpacing.md),
        // Stats Row (Followers removed, now 3 perfectly balanced and aligned columns)
        Container(
          margin: const EdgeInsets.symmetric(horizontal: WanderlySpacing.lg, vertical: WanderlySpacing.xs),
          decoration: BoxDecoration(
            color: const Color(0xFFF7F9F7),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE0ECE5), width: 0.5),
          ),
          child: Row(
            children: [
              _buildStat(
                value: '$savedPlacesCount',
                label: 'Places visited',
                showBorder: false,
              ),
              _buildStat(
                value: '$createdPlacesCount',
                label: 'Created',
                showBorder: true,
              ),
              _buildStat(
                value: '#24',
                label: 'Leaderboard',
                showBorder: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStat({required String value, required String label, required bool showBorder}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: showBorder
              ? const Border(
                  left: BorderSide(color: Color(0xFFD0E4D8), width: 0.5),
                )
              : null,
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1B7A4A),
              ),
            ),
            const SizedBox(height: 1),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF999999),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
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
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String? value;
  final Widget? content;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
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
            if (onTap != null) ...[
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: cs.onSurfaceVariant.withAlpha(120),
                size: 20,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Language picker card + bottom sheet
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
        : '🌐  ${context.l10n.systemDefault}';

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
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.55,
            ),
            child: ListView(
              shrinkWrap: true,
              children: [
                // System default option
                _LangTile(
                  flag: '🌐',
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
            SwitchListTile(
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

    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PlaceDetailsScreen(place: place),
        ),
      ),
      borderRadius: WanderlyRadius.large,
      child: Container(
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

    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PlaceDetailsScreen(place: place),
        ),
      ),
      borderRadius: WanderlyRadius.large,
      child: Container(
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

class _NearbyAlertsCard extends ConsumerWidget {
  const _NearbyAlertsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isEnabled = ref.watch(nearbyAlertsProvider);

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
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: cs.primaryContainer.withAlpha(40),
              borderRadius: WanderlyRadius.small,
            ),
            child: Icon(Icons.notifications_active_rounded, color: cs.primary, size: 20),
          ),
          const SizedBox(width: WanderlySpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.nearbyAlerts, style: tt.labelLarge),
                const SizedBox(height: 4),
                Text(
                  context.l10n.nearbyAlertsSubtitle,
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Switch(
            value: isEnabled,
            onChanged: (val) {
              ref.read(nearbyAlertsProvider.notifier).toggle(val);
            },
          ),
        ],
      ),
    );
  }
}

IconData _getCategoryIcon(String category) {
  final lower = category.toLowerCase();
  if (lower.contains('outdoor') || lower.contains('nature') || lower.contains('historic') || lower.contains('history')) {
    return Icons.landscape_rounded;
  } else if (lower.contains('food') || lower.contains('kitchen') || lower.contains('restaurant')) {
    return Icons.restaurant_rounded;
  } else if (lower.contains('museum')) {
    return Icons.museum_rounded;
  } else if (lower.contains('gem') || lower.contains('hidden')) {
    return Icons.diamond_rounded;
  } else if (lower.contains('shop') || lower.contains('shopping')) {
    return Icons.shopping_bag_rounded;
  } else if (lower.contains('cafe') || lower.contains('coffee')) {
    return Icons.coffee_rounded;
  } else if (lower.contains('beach') || lower.contains('sea')) {
    return Icons.beach_access_rounded;
  } else if (lower.contains('park') || lower.contains('garden')) {
    return Icons.park_rounded;
  }
  return Icons.local_offer_rounded;
}

class _InterestsPickerSheet extends StatefulWidget {
  const _InterestsPickerSheet({
    required this.currentCategories,
    required this.onSave,
  });

  final List<String> currentCategories;
  final ValueChanged<List<String>> onSave;

  @override
  State<_InterestsPickerSheet> createState() => _InterestsPickerSheetState();
}

class _InterestsPickerSheetState extends State<_InterestsPickerSheet> {
  late List<String> _selected;

  final _categories = [
    'Outdoor',
    'Parks',
    'Historic',
    'Museums',
    'Food',
    'Cafes',
    'Restaurants',
    'Shopping',
    'Beaches',
    'Nature',
    'Landmarks',
    'Viewpoints',
    'Adventure',
    'Family',
  ];

  @override
  void initState() {
    super.initState();
    _selected = List.from(widget.currentCategories);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        WanderlySpacing.xl,
        0,
        WanderlySpacing.xl,
        MediaQuery.of(context).viewInsets.bottom + WanderlySpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Update Interests',
            style: tt.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: WanderlySpacing.xs),
          Text(
            'Select categories that interest you the most.',
            style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: WanderlySpacing.lg),
          Wrap(
            spacing: WanderlySpacing.sm,
            runSpacing: WanderlySpacing.sm,
            children: _categories.map((cat) {
              final isSelected = _selected.contains(cat);
              return FilterChip(
                avatar: Icon(
                  _getCategoryIcon(cat),
                  size: 14,
                  color: isSelected ? Colors.white : const Color(0xFF1B7A4A),
                ),
                label: Text(
                  cat,
                  style: TextStyle(
                    color: isSelected ? Colors.white : const Color(0xFF1B7A4A),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                selected: isSelected,
                selectedColor: const Color(0xFF2DA560),
                checkmarkColor: Colors.white,
                backgroundColor: const Color(0xFFEAF5F0),
                onSelected: (val) {
                  setState(() {
                    if (val) {
                      _selected.add(cat);
                    } else {
                      _selected.remove(cat);
                    }
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: WanderlySpacing.xxl),
          WanderlyButton(
            label: 'Save Preferences',
            width: double.infinity,
            onPressed: () {
              widget.onSave(_selected);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}

class _BudgetPickerSheet extends StatefulWidget {
  const _BudgetPickerSheet({
    required this.currentBudgets,
    required this.onSave,
  });

  final List<String> currentBudgets;
  final ValueChanged<List<String>> onSave;

  @override
  State<_BudgetPickerSheet> createState() => _BudgetPickerSheetState();
}

class _BudgetPickerSheetState extends State<_BudgetPickerSheet> {
  late List<String> _selected;

  final _budgets = [
    {'label': 'Budget', 'value': '€'},
    {'label': 'Moderate', 'value': '€€'},
    {'label': 'Premium', 'value': '€€€'},
  ];

  @override
  void initState() {
    super.initState();
    _selected = List.from(widget.currentBudgets);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        WanderlySpacing.xl,
        0,
        WanderlySpacing.xl,
        MediaQuery.of(context).viewInsets.bottom + WanderlySpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Update Budget Preference',
            style: tt.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: WanderlySpacing.xs),
          Text(
            'Select your preferred budget levels.',
            style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: WanderlySpacing.lg),
          Row(
            children: _budgets.map((b) {
              final val = b['value']!;
              final isSelected = _selected.contains(val);
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          _selected.remove(val);
                        } else {
                          _selected.add(val);
                        }
                      });
                    },
                    borderRadius: WanderlyRadius.medium,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: WanderlySpacing.lg),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFF2DA560) : const Color(0xFFEAF5F0),
                        borderRadius: WanderlyRadius.medium,
                        border: Border.all(
                          color: isSelected ? const Color(0xFF2DA560) : const Color(0xFFC0E0D0),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            val,
                            style: tt.titleMedium?.copyWith(
                              color: isSelected ? Colors.white : const Color(0xFF2DA560),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            b['label']!,
                            style: tt.labelSmall?.copyWith(
                              color: isSelected ? Colors.white.withAlpha(204) : const Color(0xFF2DA560),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: WanderlySpacing.xxl),
          WanderlyButton(
            label: 'Save Preferences',
            width: double.infinity,
            onPressed: () {
              widget.onSave(_selected);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}

