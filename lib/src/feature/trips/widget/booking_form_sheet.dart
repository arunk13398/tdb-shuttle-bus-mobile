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
import 'package:shuttle_bus/src/widgets/shimmer/shuttle_shimmers.dart';

import '../bloc/booking_bloc.dart';
import '../repo/trips_repo.dart';

/// Displays the booking form bottom sheet for [trip] on [route].
///
/// Returns the created [Booking] on success, or `null` if dismissed.
Future<Booking?> showBookingFormSheet({
  required BuildContext context,
  required ShuttleRoute route,
  required Trip trip,
  VoidCallback? onStaleAvailability,
}) {
  final repo = context.read<TripsRepo>();
  final isDark = Theme.of(context).brightness == Brightness.dark;

  return showModalBottomSheet<Booking>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: isDark
        ? Theme.of(context).colorScheme.surfaceContainerLow
        : const Color(0xFFF6F8FA),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => BlocProvider<BookingBloc>(
      create: (_) => BookingBloc(repo),
      child: BookingFormSheet(
        route: route,
        trip: trip,
        onStaleAvailability: onStaleAvailability,
      ),
    ),
  );
}

class BookingFormSheet extends StatefulWidget {
  const BookingFormSheet({
    super.key,
    required this.route,
    required this.trip,
    this.onStaleAvailability,
  });

  final ShuttleRoute route;
  final Trip trip;
  final VoidCallback? onStaleAvailability;

  @override
  State<BookingFormSheet> createState() => _BookingFormSheetState();
}

class _BookingFormSheetState extends State<BookingFormSheet> {
  static final RegExp _phonePattern = RegExp(r'^[6-9]\d{9}$');
  static const int _maxSeatsPerBooking = 6;

  static const Color _gold = Color(0xFF0B64D9);
  static const Color _border = Color(0xFFD9DEE7);
  static const Color _stone = Color(0xFF5A6270);
  static const Color _ink = Color(0xFF0E1116);
  static const Color _crimson = Color(0xFFB42318);
  static const Color _crimsonBg = Color(0xFFFEF3F2);

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  int _seats = 1;

  int get _maxAllowedSeats =>
      math.min(_maxSeatsPerBooking, widget.trip.remainingSeats);

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _notifyEdited() {
    if (!mounted) return;
    context.read<BookingBloc>().add(const BookingFormEdited());
  }

  void _decrementSeats() {
    if (_seats <= 1) return;
    setState(() => _seats--);
    _notifyEdited();
  }

  void _incrementSeats() {
    if (_seats >= _maxAllowedSeats) return;
    setState(() => _seats++);
    _notifyEdited();
  }

  void _submit() {
    final bloc = context.read<BookingBloc>();
    if (bloc.state.status == BookingFormStatus.submitting) return;

    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) return;
    if (_seats < 1 || _seats > _maxAllowedSeats) return;

