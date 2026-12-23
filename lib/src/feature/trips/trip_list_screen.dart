import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shuttle_bus/api/models.dart';
import 'package:shuttle_bus/core/ist.dart';

import 'bloc/trip_list_bloc.dart';
import 'widget/booking_form_sheet.dart';
import 'widget/trip_card.dart';

class TripListScreen extends StatefulWidget {
  const TripListScreen({
    super.key,
    this.deepLinkRoute,
    this.deepLinkDate,
  });

  final String? deepLinkRoute;
  final String? deepLinkDate;

  @override
  State<TripListScreen> createState() => _TripListScreenState();
}

class _TripListScreenState extends State<TripListScreen> {
  String? _lastAppliedDeepLinkKey;

  bool get _hasDeepLinkParams =>
      (widget.deepLinkRoute != null &&
          widget.deepLinkRoute!.trim().isNotEmpty) ||
      (widget.deepLinkDate != null && widget.deepLinkDate!.trim().isNotEmpty);

  String? get _deepLinkKey => _hasDeepLinkParams
      ? '${widget.deepLinkRoute ?? ''}|${widget.deepLinkDate ?? ''}'
      : null;

  @override
  void initState() {
    super.initState();
    _syncInitialOrDeepLink();
  }

  @override
  void didUpdateWidget(covariant TripListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextKey = _deepLinkKey;
    if (nextKey != null && nextKey != _lastAppliedDeepLinkKey) {
      _lastAppliedDeepLinkKey = nextKey;
      context.read<TripListBloc>().add(
            ApplyDeepLink(
              routeParam: widget.deepLinkRoute,
              dateParam: widget.deepLinkDate,
            ),
          );
    }
  }

  void _syncInitialOrDeepLink() {
    final bloc = context.read<TripListBloc>();
    final nextKey = _deepLinkKey;
    if (nextKey != null) {
      _lastAppliedDeepLinkKey = nextKey;
      bloc.add(
        ApplyDeepLink(
          routeParam: widget.deepLinkRoute,
          dateParam: widget.deepLinkDate,
        ),
      );
      return;
    }

    if (bloc.state.status == TripListStatus.initial) {
      bloc.add(const InitializeTripList());
    }
  }

  Future<void> _openDatePicker(
    BuildContext context,
    TripListState state,
  ) async {
    if (state.availableDates.isEmpty) return;

    final firstDate = state.availableDates.first;
    final lastDate = state.availableDates.last;
    final initialDate = state.selectedDateIst.isBefore(firstDate)
        ? firstDate
        : state.selectedDateIst.isAfter(lastDate)
            ? lastDate
            : state.selectedDateIst;

    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(initialDate.year, initialDate.month, initialDate.day),
      firstDate: DateTime(firstDate.year, firstDate.month, firstDate.day),
      lastDate: DateTime(lastDate.year, lastDate.month, lastDate.day),
      helpText: 'Select Travel Date (IST)',
    );

