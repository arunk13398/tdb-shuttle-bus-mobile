import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shuttle_bus/api/models.dart';
import 'package:shuttle_bus/core/ist.dart';
import 'package:shuttle_bus/l10n/app_localizations.dart';
import 'package:shuttle_bus/src/core/localization/locale_bloc.dart';
import 'package:shuttle_bus/src/routing/deep_link_parser.dart';
import 'package:shuttle_bus/src/routing/route_path.dart';
import 'package:shuttle_bus/src/widgets/shimmer/shuttle_shimmers.dart';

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
  String? _successMessage;
  final FocusNode _successFocusNode = FocusNode(debugLabel: 'booking-success');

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
  void dispose() {
    _successFocusNode.dispose();
    super.dispose();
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

    final l10n = AppLocalizations.of(context);
    final link = buildTripsDeepLink(
      routeId: routeId,
      dateIst: state.selectedDateIst,
    ).toString();

    await Clipboard.setData(ClipboardData(text: link));
    if (!context.mounted) return;

    final message = l10n.linkCopied(link);
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      Directionality.of(context),
    );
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
                message,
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
    final l10n = AppLocalizations.of(context);

    final firstDate = state.availableDates.first;
    final lastDate = state.availableDates.last;
    final initialDate = state.selectedDateIst.isBefore(firstDate)
        ? firstDate
        : state.selectedDateIst.isAfter(lastDate)
            ? lastDate
            : state.selectedDateIst;

    final picked = await showDatePicker(
      context: context,
      initialDate:
          DateTime(initialDate.year, initialDate.month, initialDate.day),
      firstDate: DateTime(firstDate.year, firstDate.month, firstDate.day),
      lastDate: DateTime(lastDate.year, lastDate.month, lastDate.day),
      helpText: l10n.selectTravelDate,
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

    final l10n = AppLocalizations.of(context);
    final message = l10n.bookingConfirmed(booking.id, booking.seats);
    setState(() => _successMessage = message);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _successFocusNode.requestFocus();
      SemanticsService.sendAnnouncement(
        View.of(context),
        message,
        Directionality.of(context),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final localeCode = Localizations.localeOf(context).languageCode;
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final textScaler = MediaQuery.textScalerOf(context);
    final isLargeText = textScaler.scale(14) >= 20;
    final toolbarHeight = isLargeText
        ? math.max(68.0, textScaler.scale(22) + 38)
        : 72.0;

    final canvasColor = isDark ? colorScheme.surface : _ClassicPalette.ivory;
    final headerBg =
        isDark ? colorScheme.surfaceContainerLow : _ClassicPalette.navy;
    final headerFg = isDark ? colorScheme.onSurface : Colors.white;
    final headerSubFg = isDark
        ? colorScheme.onSurfaceVariant
        : const Color(0xFFA8B9D0);
    final panelBg = isDark ? colorScheme.surfaceContainerLow : Colors.white;
    final borderColor =
        isDark ? colorScheme.outlineVariant : _ClassicPalette.border;
    final mutedText =
        isDark ? colorScheme.onSurfaceVariant : _ClassicPalette.stone;

    Widget headerActionIcon({
      required Widget child,
      required bool isDark,
      bool enabled = true,
    }) {
      return Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: (isDark ? colorScheme.onSurface : Colors.white)
              .withValues(alpha: enabled ? 0.08 : 0.03),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: (isDark ? colorScheme.onSurface : Colors.white)
                .withValues(alpha: enabled ? 0.14 : 0.06),
          ),
        ),
        child: child,
      );
    }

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
              toolbarHeight: toolbarHeight,
              elevation: 0,
              scrolledUnderElevation: 0,
              backgroundColor: headerBg,
              foregroundColor: headerFg,
              centerTitle: false,
              titleSpacing: state.canGoBack ? 0 : 16,
              flexibleSpace: isDark
                  ? null
                  : const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF0E1116),
                            Color(0xFF141E30),
                          ],
                        ),
                      ),
                    ),
              leading: state.canGoBack
                  ? IconButton(
                      key: const ValueKey('trip-list-back-button'),
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      tooltip: l10n.previousSelection,
                      onPressed: () => context
                          .read<TripListBloc>()
                          .add(const RestorePreviousSelection()),
                      icon: const Icon(Icons.arrow_back_rounded),
                    )
                  : null,
              title: isLargeText
                  ? Text(
                      l10n.appTitle,
                      softWrap: true,
                      style: textTheme.titleLarge?.copyWith(
                        color: headerFg,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    )
                  : Row(
                      children: [
                        if (!state.canGoBack) ...[
                          Tooltip(
                            message: '${l10n.appTitle} • ${l10n.appSubtitle}',
                            preferBelow: true,
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: const Color(0xFF0B64D9)
                                    .withValues(alpha: 0.24),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFF3B82F6)
                                      .withValues(alpha: 0.45),
                                ),
                              ),
                              child: Icon(
                                Icons.directions_bus_rounded,
                                size: 18,
                                color:
                                    isDark ? colorScheme.primary : Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.appTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleMedium?.copyWith(
                                  color: headerFg,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18,
                                  letterSpacing: 0.1,
                                  height: 1.15,
                                ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                l10n.appSubtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.labelSmall?.copyWith(
                                  color: headerSubFg,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
              actions: [
                Semantics(
                  button: true,
                  label: l10n.switchLanguageLabel,
                  child: IconButton(
                    key: const ValueKey('toggle-language-button'),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    tooltip: l10n.switchLanguageLabel,
                    onPressed: () =>
                        context.read<LocaleBloc>().add(const ToggleLocale()),
                    icon: ExcludeSemantics(
                      child: headerActionIcon(
                        isDark: isDark,
                        child: Text(
                          l10n.languageButtonText,
                          textScaler: TextScaler.noScaling,
                          style: textTheme.labelMedium?.copyWith(
                            color: headerFg,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            height: 1.0,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  key: const ValueKey('copy-deep-link-button'),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  tooltip: l10n.copyLink,
                  onPressed: state.selectedRouteId == null
                      ? null
                      : () => _copyDeepLink(context, state),
                  icon: headerActionIcon(
                    isDark: isDark,
                    enabled: state.selectedRouteId != null,
                    child: const Icon(Icons.link_rounded, size: 18),
                  ),
                ),
                IconButton(
                  key: const ValueKey('open-bookings-button'),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  tooltip: l10n.myBookings,
                  onPressed: () => _openMyBookings(context),
                  icon: headerActionIcon(
                    isDark: isDark,
                    child: const Icon(
                      Icons.confirmation_number_outlined,
                      size: 18,
                    ),
                  ),
                ),
                IconButton(
                  key: const ValueKey('open-date-picker-button'),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  tooltip: l10n.pickDate,
                  onPressed: state.availableDates.isEmpty
                      ? null
                      : () => _openDatePicker(context, state),
                  icon: headerActionIcon(
                    isDark: isDark,
                    enabled: state.availableDates.isNotEmpty,
                    child: const Icon(Icons.calendar_month_outlined, size: 18),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(3),
                child: Container(
                  height: 3,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        _ClassicPalette.gold.withValues(alpha: isDark ? 0.5 : 0.8),
                        const Color(0xFF3B82F6),
                        _ClassicPalette.gold.withValues(alpha: isDark ? 0.5 : 0.8),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            body: RefreshIndicator(
              color: isDark ? colorScheme.primary : _ClassicPalette.navySoft,
              onRefresh: () async {
                context.read<TripListBloc>().add(const RefreshTrips());
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  if (_successMessage != null)
                    SliverToBoxAdapter(
                      child: Focus(
                        focusNode: _successFocusNode,
                        child: Semantics(
                          container: true,
                          liveRegion: true,
                          label: _successMessage,
                          child: Container(
                            key: const ValueKey('booking-success-banner'),
                            margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                            padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? colorScheme.primaryContainer
                                  : _ClassicPalette.navy,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _ClassicPalette.navySoft
                                    .withValues(alpha: 0.6),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 20,
                                  color: isDark
                                      ? colorScheme.onPrimaryContainer
                                      : const Color(0xFF60A5FA),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _successMessage!,
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: isDark
                                          ? colorScheme.onPrimaryContainer
                                          : Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  key: const ValueKey(
                                    'dismiss-success-button',
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 48,
                                    minHeight: 48,
                                  ),
                                  tooltip: l10n.dismissMessage,
                                  onPressed: () =>
                                      setState(() => _successMessage = null),
                                  icon: Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: isDark
                                        ? colorScheme.onPrimaryContainer
                                        : Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (state.noticeMessage != null)
                    SliverToBoxAdapter(
                      child: Semantics(
                        container: true,
                        liveRegion: true,
                        child: Container(
                          key: const ValueKey('deep-link-notice-banner'),
                          margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                          decoration: BoxDecoration(
                            color: isDark
                                ? colorScheme.tertiaryContainer
                                : _ClassicPalette.goldBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color:
                                  _ClassicPalette.gold.withValues(alpha: 0.45),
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
                                constraints: const BoxConstraints(
                                  minWidth: 48,
                                  minHeight: 48,
                                ),
                                tooltip: l10n.dismissMessage,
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
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: Container(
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
                          if (isLargeText)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                              child: Text(
                                l10n.appSubtitle,
                                style: textTheme.labelSmall?.copyWith(
                                  color: mutedText,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                          if (hasRoutes) ...[
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                              child: Text(
                                l10n.selectRoute,
                                style: textTheme.labelSmall?.copyWith(
                                  color: mutedText,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Row(
                                children: [
                                  for (int i = 0;
                                      i < state.routes.length;
                                      i++) ...[
                                    if (i > 0) const SizedBox(width: 8),
                                    _buildRouteChip(
                                      context: context,
                                      route: state.routes[i],
                                      isSelected: state.routes[i].id ==
                                          state.selectedRouteId,
                                      isDark: isDark,
                                      borderColor: borderColor,
                                      l10n: l10n,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  l10n.travelDateIst,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: mutedText,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.0,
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
                                    formatIstShortDateLocalized(
                                      state.selectedDateIst,
                                      localeCode,
                                    ),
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
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              children: [
                                for (int i = 0;
                                    i < state.availableDates.length;
                                    i++) ...[
                                  if (i > 0) const SizedBox(width: 8),
                                  _buildDateChip(
                                    context: context,
                                    date: state.availableDates[i],
                                    isToday: i == 0,
                                    isSelected: isSameCalendarDate(
                                      state.availableDates[i],
                                      state.selectedDateIst,
                                    ),
                                    isDark: isDark,
                                    borderColor: borderColor,
                                    mutedText: mutedText,
                                    localeCode: localeCode,
                                    l10n: l10n,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),
                  ..._buildBodySlivers(
                    context: context,
                    state: state,
                    l10n: l10n,
                    isDark: isDark,
                    mutedText: mutedText,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRouteChip({
    required BuildContext context,
    required ShuttleRoute route,
    required bool isSelected,
    required bool isDark,
    required Color borderColor,
    required AppLocalizations l10n,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      child: ChoiceChip(
        key: ValueKey('route-chip-${route.id}'),
        materialTapTargetSize: MaterialTapTargetSize.padded,
        label: Text(localizedRouteLabel(route, l10n)),
        selected: isSelected,
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        backgroundColor: isDark
            ? colorScheme.surfaceContainerHighest
            : _ClassicPalette.ivory,
        selectedColor:
            isDark ? colorScheme.primary : _ClassicPalette.navySoft,
        side: BorderSide(
          color: isSelected
              ? (isDark ? colorScheme.primary : _ClassicPalette.navySoft)
              : borderColor,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        labelStyle: textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: isSelected
              ? (isDark ? colorScheme.onPrimary : Colors.white)
              : (isDark ? colorScheme.onSurface : _ClassicPalette.ink),
        ),
        onSelected: (_) =>
            context.read<TripListBloc>().add(SelectRoute(route.id)),
      ),
    );
  }

  Widget _buildDateChip({
    required BuildContext context,
    required DateTime date,
    required bool isToday,
    required bool isSelected,
    required bool isDark,
    required Color borderColor,
    required Color mutedText,
    required String localeCode,
    required AppLocalizations l10n,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final labelTop = isToday
        ? l10n.today
        : formatIstWeekdayShortLocalized(date, localeCode);
    final labelBottom = formatIstDayMonthLocalized(date, localeCode);

    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      child: ChoiceChip(
        key: ValueKey('date-chip-${formatIstDateKey(date)}'),
        materialTapTargetSize: MaterialTapTargetSize.padded,
        selected: isSelected,
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        backgroundColor: isDark
            ? colorScheme.surfaceContainerHighest
            : _ClassicPalette.ivory,
        selectedColor:
            isDark ? colorScheme.primary : _ClassicPalette.navySoft,
        side: BorderSide(
          color: isSelected
              ? (isDark ? colorScheme.primary : _ClassicPalette.navySoft)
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
                letterSpacing: 0.3,
                fontWeight: FontWeight.w500,
                color: isSelected
                    ? (isDark
                        ? colorScheme.onPrimary
                        : Colors.white.withValues(alpha: 0.85))
                    : mutedText,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              labelBottom,
              style: textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: isSelected
                    ? (isDark ? colorScheme.onPrimary : Colors.white)
                    : (isDark ? colorScheme.onSurface : _ClassicPalette.ink),
              ),
            ),
          ],
        ),
        onSelected: (_) =>
            context.read<TripListBloc>().add(SelectDate(date)),
      ),
    );
  }

  List<Widget> _buildBodySlivers({
    required BuildContext context,
    required TripListState state,
    required AppLocalizations l10n,
    required bool isDark,
    required Color mutedText,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    switch (state.status) {
      case TripListStatus.initial:
      case TripListStatus.loading:
        return [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            sliver: SliverToBoxAdapter(
              child: TripListShimmer(label: l10n.loadingTrips),
            ),
          ),
        ];

      case TripListStatus.error:
        return [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Semantics(
                  liveRegion: true,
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
                        state.errorMessage ?? l10n.somethingWentWrongTrips,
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
                        onPressed: () => context
                            .read<TripListBloc>()
                            .add(const RetryLoadTrips()),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          backgroundColor: isDark
                              ? colorScheme.primary
                              : _ClassicPalette.navySoft,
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
                        label: Text(l10n.retry),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ];

      case TripListStatus.empty:
        return [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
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
                      l10n.noTripsScheduled,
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
                      onPressed: () => context
                          .read<TripListBloc>()
                          .add(const RetryLoadTrips()),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        foregroundColor: isDark
                            ? colorScheme.primary
                            : _ClassicPalette.navySoft,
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
                      label: Text(l10n.retry),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ];

      case TripListStatus.loaded:
        final route = state.selectedRoute;
        final openCount = state.trips
            .where((t) => !t.hasDeparted(state.nowUtc) && !t.isFull)
            .length;

        return [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            sliver: SliverList.separated(
              itemCount: state.trips.length + 1,
              separatorBuilder: (_, index) =>
                  SizedBox(height: index == 0 ? 10 : 12),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.departures,
                          style: textTheme.labelSmall?.copyWith(
                            color: mutedText,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                          ),
                        ),
                        Text(
                          l10n.tripsSummary(state.trips.length, openCount),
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
                  onTap:
                      route == null ? null : () => _onTripSelected(context, route, trip),
                );
              },
            ),
          ),
        ];
    }
  }
}