    final request = BookingRequest(
      tripId: widget.trip.id,
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      seats: _seats,
    );
    bloc.add(SubmitBooking(request));
  }

  OutlineInputBorder _outlineBorder({
    required Color color,
    double width = 1,
  }) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final localeCode = Localizations.localeOf(context).languageCode;
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final tripDateIst = istCalendarDate(widget.trip.departureUtc);

    final mutedText = isDark ? colorScheme.onSurfaceVariant : _stone;
    final primaryText = isDark ? colorScheme.onSurface : _ink;
    final cardBorder = isDark ? colorScheme.outlineVariant : _border;

    return BlocConsumer<BookingBloc, BookingState>(
      listenWhen: (previous, current) =>
          previous.status != current.status || previous.error != current.error,
      listener: (context, state) {
        if (state.status == BookingFormStatus.success &&
            state.booking != null) {
          Navigator.of(context).pop(state.booking);
          return;
        }
        if (state.status == BookingFormStatus.failure && state.error != null) {
          final announcement =
              l10n.bookingFailedAnnouncement(state.error!.message);
          SemanticsService.sendAnnouncement(
            View.of(context),
            announcement,
            Directionality.of(context),
          );
        }
      },
      builder: (context, state) {
        final isSubmitting = state.status == BookingFormStatus.submitting;
        final error = state.error;
        final isStaleError = state.isStaleAvailability;
        final remainingAfterBooking =
            (widget.trip.remainingSeats - _seats).clamp(0, widget.trip.capacity);
        final ratioAfter = widget.trip.capacity == 0
            ? 0.0
            : remainingAfterBooking / widget.trip.capacity;
        final Color seatsBadgeBg;
        final Color seatsBadgeFg;
        if (ratioAfter <= 0.10) {
          seatsBadgeBg = isDark ? colorScheme.errorContainer : _crimsonBg;
          seatsBadgeFg = isDark ? colorScheme.onErrorContainer : _crimson;
        } else if (ratioAfter <= 0.50) {
          seatsBadgeBg = isDark
              ? const Color(0xFF78350F).withValues(alpha: 0.45)
              : const Color(0xFFFEF6E7);
          seatsBadgeFg = isDark
              ? const Color(0xFFFCD34D)
              : const Color(0xFFB45309);
        } else {
          seatsBadgeBg = isDark
              ? colorScheme.primaryContainer
              : const Color(0xFFEDF4FC);
          seatsBadgeFg = isDark ? colorScheme.onPrimaryContainer : _gold;
        }

        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            22 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.bookShuttleSeats,
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: primaryText,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.enterPilgrimDetails,
                    style: textTheme.bodySmall?.copyWith(color: mutedText),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? colorScheme.surface : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: cardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? colorScheme.primaryContainer
                                    : const Color(0xFFEDF4FC),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.directions_bus_rounded,
                                size: 18,
                                color: isDark
                                    ? colorScheme.onPrimaryContainer
                                    : _gold,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                localizedRouteLabel(widget.route, l10n),
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: primaryText,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Divider(height: 1, color: cardBorder),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              '${formatIstShortDateLocalized(tripDateIst, localeCode)} • '
                              '${formatIstTimeLocalized(widget.trip.departureUtc, localeCode)} '
                              '${l10n.istSuffix}',
                              style: textTheme.bodySmall?.copyWith(
                                color: mutedText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Semantics(
                              liveRegion: true,
                              child: Container(
                                key: const ValueKey('booking-remaining-badge'),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: seatsBadgeBg,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  l10n.seatsLeft(remainingAfterBooking),
                                  style: textTheme.labelSmall?.copyWith(
                                    color: seatsBadgeFg,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Semantics(
                    label: l10n.fullName,
                    textField: true,
                    child: CustomTextFormField(
                      key: const ValueKey('booking-name-field'),
                      controller: _nameController,
                      enabled: !isSubmitting,
                      onChanged: (_) => _notifyEdited(),
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      labelText: l10n.fullName,
                      hintText: l10n.fullNameHint,
                      fillColor: isDark ? colorScheme.surface : Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 15,
                      ),
                      prefix: Icon(
                        Icons.person_outline_rounded,
                        size: 20,
                        color: mutedText,
                      ),
                      borderDecoration: _outlineBorder(color: cardBorder),
                      enabledBorder: _outlineBorder(color: cardBorder),
                      focusedBorder: _outlineBorder(
                        color: isDark ? colorScheme.primary : _gold,
                        width: 1.5,
                      ),
                      validator: (value) {
                        final trimmed = value?.trim() ?? '';
                        if (trimmed.length < 2) {
                          return l10n.fullNameError;
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 4),
                  Semantics(
                    label: l10n.mobileNumber,
                    textField: true,
                    child: CustomTextFormField(
                      key: const ValueKey('booking-phone-field'),
                      controller: _phoneController,
                      enabled: !isSubmitting,
                      onChanged: (_) => _notifyEdited(),
                      textInputType: TextInputType.phone,
                      textInputAction: TextInputAction.done,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      labelText: l10n.mobileNumber,
                      hintText: l10n.mobileNumberHint,
                      fillColor: isDark ? colorScheme.surface : Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 15,
                      ),
                      prefix: Icon(
                        Icons.phone_outlined,
                        size: 20,
                        color: mutedText,
                      ),
                      borderDecoration: _outlineBorder(color: cardBorder),
                      enabledBorder: _outlineBorder(color: cardBorder),
                      focusedBorder: _outlineBorder(
                        color: isDark ? colorScheme.primary : _gold,
                        width: 1.5,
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
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? colorScheme.surface : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: cardBorder),
                    ),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              l10n.seats,
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: primaryText,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.maxSeatsForTrip(_maxAllowedSeats),
                              style: textTheme.bodySmall?.copyWith(
                                color: mutedText,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              l10n.seatsLeftAfterBooking(remainingAfterBooking),
                              key: const ValueKey('booking-remaining-caption'),
                              style: textTheme.labelSmall?.copyWith(
                                color: seatsBadgeFg,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: isDark
                                ? colorScheme.surfaceContainerHighest
                                : const Color(0xFFF6F8FA),
                            border: Border.all(color: cardBorder),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                key: const ValueKey('seats-decrement'),
                                constraints: const BoxConstraints(
                                  minWidth: 48,
                                  minHeight: 48,
                                ),
                                tooltip: l10n.decreaseSeats,
                                onPressed: isSubmitting || _seats <= 1
                                    ? null
                                    : _decrementSeats,
                                icon: const Icon(Icons.remove_rounded),
                              ),
                              Semantics(
                                liveRegion: true,
                                label: l10n.selectedSeatsCount(_seats),
                                child: ExcludeSemantics(
                                  child: ConstrainedBox(
                                    constraints:
                                        const BoxConstraints(minWidth: 32),
                                    child: Text(
                                      '$_seats',
                                      key: const ValueKey('seats-count'),
                                      textAlign: TextAlign.center,
                                      style: textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: primaryText,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              IconButton(
                                key: const ValueKey('seats-increment'),
                                constraints: const BoxConstraints(
                                  minWidth: 48,
                                  minHeight: 48,
                                ),
                                tooltip: l10n.increaseSeats,
                                onPressed:
                                    isSubmitting || _seats >= _maxAllowedSeats
                                        ? null
                                        : _incrementSeats,
                                icon: const Icon(Icons.add_rounded),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (state.status == BookingFormStatus.failure &&
                      error != null) ...[
                    const SizedBox(height: 16),
                    Semantics(
                      container: true,
                      liveRegion: true,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color:
                              isDark ? colorScheme.errorContainer : _crimsonBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: (isDark ? colorScheme.error : _crimson)
                                .withValues(alpha: 0.3),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              error.message,
                              style: textTheme.bodyMedium?.copyWith(
                                color: isDark
                                    ? colorScheme.onErrorContainer
                                    : _crimson,
                              ),
                            ),
                            if (state.editedAfterFailure) ...[
                              const SizedBox(height: 4),
                              Text(
                                l10n.editedAfterFailureNote,
                                key: const ValueKey(
                                  'edited-after-failure-note',
                                ),
                                style: textTheme.bodySmall?.copyWith(
                                  color: isDark
                                      ? colorScheme.onErrorContainer
                                      : _crimson.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                OutlinedButton.icon(
                                  key: const ValueKey('booking-retry-button'),
                                  onPressed: isSubmitting ? null : _submit,
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(48, 48),
                                    foregroundColor: isDark
                                        ? colorScheme.onErrorContainer
                                        : _crimson,
                                    side: BorderSide(
                                      color: isDark
                                          ? colorScheme.error
                                          : _crimson,
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.refresh_rounded,
                                    size: 18,
                                  ),
                                  label: Text(l10n.retry),
                                ),
                                if (isStaleError &&
                                    widget.onStaleAvailability != null)
                                  TextButton(
                                    style: TextButton.styleFrom(
                                      minimumSize: const Size(48, 48),
                                    ),
                                    onPressed: () {
                                      widget.onStaleAvailability!();
                                      Navigator.of(context).pop();
                                    },
                                    child: Text(l10n.refreshTrips),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    key: const ValueKey('confirm-booking-button'),
                    onPressed: isSubmitting ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: isDark ? colorScheme.primary : _gold,
                      foregroundColor:
                          isDark ? colorScheme.onPrimary : Colors.white,
                      minimumSize: const Size.fromHeight(52),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: isSubmitting
                        ? ShimmerProgressBar(
                            width: 140,
                            height: 6,
                            baseColor: Colors.white.withValues(alpha: 0.45),
                            highlightColor: Colors.white,
                          )
                        : Text(
                            l10n.confirmBooking(_seats),
                            textAlign: TextAlign.center,
                            style: textTheme.titleSmall?.copyWith(
                              color: isDark
                                  ? colorScheme.onPrimary
                                  : Colors.white,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
