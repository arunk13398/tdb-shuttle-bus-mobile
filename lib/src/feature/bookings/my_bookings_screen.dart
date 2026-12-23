import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shuttle_bus/api/models.dart';
import 'package:shuttle_bus/core/ist.dart';
import 'package:shuttle_bus/l10n/app_localizations.dart';
import 'package:shuttle_bus/src/core/localization/locale_bloc.dart';
import 'package:shuttle_bus/src/widgets/custom_text_form_feild.dart';

import 'bloc/my_bookings_bloc.dart';
import 'widget/booking_card.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  static final RegExp _phonePattern = RegExp(r'^[6-9]\d{9}$');

  static const Color _navy = Color(0xFF0E1116);
  static const Color _gold = Color(0xFF0B64D9);
  static const Color _goldBg = Color(0xFFEDF4FC);
  static const Color _ivory = Color(0xFFF6F8FA);
  static const Color _border = Color(0xFFE3E6EC);
  static const Color _stone = Color(0xFF5A6270);
  static const Color _ink = Color(0xFF0E1116);
  static const Color _crimson = Color(0xFFB42318);
  static const Color _crimsonBg = Color(0xFFFEF3F2);

  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _lookup() {
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();
    context.read<MyBookingsBloc>().add(
          LookupBookings(_phoneController.text.trim()),
        );
  }

  Future<void> _confirmCancel(
    BuildContext context,
    BookingDetails details,
  ) async {
    final l10n = AppLocalizations.of(context);
    final localeCode = Localizations.localeOf(context).languageCode;
    final tripDate = istCalendarDate(details.trip.departureUtc);
    final routeLabel = localizedRouteLabel(details.route, l10n);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.cancelBookingTitle),
        content: Text(
          l10n.cancelBookingConfirm(
            details.booking.id,
            routeLabel,
            formatIstShortDateLocalized(tripDate, localeCode),
            formatIstTimeLocalized(details.trip.departureUtc, localeCode),
            details.booking.seats,
          ),
        ),
        actions: [
          TextButton(
            key: const ValueKey('cancel-dialog-keep'),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.keepBooking),
          ),
          FilledButton(
            key: const ValueKey('cancel-dialog-confirm'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(48, 48),
              backgroundColor: _crimson,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.cancelBooking),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    context.read<MyBookingsBloc>().add(
          CancelBookingRequested(details.booking.id),
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final textScaler = MediaQuery.textScalerOf(context);
    final toolbarHeight = math.max(64.0, textScaler.scale(22) + 36);

    final canvasColor = isDark ? colorScheme.surface : _ivory;
    final headerBg = isDark ? colorScheme.surfaceContainerLow : _navy;
    final headerFg = isDark ? colorScheme.onSurface : Colors.white;
    final panelBg = isDark ? colorScheme.surfaceContainerLow : Colors.white;
    final borderColor = isDark ? colorScheme.outlineVariant : _border;
    final mutedText = isDark ? colorScheme.onSurfaceVariant : _stone;
    final primaryText = isDark ? colorScheme.onSurface : _ink;

    return BlocConsumer<MyBookingsBloc, MyBookingsState>(
      listenWhen: (previous, current) =>
          previous.cancelErrorMessage != current.cancelErrorMessage ||
          previous.noticeMessage != current.noticeMessage,
      listener: (context, state) {
        final message = state.cancelErrorMessage ?? state.noticeMessage;
        if (message != null) {
          SemanticsService.sendAnnouncement(
            View.of(context),
            message,
            Directionality.of(context),
          );
        }
      },
      builder: (context, state) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              Navigator.of(context).pop(state.hasSeatChange);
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
              title: Text(
                l10n.myBookings,
                softWrap: true,
                style: textTheme.titleLarge?.copyWith(
                  color: headerFg,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(2),
                child: Container(
                  height: 2,
                  color: _gold.withValues(alpha: isDark ? 0.5 : 0.85),
                ),
              ),
            ),
            body: RefreshIndicator(
              color: isDark ? colorScheme.primary : _gold,
              onRefresh: () async {
                context.read<MyBookingsBloc>().add(const RefreshBookings());
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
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
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              l10n.myBookingsSubtitle,
                              style: textTheme.labelSmall?.copyWith(
                                color: mutedText,
                                letterSpacing: 0.4,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Semantics(
                                    label: l10n.mobileNumber,
                                    textField: true,
                                    child: CustomTextFormField(
                                      key: const ValueKey(
                                        'bookings-phone-field',
                                      ),
                                      controller: _phoneController,
                                      textInputType: TextInputType.phone,
                                      textInputAction: TextInputAction.search,
                                      onFieldSubmitted: (_) => _lookup(),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                        LengthLimitingTextInputFormatter(10),
                                      ],
                                      labelText: l10n.mobileNumber,
                                      hintText: l10n.mobileNumberHint,
                                      fillColor: isDark
                                          ? colorScheme.surface
                                          : _ivory,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 14,
                                      ),
                                      prefix: Icon(
                                        Icons.phone_outlined,
                                        size: 20,
                                        color: mutedText,
                                      ),
                                      borderDecoration: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide:
                                            BorderSide(color: borderColor),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide:
                                            BorderSide(color: borderColor),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                          color: isDark
                                              ? colorScheme.primary
                                              : _gold,
                                          width: 1.5,
                                        ),
                                      ),
                                      validator: (value) {
                                        final trimmed = value?.trim() ?? '';
                                        if (!_phonePattern.hasMatch(trimmed)) {
                                          return l10n.mobileNumberError;
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      minWidth: 48,
                                      minHeight: 48,
                                    ),
                                    child: FilledButton(
                                      key: const ValueKey(
                                        'bookings-lookup-button',
                                      ),
                                      onPressed: state.status ==
                                              MyBookingsStatus.loading
                                          ? null
                                          : _lookup,
                                      style: FilledButton.styleFrom(
                                        minimumSize: const Size(48, 48),
                                        backgroundColor: isDark
                                            ? colorScheme.primary
                                            : _gold,
                                        foregroundColor: isDark
                                            ? colorScheme.onPrimary
                                            : Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 18,
                                          vertical: 12,
                                        ),
                                      ),
                                      child: Text(l10n.find),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (state.cancelErrorMessage != null)
                    SliverToBoxAdapter(
                      child: Semantics(
                        container: true,
                        liveRegion: true,
                        child: Container(
                          key: const ValueKey('cancel-error-banner'),
                          margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                          decoration: BoxDecoration(
                            color: isDark
                                ? colorScheme.errorContainer
                                : _crimsonBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: (isDark ? colorScheme.error : _crimson)
                                  .withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline_rounded,
                                size: 20,
                                color: isDark
                                    ? colorScheme.onErrorContainer
                                    : _crimson,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  state.cancelErrorMessage!,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: isDark
                                        ? colorScheme.onErrorContainer
                                        : _crimson,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              IconButton(
                                constraints: const BoxConstraints(
                                  minWidth: 48,
                                  minHeight: 48,
                                ),
                                tooltip: l10n.dismissMessage,
                                onPressed: () => context
                                    .read<MyBookingsBloc>()
                                    .add(const DismissBookingsBanner()),
                                icon: Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: isDark
                                      ? colorScheme.onErrorContainer
                                      : _crimson,
                                ),
                              ),
                            ],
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
                          key: const ValueKey('bookings-notice-banner'),
                          margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                          decoration: BoxDecoration(
                            color: isDark
                                ? colorScheme.tertiaryContainer
                                : _goldBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _gold.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle_outline_rounded,
                                size: 20,
                                color: isDark
                                    ? colorScheme.onTertiaryContainer
                                    : _gold,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  state.noticeMessage!,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: isDark
                                        ? colorScheme.onTertiaryContainer
                                        : primaryText,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              IconButton(
                                constraints: const BoxConstraints(
                                  minWidth: 48,
                                  minHeight: 48,
                                ),
                                tooltip: l10n.dismissMessage,
                                onPressed: () => context
                                    .read<MyBookingsBloc>()
                                    .add(const DismissBookingsBanner()),
                                icon: Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: isDark
                                      ? colorScheme.onTertiaryContainer
                                      : _gold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ..._buildBodySlivers(
                    context,
                    state,
                    l10n,
                    isDark,
                    mutedText,
                    primaryText,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildBodySlivers(
    BuildContext context,
    MyBookingsState state,
    AppLocalizations l10n,
    bool isDark,
    Color mutedText,
    Color primaryText,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    switch (state.status) {
      case MyBookingsStatus.initial:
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
                          color: isDark ? colorScheme.outlineVariant : _border,
                        ),
                      ),
                      child: Icon(
                        Icons.confirmation_number_outlined,
                        size: 36,
                        color: mutedText,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.enterPhonePrompt,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyLarge?.copyWith(
                        color: primaryText,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ];

      case MyBookingsStatus.loading:
        return [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Semantics(
                  liveRegion: true,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 32,
                        height: 32,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.8,
                          color: isDark ? colorScheme.primary : _gold,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        l10n.loadingBookings,
                        style: textTheme.bodyMedium?.copyWith(color: mutedText),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ];

      case MyBookingsStatus.empty:
        return [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.inbox_outlined,
                      size: 44,
                      color: mutedText,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.noBookingsFound,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyLarge?.copyWith(
                        color: primaryText,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: () => context
                          .read<MyBookingsBloc>()
                          .add(const RefreshBookings()),
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: Text(l10n.retry),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ];

      case MyBookingsStatus.error:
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
                      Icon(
                        Icons.cloud_off_rounded,
                        size: 44,
                        color: isDark ? colorScheme.error : _crimson,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        state.errorMessage ?? l10n.unableToLoadBookings,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyLarge?.copyWith(color: primaryText),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        key: const ValueKey('bookings-retry-button'),
                        onPressed: () => context
                            .read<MyBookingsBloc>()
                            .add(const RefreshBookings()),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          backgroundColor: isDark ? colorScheme.primary : _gold,
                          foregroundColor:
                              isDark ? colorScheme.onPrimary : Colors.white,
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

      case MyBookingsStatus.loaded:
        return [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
            sliver: SliverList.separated(
              itemCount: state.bookings.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final details = state.bookings[index];
                final isCancelling =
                    state.cancellingIds.contains(details.booking.id);
                return BookingCard(
                  details: details,
                  nowUtc: state.nowUtc,
                  isCancelling: isCancelling,
                  onCancelTap: () => _confirmCancel(context, details),
                );
              },
            ),
          ),
        ];
    }
  }
}
