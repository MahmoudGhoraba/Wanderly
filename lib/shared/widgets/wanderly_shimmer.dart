import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';

/// Wraps a skeleton layout with a shimmer sweep using the Stitch palette.
class WanderlyShimmer extends StatelessWidget {
  const WanderlyShimmer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Shimmer.fromColors(
      baseColor: cs.surfaceContainerHigh,
      highlightColor: cs.surfaceContainerLowest,
      child: child,
    );
  }
}

// ─── Skeleton for a single place result tile ──────────────────────────────────

class PlaceTileShimmer extends StatelessWidget {
  const PlaceTileShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return WanderlyShimmer(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: WanderlySpacing.lg,
          vertical: WanderlySpacing.xs,
        ),
        child: Row(
          children: [
            _block(width: 44, height: 44, radius: WanderlyRadius.md),
            const SizedBox(width: WanderlySpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _block(height: 14, radius: WanderlyRadius.xs),
                  const SizedBox(height: WanderlySpacing.xs),
                  _block(width: 100, height: 11, radius: WanderlyRadius.xs),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Skeleton for a single chat list tile ─────────────────────────────────────

class ChatTileShimmer extends StatelessWidget {
  const ChatTileShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return WanderlyShimmer(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: WanderlySpacing.lg,
          vertical: WanderlySpacing.md,
        ),
        child: Row(
          children: [
            _circle(radius: 24),
            const SizedBox(width: WanderlySpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _block(height: 13, radius: WanderlyRadius.xs),
                  const SizedBox(height: WanderlySpacing.xs),
                  _block(width: 160, height: 11, radius: WanderlyRadius.xs),
                ],
              ),
            ),
            const SizedBox(width: WanderlySpacing.md),
            _block(width: 36, height: 11, radius: WanderlyRadius.xs),
          ],
        ),
      ),
    );
  }
}

// ─── Full-list shimmer skeletons ──────────────────────────────────────────────

class PlaceListShimmer extends StatelessWidget {
  const PlaceListShimmer({super.key, this.count = 5});

  final int count;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(
        0,
        WanderlySpacing.xs,
        0,
        WanderlySpacing.lg,
      ),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: count,
      separatorBuilder: (_, __) => const SizedBox(height: WanderlySpacing.xs),
      itemBuilder: (_, __) => const PlaceTileShimmer(),
    );
  }
}

class ChatListShimmer extends StatelessWidget {
  const ChatListShimmer({super.key, this.count = 6});

  final int count;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView.separated(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(vertical: WanderlySpacing.md),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: count,
      separatorBuilder: (_, __) => Divider(
        color: cs.outlineVariant.withAlpha(38),
        height: 1,
        indent: WanderlySpacing.lg + 48 + WanderlySpacing.md,
        endIndent: WanderlySpacing.lg,
      ),
      itemBuilder: (_, __) => const ChatTileShimmer(),
    );
  }
}

// ─── Primitive shape helpers (white base for shimmer overlay) ─────────────────

Widget _block({
  double? width,
  required double height,
  double radius = WanderlyRadius.xs,
}) {
  return Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}

Widget _circle({required double radius}) {
  return Container(
    width: radius * 2,
    height: radius * 2,
    decoration: const BoxDecoration(
      color: Colors.white,
      shape: BoxShape.circle,
    ),
  );
}
