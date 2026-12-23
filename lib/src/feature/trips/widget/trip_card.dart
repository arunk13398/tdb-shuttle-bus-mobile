import 'package:flutter/material.dart';
import 'package:shuttle_bus/api/models.dart';
import 'package:shuttle_bus/core/ist.dart';

class TripCard extends StatelessWidget {
  const TripCard({
    super.key,
    required this.trip,
    required this.nowUtc,
    this.onTap,
  });

  final Trip trip;
  final DateTime nowUtc;
  final VoidCallback? onTap;

  static const Color _navy = Color(0xFF16324F);
  static const Color _gold = Color(0xFFB68A35);
  static const Color _goldBg = Color(0xFFF7EFE0);
  static const Color _goldInk = Color(0xFF836019);
  static const Color _crimson = Color(0xFF8C2D2D);
  static const Color _crimsonBg = Color(0xFFF9ECEC);
  static const Color _navyBg = Color(0xFFEAF0F6);
  static const Color _border = Color(0xFFE4DDD0);
  static const Color _stone = Color(0xFF6B655B);
  static const Color _ink = Color(0xFF1B2430);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final isDeparted = trip.hasDeparted(nowUtc);
    final isFull = trip.isFull;
    final isBookable = !isDeparted && !isFull;
    final isLowSeats = isBookable && trip.remainingSeats <= 10;

    final String statusLabel;
    final Color accentColor;
    final Color statusBackground;
    final Color statusForeground;

    if (isDeparted) {
      statusLabel = 'Departed';
      accentColor = isDark ? colorScheme.outline : const Color(0xFFB5AEA3);
      statusBackground = isDark
          ? colorScheme.surfaceContainerHighest
          : const Color(0xFFF1EEE8);
      statusForeground = isDark ? colorScheme.onSurfaceVariant : _stone;
    } else if (isFull) {
      statusLabel = 'Full';
      accentColor = isDark ? colorScheme.error : _crimson;
      statusBackground = isDark ? colorScheme.errorContainer : _crimsonBg;
      statusForeground = isDark ? colorScheme.onErrorContainer : _crimson;
    } else if (isLowSeats) {
      statusLabel =
          '${trip.remainingSeats} ${trip.remainingSeats == 1 ? 'seat' : 'seats'} left';
      accentColor = isDark ? colorScheme.tertiary : _gold;
      statusBackground = isDark ? colorScheme.tertiaryContainer : _goldBg;
      statusForeground = isDark ? colorScheme.onTertiaryContainer : _goldInk;
    } else {
      statusLabel = '${trip.remainingSeats} seats left';
      accentColor = isDark ? colorScheme.primary : _navy;
      statusBackground = isDark ? colorScheme.primaryContainer : _navyBg;
      statusForeground = isDark ? colorScheme.onPrimaryContainer : _navy;
    }

    final availabilityRatio = trip.capacity == 0
        ? 0.0
        : (trip.remainingSeats / trip.capacity).clamp(0.0, 1.0);

    final timeLabel = formatIstTime12Hour(trip.departureUtc);
    final timeParts = timeLabel.split(' ');
    final clockPart = timeParts.first;
    final periodPart = timeParts.length > 1 ? timeParts.last : '';

    return Container(
      key: ValueKey('trip-card-${trip.id}'),
      decoration: BoxDecoration(
        color: isBookable
            ? (isDark ? colorScheme.surfaceContainerLow : Colors.white)
            : (isDark
                ? colorScheme.surfaceContainerLowest
                : const Color(0xFFFBF9F5)),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isBookable
              ? (isDark ? colorScheme.outlineVariant : _border)
              : (isDark
                  ? colorScheme.outlineVariant.withValues(alpha: 0.45)
                  : _border.withValues(alpha: 0.7)),
        ),
        boxShadow: (!isBookable || isDark)
            ? null
            : const [
                BoxShadow(
                  color: Color(0x0A16324F),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isBookable ? onTap : null,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: accentColor, width: 4),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              clockPart,
                              style: textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.4,
                                color: isBookable
                                    ? (isDark ? colorScheme.onSurface : _ink)
                                    : (isDark
                                        ? colorScheme.onSurfaceVariant
                                        : _stone),
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              periodPart,
                              style: textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: isBookable
                                    ? (isDark ? colorScheme.onSurface : _ink)
                                    : (isDark
                                        ? colorScheme.onSurfaceVariant
                                        : _stone),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? colorScheme.surfaceContainerHighest
                                    : const Color(0xFFF3F0E9),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'IST',
                                style: textTheme.labelSmall?.copyWith(
                                  fontSize: 10,
                                  letterSpacing: 0.6,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? colorScheme.onSurfaceVariant
                                      : _stone,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: statusBackground,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: accentColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              statusLabel,
                              style: textTheme.labelSmall?.copyWith(
                                color: statusForeground,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _DashedDivider(
                    color: isDark
                        ? colorScheme.outlineVariant.withValues(alpha: 0.5)
                        : _border,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${trip.remainingSeats} of ${trip.capacity} seats available',
                              style: textTheme.bodySmall?.copyWith(
                                color: isDark
                                    ? colorScheme.onSurfaceVariant
                                    : _stone,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: isDeparted ? 0.0 : availabilityRatio,
                                minHeight: 5,
                                backgroundColor: isDark
                                    ? colorScheme.surfaceContainerHighest
                                    : const Color(0xFFECE7DC),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  accentColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isBookable) ...[
                        const SizedBox(width: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: isDark ? colorScheme.primary : _navy,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Book',
                                style: textTheme.labelMedium?.copyWith(
                                  color: isDark
                                      ? colorScheme.onPrimary
                                      : Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 2),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 16,
                                color: isDark
                                    ? colorScheme.onPrimary
                                    : const Color(0xFFE7C873),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedDivider extends StatelessWidget {
  const _DashedDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 1,
      width: double.infinity,
      child: CustomPaint(
        painter: _DashedLinePainter(color: color),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const dashWidth = 5.0;
    const dashSpace = 4.0;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, size.height / 2),
        Offset((x + dashWidth).clamp(0.0, size.width), size.height / 2),
        paint,
      );
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
