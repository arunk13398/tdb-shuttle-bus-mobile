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

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final isDeparted = trip.hasDeparted(nowUtc);
    final isFull = trip.isFull;
    final isBookable = !isDeparted && !isFull;

    final String statusLabel;
    final Color statusBackground;
    final Color statusForeground;

    if (isDeparted) {
      statusLabel = 'Departed';
      statusBackground = colorScheme.surfaceContainerHighest;
      statusForeground = colorScheme.onSurfaceVariant;
    } else if (isFull) {
      statusLabel = 'Full';
      statusBackground = colorScheme.errorContainer;
      statusForeground = colorScheme.onErrorContainer;
    } else if (trip.remainingSeats <= 10) {
      statusLabel =
          '${trip.remainingSeats} ${trip.remainingSeats == 1 ? 'seat' : 'seats'} left';
      statusBackground = colorScheme.tertiaryContainer;
      statusForeground = colorScheme.onTertiaryContainer;
    } else {
      statusLabel = '${trip.remainingSeats} seats left';
      statusBackground = colorScheme.primaryContainer;
      statusForeground = colorScheme.onPrimaryContainer;
    }

    final availabilityRatio = trip.capacity == 0
        ? 0.0
        : (trip.remainingSeats / trip.capacity).clamp(0.0, 1.0);

    return Card(
      key: ValueKey('trip-card-${trip.id}'),
      elevation: 0,
      color: isBookable
          ? colorScheme.surfaceContainerLowest
          : colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isBookable
              ? colorScheme.outlineVariant
              : colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: isBookable ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              formatIstTime12Hour(trip.departureUtc),
                              style: textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: isBookable
                                    ? colorScheme.onSurface
                                    : colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'IST',
                              style: textTheme.labelMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${trip.remainingSeats} of ${trip.capacity} seats available',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusBackground,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statusLabel,
                      style: textTheme.labelMedium?.copyWith(
                        color: statusForeground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: isDeparted ? 0.0 : availabilityRatio,
                        minHeight: 6,
                        backgroundColor: colorScheme.surfaceContainerHighest,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isFull
                              ? colorScheme.error
                              : trip.remainingSeats <= 10
                                  ? colorScheme.tertiary
                                  : colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                  if (isBookable) ...[
                    const SizedBox(width: 12),
                    Text(
                      'Book',
                      style: textTheme.labelLarge?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: colorScheme.primary,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
