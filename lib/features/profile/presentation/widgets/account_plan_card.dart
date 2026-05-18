import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/features/maps/data/place_repository.dart';
import 'package:wanderly/features/monetization/presentation/screens/free_tier_limits_screen.dart';
import 'package:wanderly/features/monetization/presentation/screens/premium_upgrade_screen.dart';
import 'package:wanderly/features/chatbot/presentation/providers/ai_chat_calls_provider.dart';
import 'package:wanderly/features/notifications/presentation/providers/place_reminder_provider.dart';
import 'package:wanderly/shared/models/user_model.dart';

class AccountPlanCard extends ConsumerWidget {
  const AccountPlanCard({super.key, required this.user});
  final UserModel user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    if (user.isPremium) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: WanderlySpacing.lg),
        padding: const EdgeInsets.all(WanderlySpacing.lg),
        decoration: BoxDecoration(
          color: const Color(0xFF1B7A4A).withAlpha(30),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF1B7A4A), width: 1),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1B7A4A).withAlpha(10),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.workspace_premium_rounded, color: Color(0xFF1B7A4A), size: 24),
            const SizedBox(width: WanderlySpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Wanderly Pro Active',
                    style: tt.titleMedium?.copyWith(
                      color: const Color(0xFF1B7A4A),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Enjoy unlimited spots, chat, and location reminders!',
                    style: tt.bodySmall?.copyWith(
                      color: const Color(0xFF1B7A4A).withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Get current usage stats
    final placesAsync = ref.watch(rawPlacesProvider);
    final userPlaceCount = placesAsync.valueOrNull?.where((p) => p.creatorUid == user.uid).length ?? 0;
    final aiCallsCount = ref.watch(aiChatCallsProvider);
    final remindersAsync = ref.watch(userRemindersProvider);
    final remindersCount = remindersAsync.valueOrNull?.length ?? 0;

    final isPlacesLimitReached = userPlaceCount >= 3;
    final isChatLimitReached = aiCallsCount >= 10;
    final isRemindersLimitReached = remindersCount >= 5;

    return Column(
      children: [
        // 1. Quota Card matching HTML exactly
        Container(
          margin: const EdgeInsets.symmetric(horizontal: WanderlySpacing.lg, vertical: WanderlySpacing.xs),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF7F9F7),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE0ECE5), width: 0.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header of Quota Card
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Free plan',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B7A4A),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'PRO available',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Quota Row 1: Places created
              _buildQuotaRow(
                icon: Icons.location_on_rounded,
                label: 'Places created',
                current: userPlaceCount,
                max: 3,
                iconBg: isPlacesLimitReached ? const Color(0xFFFFF0E0) : const Color(0xFFEAF5F0),
                iconColor: isPlacesLimitReached ? const Color(0xFFE8923A) : const Color(0xFF2DA560),
                isWarning: isPlacesLimitReached,
              ),
              const SizedBox(height: 10),
              // Quota Row 2: AI chat calls
              _buildQuotaRow(
                icon: Icons.chat_bubble_rounded,
                label: 'AI chat calls',
                current: aiCallsCount,
                max: 10,
                iconBg: isChatLimitReached ? const Color(0xFFFFF0E0) : const Color(0xFFEAF5F0),
                iconColor: isChatLimitReached ? const Color(0xFFE8923A) : const Color(0xFF2DA560),
                isWarning: isChatLimitReached,
              ),
              const SizedBox(height: 10),
              // Quota Row 3: Location reminders
              _buildQuotaRow(
                icon: Icons.notifications_rounded,
                label: 'Location reminders',
                current: remindersCount,
                max: 5,
                iconBg: isRemindersLimitReached ? const Color(0xFFFFF0E0) : const Color(0xFFEAF5F0),
                iconColor: isRemindersLimitReached ? const Color(0xFFE8923A) : const Color(0xFF2DA560),
                isWarning: isRemindersLimitReached,
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        // 2. Upgrade button matching HTML exactly
        GestureDetector(
          onTap: () {
            Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PremiumUpgradeScreen()));
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: WanderlySpacing.lg),
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              color: const Color(0xFF1B7A4A),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1B7A4A).withOpacity(0.12),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.workspace_premium_rounded,
                  color: Colors.white,
                  size: 14,
                ),
                SizedBox(width: 6),
                Text(
                  'Upgrade to Pro — unlock everything',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuotaRow({
    required IconData icon,
    required String label,
    required int current,
    required int max,
    required Color iconBg,
    required Color iconColor,
    required bool isWarning,
  }) {
    final progress = (current / max).clamp(0.0, 1.0);

    return Row(
      children: [
        // Quota Icon background
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 14,
            color: iconColor,
          ),
        ),
        const SizedBox(width: 10),
        // Quota Bar and Label
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF666666),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 3),
              // Bar track
              Container(
                height: 5,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0ECE5),
                  borderRadius: BorderRadius.circular(3),
                ),
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: progress,
                  child: Container(
                    decoration: BoxDecoration(
                      color: isWarning ? const Color(0xFFE8923A) : const Color(0xFF2DA560),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        // Quota count text
        Text(
          '$current / $max',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isWarning ? const Color(0xFFE8923A) : const Color(0xFF555555),
          ),
        ),
      ],
    );
  }
}
