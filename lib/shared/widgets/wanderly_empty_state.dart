import 'package:flutter/material.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';

class WanderlyEmptyState extends StatelessWidget {
  const WanderlyEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(WanderlySpacing.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: cs.secondaryContainer,
                borderRadius: WanderlyRadius.large,
              ),
              child: Icon(icon, size: 40, color: cs.onSecondaryContainer),
            ),
            const SizedBox(height: WanderlySpacing.xxl),
            Text(title, style: tt.titleMedium),
            const SizedBox(height: WanderlySpacing.sm),
            Text(
              subtitle,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
