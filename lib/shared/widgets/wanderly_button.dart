import 'package:flutter/material.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';

enum WanderlyButtonVariant { primary, secondary, ghost }

class WanderlyButton extends StatelessWidget {
  const WanderlyButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = WanderlyButtonVariant.primary,
    this.isLoading = false,
    this.leadingIcon,
    this.width,
  });

  final String label;
  final VoidCallback? onPressed;
  final WanderlyButtonVariant variant;
  final bool isLoading;
  final Widget? leadingIcon;
  final double? width;

  Widget _buildChild(ColorScheme cs) {
    if (isLoading) {
      return SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: variant == WanderlyButtonVariant.primary
              ? cs.onPrimary
              : cs.primary,
        ),
      );
    }
    if (leadingIcon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          leadingIcon!,
          const SizedBox(width: WanderlySpacing.sm),
          Text(label),
        ],
      );
    }
    return Text(label);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final child = _buildChild(cs);
    final effectiveOnPressed = isLoading ? null : onPressed;

    Widget button;
    switch (variant) {
      case WanderlyButtonVariant.primary:
        button = FilledButton(onPressed: effectiveOnPressed, child: child);
      case WanderlyButtonVariant.secondary:
        button = OutlinedButton(onPressed: effectiveOnPressed, child: child);
      case WanderlyButtonVariant.ghost:
        button = TextButton(onPressed: effectiveOnPressed, child: child);
    }

    if (width != null) {
      return SizedBox(width: width, child: button);
    }
    return button;
  }
}