    if (picked == null || !context.mounted) return;
    context.read<TripListBloc>().add(
          SelectDate(DateTime.utc(picked.year, picked.month, picked.day)),
        );
  }

  Future<void> _onTripSelected(
    BuildContext context,
    ShuttleRoute route,
    Trip trip,
  ) async {
    final bloc = context.read<TripListBloc>();
    final booking = await showBookingFormSheet(
      context: context,
      route: route,
      trip: trip,
      onStaleAvailability: () => bloc.add(const RefreshTrips()),
    );

    if (booking == null || !context.mounted) return;

    bloc.add(
      TripSeatsBooked(
        tripId: booking.tripId,
        seatsBooked: booking.seats,
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Booking ${booking.id} confirmed for ${booking.seats} '
          '${booking.seats == 1 ? 'seat' : 'seats'}.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return BlocBuilder<TripListBloc, TripListState>(
      builder: (context, state) {
        final hasRoutes = state.routes.isNotEmpty;

        return PopScope(
          canPop: !state.canGoBack,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && state.canGoBack) {
              context.read<TripListBloc>().add(
                    const RestorePreviousSelection(),
                  );
            }
          },
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Shuttle Bus'),
              leading: state.canGoBack
                  ? IconButton(
                      key: const ValueKey('trip-list-back-button'),
                      tooltip: 'Previous selection',
                      onPressed: () => context
                          .read<TripListBloc>()
                          .add(const RestorePreviousSelection()),
                      icon: const Icon(Icons.arrow_back_rounded),
                    )
                  : null,
              actions: [
                IconButton(
                  key: const ValueKey('open-date-picker-button'),
                  tooltip: 'Pick date',
                  onPressed: state.availableDates.isEmpty
                      ? null
                      : () => _openDatePicker(context, state),
                  icon: const Icon(Icons.calendar_month_outlined),
                ),
              ],
            ),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.noticeMessage != null)
                  Container(
                    key: const ValueKey('deep-link-notice-banner'),
                    margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.tertiaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 20,
                          color: colorScheme.onTertiaryContainer,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            state.noticeMessage!,
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onTertiaryContainer,
                            ),
                          ),
                        ),
                        IconButton(
                          key: const ValueKey('dismiss-notice-button'),
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Dismiss message',
                          onPressed: () => context
                              .read<TripListBloc>()
                              .add(const DismissNotice()),
                          icon: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: colorScheme.onTertiaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (hasRoutes) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Text(
                      'Route',
                      style: textTheme.labelLarge?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 48,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      scrollDirection: Axis.horizontal,
                      itemCount: state.routes.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final route = state.routes[index];
                        final isSelected = route.id == state.selectedRouteId;
                        return ChoiceChip(
                          key: ValueKey('route-chip-${route.id}'),
                          label: Text('${route.origin} → ${route.destination}'),
                          selected: isSelected,
                          onSelected: (_) => context
                              .read<TripListBloc>()
                              .add(SelectRoute(route.id)),
                        );
                      },
                    ),
                  ),
                ],
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Date (IST)',
                        style: textTheme.labelLarge?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        formatIstShortDate(state.selectedDateIst),
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 68,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: state.availableDates.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final date = state.availableDates[index];
                      final isSelected =
                          isSameCalendarDate(date, state.selectedDateIst);
                      final labelTop =
                          index == 0 ? 'Today' : istWeekdayShort(date);
                      return ChoiceChip(
                        key: ValueKey('date-chip-${formatIstDateKey(date)}'),
                        selected: isSelected,
                        showCheckmark: false,
                        label: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              labelTop,
                              style: textTheme.labelSmall?.copyWith(
                                color: isSelected
                                    ? colorScheme.onSecondaryContainer
                                    : colorScheme.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              '${date.day} ${istMonthShort(date)}',
                              style: textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        onSelected: (_) =>
                            context.read<TripListBloc>().add(SelectDate(date)),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                const Divider(height: 1),
                Expanded(
                  child: _TripListBody(
                    state: state,
                    onRetry: () => context
                        .read<TripListBloc>()
                        .add(const RetryLoadTrips()),
                    onRefresh: () async {
                      context.read<TripListBloc>().add(const RefreshTrips());
                    },
                    onTripSelected: (route, trip) =>
                        _onTripSelected(context, route, trip),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TripListBody extends StatelessWidget {
  const _TripListBody({
    required this.state,
    required this.onRetry,
    required this.onRefresh,
    required this.onTripSelected,
  });

  final TripListState state;
  final VoidCallback onRetry;
  final Future<void> Function() onRefresh;
  final void Function(ShuttleRoute route, Trip trip) onTripSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    switch (state.status) {
      case TripListStatus.initial:
      case TripListStatus.loading:
        return const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 12),
              Text('Loading trips...'),
            ],
          ),
        );

      case TripListStatus.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.cloud_off_rounded,
                  size: 48,
                  color: colorScheme.error,
                ),
                const SizedBox(height: 12),
                Text(
                  state.errorMessage ??
                      'Something went wrong while loading trips.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  key: const ValueKey('trip-list-retry-button'),
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        );

      case TripListStatus.empty:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.directions_bus_outlined,
                  size: 48,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 12),
                Text(
                  'No trips scheduled for this date.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  key: const ValueKey('trip-list-empty-retry-button'),
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        );

      case TripListStatus.loaded:
        final route = state.selectedRoute;
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.trips.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final trip = state.trips[index];
              return TripCard(
                trip: trip,
                nowUtc: state.nowUtc,
                onTap: route == null ? null : () => onTripSelected(route, trip),
              );
            },
          ),
        );
    }
  }
}
