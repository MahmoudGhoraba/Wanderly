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
            behavior: SnackBarBehavior.floating,
            backgroundColor: Color(0xFF00C853),
            content: Text(
              '🎉 Welcome to Premium! Add unlimited places.',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.red[800],
            content: Text('Payment failed: $e'),
          ),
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
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: const Text(
          'Upgrade to Premium',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Stack(
        children: [
          // ── Premium background ambient glows ──
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF00C853).withOpacity(0.08),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -100,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFBC02D).withOpacity(0.06),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: WanderlySpacing.xxl, vertical: WanderlySpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: WanderlySpacing.md),

                  // ── Hero Section with Gold/Green Gradient Glow ──
                  Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF00C853).withOpacity(0.1),
                          ),
                        ),
                        Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xFF00C853), Color(0xFF00E676)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00C853).withOpacity(0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.workspace_premium_rounded,
                            size: 54,
                            color: Colors.white,
                          ),
                        ),
                        // Golden Shimmer Sparkle
                        Positioned(
                          top: 10,
                          right: 10,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFFFBC02D),
                            ),
                            child: const Icon(
                              Icons.star_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: WanderlySpacing.xl),

                  // ── Title & Intro ──
                  Text(
                    'WANDERLY PRO',
                    style: tt.labelLarge?.copyWith(
                      color: const Color(0xFF00C853),
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Elevate Your Travel Journey',
                    style: tt.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: cs.onSurface,
                      letterSpacing: -1,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: WanderlySpacing.sm),
                  Text(
                    'Join the elite community of explorers and contribute Cairo\'s gems without restrictions.',
                    style: tt.bodyMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: WanderlySpacing.xxxl),

                  // ── Sleek Feature list Card ──
                  Container(
                    padding: const EdgeInsets.all(WanderlySpacing.lg),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerLow,
                      borderRadius: WanderlyRadius.large,
                      border: Border.all(
                        color: cs.outlineVariant.withOpacity(0.15),
                      ),
                    ),
                    child: Column(
                      children: [
                        _FeatureRow(
                          icon: Icons.add_location_alt_rounded,
                          label: 'Unlimited place submissions',
                          cs: cs,
                          tt: tt,
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: WanderlySpacing.sm),
                          child: Divider(height: 1, thickness: 0.5),
                        ),
                        _FeatureRow(
                          icon: Icons.verified_rounded,
                          label: 'Premium badge on your profile',
                          cs: cs,
                          tt: tt,
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: WanderlySpacing.sm),
                          child: Divider(height: 1, thickness: 0.5),
                        ),
                        _FeatureRow(
                          icon: Icons.trending_up_rounded,
                          label: 'Priority placement in search results',
                          cs: cs,
                          tt: tt,
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // ── Premium pricing banner ──
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: WanderlySpacing.md),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00C853).withOpacity(0.08),
                      borderRadius: WanderlyRadius.medium,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.flash_on_rounded, color: Color(0xFF00C853), size: 20),
                        const SizedBox(width: 8),
                        Text(
                          '\$4.99 / month',
                          style: tt.titleLarge?.copyWith(
                            color: const Color(0xFF00C853),
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00C853),
                            borderRadius: WanderlyRadius.pill,
                          ),
                          child: const Text(
                            'BEST VALUE',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: WanderlySpacing.lg),

                  // ── CTA Buttons ──
                  WanderlyButton(
                    label: 'Unlock Premium Now',
                    isLoading: _isProcessing,
                    leadingIcon: const Icon(Icons.lock_open_rounded, size: 18, color: Colors.white),
                    onPressed: _onPayNow,
                  ),
                  const SizedBox(height: WanderlySpacing.sm),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      'Maybe Later',
                      style: TextStyle(
                        color: cs.onSurfaceVariant.withOpacity(0.8),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: WanderlySpacing.sm),
                ],
              ),
            ),
          ),
        ],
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: WanderlySpacing.xs),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFF00C853).withOpacity(0.1),
              borderRadius: WanderlyRadius.small,
            ),
            child: Icon(icon, size: 18, color: const Color(0xFF00C853)),
          ),
          const SizedBox(width: WanderlySpacing.md),
          Expanded(
            child: Text(
              label,
              style: tt.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
            ),
          ),
          const Icon(Icons.check_circle_rounded, size: 20, color: Color(0xFF00C853)),
        ],
      ),
    );
  }
}
