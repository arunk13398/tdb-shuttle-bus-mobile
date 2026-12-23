import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shuttle_bus/api/models.dart';
import 'package:shuttle_bus/core/ist.dart';
import 'package:shuttle_bus/src/routing/deep_link_parser.dart';
import 'package:shuttle_bus/src/routing/route_path.dart';

import 'bloc/trip_list_bloc.dart';
import 'widget/booking_form_sheet.dart';
import 'widget/trip_card.dart';

class _ClassicPalette {
  const _ClassicPalette._();

  static const Color navy = Color(0xFF0E1116);
  static const Color navySoft = Color(0xFF0B64D9);
  static const Color gold = Color(0xFF0B64D9);
  static const Color ivory = Color(0xFFF6F8FA);
  static const Color border = Color(0xFFE3E6EC);
  static const Color stone = Color(0xFF5A6270);
  static const Color ink = Color(0xFF0E1116);
  static const Color crimson = Color(0xFFB42318);
  static const Color crimsonBg = Color(0xFFFEF3F2);
  static const Color goldBg = Color(0xFFEDF4FC);
}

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

  Future<void> _copyDeepLink(BuildContext context, TripListState state) async {
    final routeId = state.selectedRouteId;
    if (routeId == null) return;

    final link = buildTripsDeepLink(
      routeId: routeId,
      dateIst: state.selectedDateIst,
    ).toString();

    await Clipboard.setData(ClipboardData(text: link));
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: _ClassicPalette.navy,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          children: [
            const Icon(
              Icons.link_rounded,
              color: Color(0xFF60A5FA),
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Link copied: $link',
                style: const TextStyle(color: Colors.white),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openMyBookings(BuildContext context) async {
    final router = GoRouter.maybeOf(context);
    if (router == null) return;
    final bloc = context.read<TripListBloc>();
    final seatChanged = await router.pushNamed<bool>(RoutePath.bookings);
    if (seatChanged == true && context.mounted) {
      bloc.add(const RefreshTrips());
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
        behavior: SnackBarBehavior.floating,
        backgroundColor: _ClassicPalette.navy,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_outline_rounded,
              color: Color(0xFF60A5FA),
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Booking ${booking.id} confirmed for ${booking.seats} '
                '${booking.seats == 1 ? 'seat' : 'seats'}.',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final canvasColor =
        isDark ? colorScheme.surface : _ClassicPalette.ivory;
    final headerBg =
        isDark ? colorScheme.surfaceContainerLow : _ClassicPalette.navy;
    final headerFg = isDark ? colorScheme.onSurface : Colors.white;
    final panelBg =
        isDark ? colorScheme.surfaceContainerLow : Colors.white;
    final borderColor =
        isDark ? colorScheme.outlineVariant : _ClassicPalette.border;
    final mutedText =
        isDark ? colorScheme.onSurfaceVariant : _ClassicPalette.stone;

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
            backgroundColor: canvasColor,
            appBar: AppBar(
              toolbarHeight: 64,
              elevation: 0,
              scrolledUnderElevation: 0,
              backgroundColor: headerBg,
              foregroundColor: headerFg,
              centerTitle: false,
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
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Shuttle Bus',
                    style: textTheme.titleLarge?.copyWith(
                      color: headerFg,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                  Text(
                    'Pilgrim Express • IST Schedule',
                    style: textTheme.labelSmall?.copyWith(
                      color: isDark
                          ? colorScheme.onSurfaceVariant
                          : Colors.white.withValues(alpha: 0.78),
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  key: const ValueKey('copy-deep-link-button'),
                  tooltip: 'Copy link',
                  onPressed: state.selectedRouteId == null
                      ? null
                      : () => _copyDeepLink(context, state),
                  icon: const Icon(Icons.link_rounded),
                ),
                IconButton(
                  key: const ValueKey('open-bookings-button'),
                  tooltip: 'My Bookings',
                  onPressed: () => _openMyBookings(context),
                  icon: const Icon(Icons.confirmation_number_outlined),
                ),
                IconButton(
                  key: const ValueKey('open-date-picker-button'),
                  tooltip: 'Pick date',
                  onPressed: state.availableDates.isEmpty
                      ? null
                      : () => _openDatePicker(context, state),
                  icon: const Icon(Icons.calendar_month_outlined),
                ),
                const SizedBox(width: 4),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(2),
                child: Container(
                  height: 2,
                  color: _ClassicPalette.gold.withValues(
                    alpha: isDark ? 0.5 : 0.85,
                  ),
                ),
              ),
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
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? colorScheme.tertiaryContainer
                          : _ClassicPalette.goldBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _ClassicPalette.gold.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 20,
                          color: isDark
                              ? colorScheme.onTertiaryContainer
                              : _ClassicPalette.navySoft,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            state.noticeMessage!,
                            style: textTheme.bodySmall?.copyWith(
                              color: isDark
                                  ? colorScheme.onTertiaryContainer
                                  : _ClassicPalette.ink,
                              fontWeight: FontWeight.w500,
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
                            color: isDark
                                ? colorScheme.onTertiaryContainer
                                : _ClassicPalette.navySoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                Container(
                  decoration: BoxDecoration(
                    color: panelBg,
                    border: Border(
                      bottom: BorderSide(color: borderColor, width: 1),
                    ),
                    boxShadow: isDark
                        ? null
                        : const [
                            BoxShadow(
                              color: Color(0x0A0E1116),
                              blurRadius: 10,
                              offset: Offset(0, 3),
                            ),
                          ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (hasRoutes) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                          child: Text(
                            'SELECT ROUTE',
                            style: textTheme.labelSmall?.copyWith(
                              color: mutedText,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 44,
                          child: ListView.separated(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            scrollDirection: Axis.horizontal,
                            itemCount: state.routes.length,
                            separatorBuilder: (_, _) => const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final route = state.routes[index];
                              final isSelected =
                                  route.id == state.selectedRouteId;
                              return ChoiceChip(
                                key: ValueKey('route-chip-${route.id}'),
                                label: Text(
                                  '${route.origin} → ${route.destination}',
                                ),
                                selected: isSelected,
                                showCheckmark: false,
                                backgroundColor: isDark
                                    ? colorScheme.surfaceContainerHighest
                                    : _ClassicPalette.ivory,
                                selectedColor: isDark
                                    ? colorScheme.primary
                                    : _ClassicPalette.navySoft,
                                side: BorderSide(
                                  color: isSelected
                                      ? (isDark
                                          ? colorScheme.primary
                                          : _ClassicPalette.navySoft)
                                      : borderColor,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                labelStyle: textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? (isDark
                                          ? colorScheme.onPrimary
                                          : Colors.white)
                                      : (isDark
                                          ? colorScheme.onSurface
                                          : _ClassicPalette.ink),
                                ),
                                onSelected: (_) => context
                                    .read<TripListBloc>()
                                    .add(SelectRoute(route.id)),
                              );
                            },
                          ),
                        ),
                      ],
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'TRAVEL DATE (IST)',
                              style: textTheme.labelSmall?.copyWith(
                                color: mutedText,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? colorScheme.surfaceContainerHighest
                                    : _ClassicPalette.goldBg,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                formatIstShortDate(state.selectedDateIst),
                                style: textTheme.labelSmall?.copyWith(
                                  color: isDark
                                      ? colorScheme.primary
                                      : _ClassicPalette.navySoft,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.2,
                                ),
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
                              key: ValueKey(
                                'date-chip-${formatIstDateKey(date)}',
                              ),
                              selected: isSelected,
                              showCheckmark: false,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 6,
                              ),
                              backgroundColor: isDark
                                  ? colorScheme.surfaceContainerHighest
                                  : _ClassicPalette.ivory,
                              selectedColor: isDark
                                  ? colorScheme.primary
                                  : _ClassicPalette.navySoft,
                              side: BorderSide(
                                color: isSelected
                                    ? (isDark
                                        ? colorScheme.primary
                                        : _ClassicPalette.navySoft)
                                    : borderColor,
                                width: isSelected ? 1.2 : 1,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              label: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    labelTop,
                                    style: textTheme.labelSmall?.copyWith(
                                      letterSpacing: 0.4,
                                      fontWeight: FontWeight.w500,
                                      color: isSelected
                                          ? (isDark
                                              ? colorScheme.onPrimary
                                              : Colors.white
                                                  .withValues(alpha: 0.85))
                                          : mutedText,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${date.day} ${istMonthShort(date)}',
                                    style: textTheme.labelLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: isSelected
                                          ? (isDark
                                              ? colorScheme.onPrimary
                                              : Colors.white)
                                          : (isDark
                                              ? colorScheme.onSurface
                                              : _ClassicPalette.ink),
                                    ),
                                  ),
                                ],
                              ),
                              onSelected: (_) => context
                                  .read<TripListBloc>()
                                  .add(SelectDate(date)),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final mutedText =
        isDark ? colorScheme.onSurfaceVariant : _ClassicPalette.stone;

    switch (state.status) {
      case TripListStatus.initial:
      case TripListStatus.loading:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(
                  strokeWidth: 2.8,
                  color: isDark ? colorScheme.primary : _ClassicPalette.navySoft,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Loading trips...',
                style: textTheme.bodyMedium?.copyWith(
                  color: mutedText,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );

      case TripListStatus.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark
                        ? colorScheme.errorContainer
                        : _ClassicPalette.crimsonBg,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: (isDark
                              ? colorScheme.error
                              : _ClassicPalette.crimson)
                          .withValues(alpha: 0.25),
                    ),
                  ),
                  child: Icon(
                    Icons.cloud_off_rounded,
                    size: 36,
                    color: isDark
                        ? colorScheme.onErrorContainer
                        : _ClassicPalette.crimson,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  state.errorMessage ??
                      'Something went wrong while loading trips.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge?.copyWith(
                    color: isDark
                        ? colorScheme.onSurface
                        : _ClassicPalette.ink,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  key: const ValueKey('trip-list-retry-button'),
                  onPressed: onRetry,
                  style: FilledButton.styleFrom(
                    backgroundColor:
                        isDark ? colorScheme.primary : _ClassicPalette.navySoft,
                    foregroundColor:
                        isDark ? colorScheme.onPrimary : Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        );

      case TripListStatus.empty:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark
                        ? colorScheme.surfaceContainerHighest
                        : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDark
                          ? colorScheme.outlineVariant
                          : _ClassicPalette.border,
                    ),
                  ),
                  child: Icon(
                    Icons.directions_bus_outlined,
                    size: 36,
                    color: mutedText,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'No trips scheduled for this date.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge?.copyWith(
                    color: isDark
                        ? colorScheme.onSurface
                        : _ClassicPalette.ink,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  key: const ValueKey('trip-list-empty-retry-button'),
                  onPressed: onRetry,
                  style: OutlinedButton.styleFrom(
                    foregroundColor:
                        isDark ? colorScheme.primary : _ClassicPalette.navySoft,
                    side: BorderSide(
                      color: isDark
                          ? colorScheme.outline
                          : _ClassicPalette.border,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        );

      case TripListStatus.loaded:
        final route = state.selectedRoute;
        final openCount = state.trips
            .where((t) => !t.hasDeparted(state.nowUtc) && !t.isFull)
            .length;

        return RefreshIndicator(
          color: isDark ? colorScheme.primary : _ClassicPalette.navySoft,
          onRefresh: onRefresh,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            itemCount: state.trips.length + 1,
            separatorBuilder: (_, index) =>
                SizedBox(height: index == 0 ? 10 : 12),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'DEPARTURES',
                        style: textTheme.labelSmall?.copyWith(
                          color: mutedText,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                      Text(
                        '${state.trips.length} trips • $openCount available',
                        style: textTheme.labelSmall?.copyWith(
                          color: mutedText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              }
              final trip = state.trips[index - 1];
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
