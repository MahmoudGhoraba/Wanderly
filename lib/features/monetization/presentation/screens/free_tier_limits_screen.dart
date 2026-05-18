import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/features/monetization/presentation/screens/premium_upgrade_screen.dart';

class FreeTierLimitsScreen extends ConsumerWidget {
  const FreeTierLimitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: const Text('Account Limits', style: TextStyle(fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: WanderlySpacing.xl, vertical: WanderlySpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Icon Header
              Center(
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: cs.errorContainer.withValues(alpha: 0.3),
                  ),
                  child: Center(
                    child: Icon(Icons.block_flipped, size: 48, color: cs.error),
                  ),
                ),
              ),
              const SizedBox(height: WanderlySpacing.xxl),
              
              Text(
                'You\'ve Reached the Limit!',
                style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: cs.onSurface),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: WanderlySpacing.sm),
              Text(
                'Your current Free Account has some limitations. See what is included below.',
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: WanderlySpacing.xxxl),
              
              Text('Free Account Limitations', style: tt.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: WanderlySpacing.md),
              
              _LimitItem(
                icon: Icons.place_outlined,
                title: 'Max 3 Places',
                description: 'You can only add up to 3 places to the global map.',
                cs: cs,
                tt: tt,
              ),
              const SizedBox(height: WanderlySpacing.sm),
              _LimitItem(
                icon: Icons.auto_awesome_outlined,
                title: 'Max 10 AI Chat Calls',
                description: 'You can interact with the Wanderly AI assistant up to 10 times.',
                cs: cs,
                tt: tt,
              ),
              const SizedBox(height: WanderlySpacing.sm),
              _LimitItem(
                icon: Icons.notifications_active_outlined,
                title: 'Max 5 Location Reminders',
                description: 'Set up to 5 proximity alerts for places near you.',
                cs: cs,
                tt: tt,
              ),
              
              const SizedBox(height: WanderlySpacing.xxxl),
              
              Container(
                padding: const EdgeInsets.all(WanderlySpacing.xl),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00C853), Color(0xFF00E676)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: WanderlyRadius.large,
                  boxShadow: [
                    BoxShadow(color: const Color(0xFF00C853).withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 10)),
                  ],
                ),
                child: Column(
                  children: [
                    const Icon(Icons.workspace_premium_rounded, color: Colors.white, size: 40),
                    const SizedBox(height: WanderlySpacing.md),
                    Text(
                      'Ready to go limitless?',
                      style: tt.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: WanderlySpacing.sm),
                    Text(
                      'Upgrade to Wanderly Pro to unlock unlimited place creations, priority search ranking, and a verified badge.',
                      style: tt.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.9)),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: WanderlySpacing.lg),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
                          builder: (_) => const PremiumUpgradeScreen(),
                        ));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF00C853),
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        elevation: 0,
                      ),
                      child: const Text('Upgrade to Pro', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: WanderlySpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}

class _LimitItem extends StatelessWidget {
  const _LimitItem({required this.icon, required this.title, required this.description, required this.cs, required this.tt});
  
  final IconData icon;
  final String title;
  final String description;
  final ColorScheme cs;
  final TextTheme tt;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(WanderlySpacing.lg),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: WanderlyRadius.medium,
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: cs.errorContainer.withValues(alpha: 0.2), shape: BoxShape.circle),
            child: Icon(icon, color: cs.error, size: 24),
          ),
          const SizedBox(width: WanderlySpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: tt.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(description, style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
