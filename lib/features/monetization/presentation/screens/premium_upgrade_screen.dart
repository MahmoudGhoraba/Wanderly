import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/features/profile/data/user_repository.dart';
import 'package:wanderly/shared/widgets/wanderly_button.dart';

class PremiumUpgradeScreen extends ConsumerStatefulWidget {
  const PremiumUpgradeScreen({super.key});

  @override
  ConsumerState<PremiumUpgradeScreen> createState() =>
      _PremiumUpgradeScreenState();
}

class _PremiumUpgradeScreenState extends ConsumerState<PremiumUpgradeScreen> {
  bool _isProcessing = false;

  Future<void> _onPayNow() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    setState(() => _isProcessing = true);
    try {
      await ref
          .read(userRepositoryProvider)
          .updatePremiumStatus(uid, isPremium: true);
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content:
                Text('Welcome to Premium! Add unlimited places.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Payment failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Upgrade to Premium')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(WanderlySpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),

              // ── Hero icon ────────────────────────────────────────────────
              Center(
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: WanderlyRadius.large,
                  ),
                  child: Icon(
                    Icons.workspace_premium_rounded,
                    size: 44,
                    color: cs.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(height: WanderlySpacing.xxl),

              // ── Headline ─────────────────────────────────────────────────
              Text(
                'Wanderly Premium',
                style: tt.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: WanderlySpacing.sm),
              Text(
                'Unlock the full Wanderly experience and share '
                'Cairo\'s hidden gems without limits.',
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: WanderlySpacing.xxxl),

              // ── Features list ─────────────────────────────────────────────
              _FeatureRow(
                icon: Icons.add_location_alt_rounded,
                label: 'Unlimited place submissions',
                cs: cs,
                tt: tt,
              ),
              const SizedBox(height: WanderlySpacing.md),
              _FeatureRow(
                icon: Icons.workspace_premium_rounded,
                label: 'Premium badge on your profile',
                cs: cs,
                tt: tt,
              ),
              const SizedBox(height: WanderlySpacing.md),
              _FeatureRow(
                icon: Icons.trending_up_rounded,
                label: 'Priority placement in search results',
                cs: cs,
                tt: tt,
              ),

              const Spacer(),

              // ── Price ──────────────────────────────────────────────────────
              Text(
                '\$4.99 / month',
                style: tt.titleLarge?.copyWith(
                  color: cs.primary,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: WanderlySpacing.lg),

              // ── CTA ────────────────────────────────────────────────────────
              WanderlyButton(
                label: 'Pay Now',
                isLoading: _isProcessing,
                leadingIcon: const Icon(Icons.lock_open_rounded, size: 18),
                onPressed: _onPayNow,
              ),
              const SizedBox(height: WanderlySpacing.md),
              WanderlyButton(
                label: 'Maybe Later',
                variant: WanderlyButtonVariant.ghost,
                onPressed: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: WanderlySpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.icon,
    required this.label,
    required this.cs,
    required this.tt,
  });

  final IconData icon;
  final String label;
  final ColorScheme cs;
  final TextTheme tt;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: cs.secondaryContainer,
            borderRadius: WanderlyRadius.small,
          ),
          child: Icon(icon, size: 20, color: cs.onSecondaryContainer),
        ),
        const SizedBox(width: WanderlySpacing.md),
        Expanded(
          child: Text(label, style: tt.bodyMedium),
        ),
        Icon(Icons.check_circle_rounded, size: 18, color: cs.primary),
      ],
    );
  }
}
