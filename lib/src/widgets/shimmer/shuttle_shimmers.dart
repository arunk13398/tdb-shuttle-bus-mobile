import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Theme-aware shimmer surface colors aligned with the blue/white/black palette.
({Color base, Color highlight, Color cardBg, Color border}) _shimmerColors(
  BuildContext context,
) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;
  final colorScheme = theme.colorScheme;
  return (
    base: isDark
        ? colorScheme.surfaceContainerHighest
        : const Color(0xFFE6EAF0),
    highlight:
        isDark ? colorScheme.surfaceContainerHigh : const Color(0xFFF6F8FB),
    cardBg: isDark ? colorScheme.surfaceContainerLow : Colors.white,
    border: isDark ? colorScheme.outlineVariant : const Color(0xFFE3E6EC),
  );
}

class _ShimmerBox extends StatelessWidget {
  const _ShimmerBox({
    required this.height,
    this.width,
    this.borderRadius = 8,
  });

  final double height;
  final double? width;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}

/// Skeleton list matching the structure of `TripCard`.
class TripListShimmer extends StatelessWidget {
  const TripListShimmer({
    super.key,
    required this.label,
    this.itemCount = 4,
  });

  final String label;
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final colors = _shimmerColors(context);
    final textTheme = Theme.of(context).textTheme;
    final mutedText = Theme.of(context).brightness == Brightness.dark
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : const Color(0xFF5A6270);

    return Semantics(
      container: true,
      liveRegion: true,
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Text(
              label,
              style: textTheme.labelSmall?.copyWith(
                color: mutedText,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4,
              ),
            ),
          ),
          const SizedBox(height: 10),
          ExcludeSemantics(
            child: Column(
              children: [
                for (int i = 0; i < itemCount; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  _TripCardSkeleton(colors: colors),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TripCardSkeleton extends StatelessWidget {
  const _TripCardSkeleton({required this.colors});

  final ({Color base, Color highlight, Color cardBg, Color border}) colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Shimmer.fromColors(
        baseColor: colors.base,
        highlightColor: colors.highlight,
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _ShimmerBox(height: 42, width: 42, borderRadius: 12),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ShimmerBox(height: 20, width: 96, borderRadius: 6),
                      SizedBox(height: 6),
                      _ShimmerBox(height: 12, width: 132, borderRadius: 6),
                    ],
                  ),
                ),
                SizedBox(width: 10),
                _ShimmerBox(height: 26, width: 88, borderRadius: 20),
              ],
            ),
            SizedBox(height: 14),
            _ShimmerBox(height: 1, borderRadius: 1),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ShimmerBox(height: 6, borderRadius: 99),
                      SizedBox(height: 8),
                      _ShimmerBox(height: 12, width: 140, borderRadius: 6),
                    ],
                  ),
                ),
                SizedBox(width: 16),
                _ShimmerBox(height: 40, width: 84, borderRadius: 10),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Skeleton list matching the structure of `BookingCard`.
class BookingListShimmer extends StatelessWidget {
  const BookingListShimmer({
    super.key,
    required this.label,
    this.itemCount = 3,
  });

  final String label;
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final colors = _shimmerColors(context);
    final textTheme = Theme.of(context).textTheme;
    final mutedText = Theme.of(context).brightness == Brightness.dark
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : const Color(0xFF5A6270);

    return Semantics(
      container: true,
      liveRegion: true,
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Text(
              label,
              style: textTheme.labelSmall?.copyWith(
                color: mutedText,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4,
              ),
            ),
          ),
          const SizedBox(height: 10),
          ExcludeSemantics(
            child: Column(
              children: [
                for (int i = 0; i < itemCount; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  _BookingCardSkeleton(colors: colors),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingCardSkeleton extends StatelessWidget {
  const _BookingCardSkeleton({required this.colors});

  final ({Color base, Color highlight, Color cardBg, Color border}) colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Shimmer.fromColors(
        baseColor: colors.base,
        highlightColor: colors.highlight,
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _ShimmerBox(height: 14, width: 92, borderRadius: 6),
                _ShimmerBox(height: 24, width: 78, borderRadius: 20),
              ],
            ),
            SizedBox(height: 12),
            _ShimmerBox(height: 18, width: 170, borderRadius: 6),
            SizedBox(height: 6),
            _ShimmerBox(height: 12, width: 112, borderRadius: 6),
            SizedBox(height: 14),
            _ShimmerBox(height: 1, borderRadius: 1),
            SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _ShimmerBox(height: 14, width: 164, borderRadius: 6),
                _ShimmerBox(height: 22, width: 58, borderRadius: 6),
              ],
            ),
            SizedBox(height: 14),
            Align(
              alignment: Alignment.centerRight,
              child: _ShimmerBox(height: 44, width: 140, borderRadius: 10),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact shimmer progress bar for splash and inline busy states.
class ShimmerProgressBar extends StatelessWidget {
  const ShimmerProgressBar({
    super.key,
    this.width = 120,
    this.height = 4,
    this.baseColor,
    this.highlightColor,
  });

  final double width;
  final double height;
  final Color? baseColor;
  final Color? highlightColor;

  @override
  Widget build(BuildContext context) {
    final colors = _shimmerColors(context);
    return Shimmer.fromColors(
      baseColor: baseColor ?? colors.base,
      highlightColor: highlightColor ?? colors.highlight,
      child: _ShimmerBox(
        height: height,
        width: width,
        borderRadius: 99,
      ),
    );
  }
}
