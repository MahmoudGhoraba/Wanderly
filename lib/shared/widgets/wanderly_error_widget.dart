import 'package:flutter/material.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/shared/widgets/wanderly_button.dart';

class WanderlyErrorWidget extends StatelessWidget {
  const WanderlyErrorWidget({
    super.key,
    this.message = 'Something went wrong.',
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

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
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: cs.errorContainer.withAlpha(60),
                borderRadius: WanderlyRadius.large,
              ),
              child: Icon(Icons.cloud_off_rounded, size: 36, color: cs.error),
            ),
            const SizedBox(height: WanderlySpacing.lg),
            Text(message, style: tt.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: WanderlySpacing.sm),
            Text(
              'Check your connection and try again.',
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: WanderlySpacing.xxl),
            WanderlyButton(
              label: 'Retry',
              variant: WanderlyButtonVariant.primary,
              leadingIcon: const Icon(Icons.refresh_rounded, size: 18),
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
