import 'package:flutter/material.dart';
import 'package:shuttle_bus/api/models.dart';
import 'package:shuttle_bus/core/ist.dart';
import 'package:shuttle_bus/l10n/app_localizations.dart';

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

  static const Color _black = Color(0xFF0E1116);
  static const Color _blue = Color(0xFF0B64D9);
  static const Color _blueTint = Color(0xFFEDF4FC);
  static const Color _blueBorder = Color(0xFFC8DDF7);
  static const Color _red = Color(0xFFB42318);
  static const Color _redTint = Color(0xFFFEF3F2);
  static const Color _redBorder = Color(0xFFF6C7C2);
  static const Color _slate = Color(0xFF5A6270);
  static const Color _mutedTrack = Color(0xFFEBEEF3);
  static const Color _border = Color(0xFFE3E6EC);
  static const Color _divider = Color(0xFFECEFF4);
  static const Color _disabledSurface = Color(0xFFF7F8FA);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final localeCode = Localizations.localeOf(context).languageCode;
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final isDeparted = trip.hasDeparted(nowUtc);
    final isFull = trip.isFull;
    final isBookable = !isDeparted && !isFull;
    final isLowSeats = isBookable && trip.remainingSeats <= 10;

    final String statusLabel;
    final Color statusDot;
    final Color statusBg;
    final Color statusFg;
    final Color cardBorder;
    final Color barColor;
    final Color iconBg;
    final Color iconFg;

    if (isDeparted) {
      statusLabel = l10n.departed;
      statusDot = isDark ? colorScheme.outline : const Color(0xFF98A2B3);
      statusBg = isDark
          ? colorScheme.surfaceContainerHighest
          : const Color(0xFFF1F3F6);
      statusFg = isDark ? colorScheme.onSurfaceVariant : _slate;
      cardBorder = isDark
          ? colorScheme.outlineVariant.withValues(alpha: 0.45)
          : _border;
      barColor = statusDot;
      iconBg = statusBg;
      iconFg = statusFg;
    } else if (isFull) {
      statusLabel = l10n.full;
      statusDot = isDark ? colorScheme.error : _red;
      statusBg = isDark ? colorScheme.errorContainer : _redTint;
      statusFg = isDark ? colorScheme.onErrorContainer : _red;
      cardBorder =
          isDark ? colorScheme.error.withValues(alpha: 0.35) : _redBorder;
      barColor = statusDot;
      iconBg = statusBg;
      iconFg = statusFg;
    } else if (isLowSeats) {
      statusLabel = l10n.seatsLeft(trip.remainingSeats);
      statusDot = isDark ? colorScheme.primary : _blue;
      statusBg = isDark ? colorScheme.primaryContainer : _blueTint;
      statusFg = isDark ? colorScheme.onPrimaryContainer : _blue;
      cardBorder =
          isDark ? colorScheme.primary.withValues(alpha: 0.35) : _blueBorder;
      barColor = statusDot;
      iconBg = statusBg;
      iconFg = statusFg;
    } else {
      statusLabel = l10n.seatsLeft(trip.remainingSeats);
      statusDot = isDark ? colorScheme.primary : _blue;
      statusBg = isDark
          ? colorScheme.surfaceContainerHighest
          : const Color(0xFFF2F4F7);
      statusFg = isDark ? colorScheme.onSurface : _black;
      cardBorder = isDark ? colorScheme.outlineVariant : _border;
      barColor = isDark ? colorScheme.primary : _blue;
      iconBg = isDark ? colorScheme.primaryContainer : _blueTint;
      iconFg = isDark ? colorScheme.onPrimaryContainer : _blue;
    }

    final availabilityRatio = trip.capacity == 0
        ? 0.0
        : (trip.remainingSeats / trip.capacity).clamp(0.0, 1.0);
    final bookedSeats =
        (trip.capacity - trip.remainingSeats).clamp(0, trip.capacity);

    final timeLabel = formatIstTimeLocalized(trip.departureUtc, localeCode);
    final semanticLabel = isDeparted
        ? l10n.tripDepartedSemantics(timeLabel)
        : isFull
            ? l10n.tripFullSemantics(timeLabel)
            : l10n.tripBookableSemantics(
                timeLabel,
                trip.remainingSeats,
                trip.capacity,
              );

    final primaryText = isBookable
        ? (isDark ? colorScheme.onSurface : _black)
        : (isDark ? colorScheme.onSurfaceVariant : _slate);
    final secondaryText = isDark ? colorScheme.onSurfaceVariant : _slate;

    return Semantics(
      container: true,
      button: isBookable,
      enabled: isBookable,
      label: semanticLabel,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Container(
          key: ValueKey('trip-card-${trip.id}'),
          decoration: BoxDecoration(
            color: isBookable
                ? (isDark ? colorScheme.surfaceContainerLow : Colors.white)
                : (isDark
                    ? colorScheme.surfaceContainerLowest
                    : _disabledSurface),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cardBorder, width: 1),
            boxShadow: (!isBookable || isDark)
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
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: isBookable ? onTap : null,
              child: ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: iconBg,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.directions_bus_rounded,
                                  size: 20,
                                  color: iconFg,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      timeLabel,
                                      style: textTheme.headlineSmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 22,
                                        letterSpacing: -0.4,
                                        color: primaryText,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      l10n.istDepartureBooked(bookedSeats),
                                      style: textTheme.labelSmall?.copyWith(
                                        color: secondaryText,
                                        fontWeight: FontWeight.w500,
                                        letterSpacing: 0.1,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: statusBg,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: statusDot,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    statusLabel,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: statusFg,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.1,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: isDark
                            ? colorScheme.outlineVariant.withValues(alpha: 0.4)
                            : _divider,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(
                              minWidth: 160,
                              maxWidth: 260,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(99),
                                  child: LinearProgressIndicator(
                                    value:
                                        isDeparted ? 0.0 : availabilityRatio,
                                    minHeight: 6,
                                    backgroundColor: isDark
                                        ? colorScheme.surfaceContainerHighest
                                        : _mutedTrack,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      barColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  l10n.seatsAvailableOf(
                                    trip.remainingSeats,
                                    trip.capacity,
                                  ),
                                  style: textTheme.bodySmall?.copyWith(
                                    color: secondaryText,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isBookable)
                            Container(
                              constraints: const BoxConstraints(
                                minHeight: 40,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: isDark ? colorScheme.primary : _black,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      l10n.book,
                                      style: textTheme.labelMedium?.copyWith(
                                        color: isDark
                                            ? colorScheme.onPrimary
                                            : Colors.white,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 14,
                                    color: isDark
                                        ? colorScheme.onPrimary
                                        : const Color(0xFF60A5FA),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
