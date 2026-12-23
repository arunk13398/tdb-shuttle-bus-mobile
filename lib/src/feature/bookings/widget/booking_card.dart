import 'package:flutter/material.dart';
import 'package:shuttle_bus/api/models.dart';
import 'package:shuttle_bus/core/ist.dart';
import 'package:shuttle_bus/l10n/app_localizations.dart';
import 'package:shuttle_bus/src/core/localization/locale_bloc.dart';
import 'package:shuttle_bus/src/widgets/shimmer/shuttle_shimmers.dart';

class BookingCard extends StatelessWidget {
  const BookingCard({
    super.key,
    required this.details,
    required this.nowUtc,
    this.isCancelling = false,
    this.onCancelTap,
  });

  final BookingDetails details;
  final DateTime nowUtc;
  final bool isCancelling;
  final VoidCallback? onCancelTap;

  static const Color _navyBg = Color(0xFFEDF4FC);
  static const Color _crimson = Color(0xFFB42318);
  static const Color _crimsonBg = Color(0xFFFEF3F2);
  static const Color _goldBg = Color(0xFFF2F4F7);
  static const Color _goldInk = Color(0xFF0E1116);
  static const Color _border = Color(0xFFE3E6EC);
  static const Color _stone = Color(0xFF5A6270);
  static const Color _ink = Color(0xFF0E1116);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final localeCode = Localizations.localeOf(context).languageCode;
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final booking = details.booking;
    final trip = details.trip;
    final route = details.route;

    final isCancelled = booking.status == BookingStatus.cancelled;
    final isDeparted = trip.hasDeparted(nowUtc);
    final canCancel = !isCancelled && !isDeparted && !isCancelling;

    final tripDateIst = istCalendarDate(trip.departureUtc);
    final dateText = formatIstShortDateLocalized(tripDateIst, localeCode);
    final timeText = formatIstTimeLocalized(trip.departureUtc, localeCode);
    final routeLabel = localizedRouteLabel(route, l10n);

    final Color accentColor;
    final Color statusBg;
    final Color statusFg;
    final String statusLabel;

    if (isCancelled) {
      accentColor = isDark ? colorScheme.error : _crimson;
      statusBg = isDark ? colorScheme.errorContainer : _crimsonBg;
      statusFg = isDark ? colorScheme.onErrorContainer : _crimson;
      statusLabel = l10n.cancelled;
    } else if (isDeparted) {
      accentColor = isDark ? colorScheme.outline : const Color(0xFF98A2B3);
      statusBg = isDark ? colorScheme.primaryContainer : _navyBg;
      statusFg =
          isDark ? colorScheme.onPrimaryContainer : const Color(0xFF0B64D9);
      statusLabel = l10n.confirmed;
    } else {
      accentColor = isDark ? colorScheme.primary : const Color(0xFF0B64D9);
      statusBg = isDark ? colorScheme.primaryContainer : _navyBg;
      statusFg =
          isDark ? colorScheme.onPrimaryContainer : const Color(0xFF0B64D9);
      statusLabel = l10n.confirmed;
    }

    final primaryText = isDark ? colorScheme.onSurface : _ink;
    final mutedText = isDark ? colorScheme.onSurfaceVariant : _stone;
    final cardBorder = isDark ? colorScheme.outlineVariant : _border;

    return Container(
      key: ValueKey('booking-card-${booking.id}'),
      decoration: BoxDecoration(
        color: isCancelled
            ? (isDark
                ? colorScheme.surfaceContainerLowest
                : const Color(0xFFF9FAFB))
            : (isDark ? colorScheme.surfaceContainerLow : Colors.white),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCancelled
              ? cardBorder.withValues(alpha: 0.7)
              : (isDeparted
                  ? cardBorder
                  : (isDark
                      ? accentColor.withValues(alpha: 0.35)
                      : const Color(0xFFC8DDF7))),
        ),
        boxShadow: (isCancelled || isDark)
            ? null
            : const [
                BoxShadow(
                  color: Color(0x0B0E1116),
                  blurRadius: 14,
                  offset: Offset(0, 4),
                ),
                BoxShadow(
                  color: Color(0x050E1116),
                  blurRadius: 2,
                  offset: Offset(0, 1),
                ),
              ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  booking.id,
                  style: textTheme.labelMedium?.copyWith(
                    color: mutedText,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    if (isDeparted)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? colorScheme.errorContainer
                              : _crimsonBg,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          l10n.departed,
                          style: textTheme.labelSmall?.copyWith(
                            color: isDark
                                ? colorScheme.onErrorContainer
                                : _crimson,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    Container(
                      key: ValueKey('booking-status-${booking.id}'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        statusLabel,
                        style: textTheme.labelSmall?.copyWith(
                          color: statusFg,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              routeLabel,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: isCancelled ? mutedText : primaryText,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              booking.name,
              style: textTheme.bodySmall?.copyWith(
                color: mutedText,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            _DashedLine(
              color: isDark
                  ? colorScheme.outlineVariant.withValues(alpha: 0.5)
                  : _border,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 16,
                      color: mutedText,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '$dateText • $timeText ${l10n.istSuffix}',
                        style: textTheme.bodySmall?.copyWith(
                          color: primaryText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? colorScheme.tertiaryContainer : _goldBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    l10n.seatCountBadge(booking.seats),
                    style: textTheme.labelSmall?.copyWith(
                      color:
                          isDark ? colorScheme.onTertiaryContainer : _goldInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (isCancelled)
              Text(
                l10n.bookingHasBeenCancelled,
                style: textTheme.bodySmall?.copyWith(
                  color: mutedText,
                  fontStyle: FontStyle.italic,
                ),
              )
            else if (isDeparted)
              Container(
                key: ValueKey('departed-reason-${booking.id}'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? colorScheme.surfaceContainerHighest
                      : const Color(0xFFF2F4F7),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: mutedText,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.departedCancelReason,
                        style: textTheme.bodySmall?.copyWith(
                          color: mutedText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  key: ValueKey('cancel-booking-${booking.id}'),
                  onPressed: canCancel ? onCancelTap : null,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    foregroundColor: isDark ? colorScheme.error : _crimson,
                    side: BorderSide(
                      color: (isDark ? colorScheme.error : _crimson)
                          .withValues(alpha: 0.55),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: isCancelling
                      ? ShimmerProgressBar(
                          width: 20,
                          height: 4,
                          baseColor: (isDark ? colorScheme.error : _crimson)
                              .withValues(alpha: 0.3),
                          highlightColor: isDark ? colorScheme.error : _crimson,
                        )
                      : const Icon(Icons.close_rounded, size: 16),
                  label: Text(l10n.cancelBooking),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DashedLine extends StatelessWidget {
  const _DashedLine({required this.color});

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
