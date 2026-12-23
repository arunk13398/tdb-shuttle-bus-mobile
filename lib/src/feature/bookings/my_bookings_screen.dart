import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shuttle_bus/api/models.dart';
import 'package:shuttle_bus/core/ist.dart';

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
    final tripDate = istCalendarDate(details.trip.departureUtc);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel Booking?'),
        content: Text(
          'Cancel booking ${details.booking.id} for '
          '${details.route.origin} → ${details.route.destination} on '
          '${formatIstShortDate(tripDate)} at '
          '${formatIstTime12Hour(details.trip.departureUtc)} IST '
          '(${details.booking.seats} '
          '${details.booking.seats == 1 ? 'seat' : 'seats'})?',
        ),
        actions: [
          TextButton(
            key: const ValueKey('cancel-dialog-keep'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep Booking'),
          ),
          FilledButton(
            key: const ValueKey('cancel-dialog-confirm'),
            style: FilledButton.styleFrom(
              backgroundColor: _crimson,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Cancel Booking'),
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
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final canvasColor = isDark ? colorScheme.surface : _ivory;
    final headerBg = isDark ? colorScheme.surfaceContainerLow : _navy;
    final headerFg = isDark ? colorScheme.onSurface : Colors.white;
    final panelBg = isDark ? colorScheme.surfaceContainerLow : Colors.white;
    final borderColor = isDark ? colorScheme.outlineVariant : _border;
    final mutedText = isDark ? colorScheme.onSurfaceVariant : _stone;
    final primaryText = isDark ? colorScheme.onSurface : _ink;

    return BlocBuilder<MyBookingsBloc, MyBookingsState>(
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
              toolbarHeight: 64,
              elevation: 0,
              scrolledUnderElevation: 0,
              backgroundColor: headerBg,
              foregroundColor: headerFg,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'My Bookings',
                    style: textTheme.titleLarge?.copyWith(
                      color: headerFg,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                  Text(
                    'Lookup & manage reservations • IST',
                    style: textTheme.labelSmall?.copyWith(
                      color: isDark
                          ? colorScheme.onSurfaceVariant
                          : Colors.white.withValues(alpha: 0.78),
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(2),
                child: Container(
                  height: 2,
                  color: _gold.withValues(alpha: isDark ? 0.5 : 0.85),
                ),
              ),
            ),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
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
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextFormField(
                            key: const ValueKey('bookings-phone-field'),
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.search,
                            onFieldSubmitted: (_) => _lookup(),
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            decoration: InputDecoration(
                              labelText: 'Mobile Number',
                              hintText: '10-digit number (6-9)',
                              filled: true,
                              fillColor: isDark ? colorScheme.surface : _ivory,
                              prefixIcon: Icon(
                                Icons.phone_outlined,
                                size: 20,
                                color: mutedText,
                              ),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 14,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: isDark ? colorScheme.primary : _gold,
                                  width: 1.5,
                                ),
                              ),
                            ),
                            validator: (value) {
                              final trimmed = value?.trim() ?? '';
                              if (!_phonePattern.hasMatch(trimmed)) {
                                return 'Enter a valid 10-digit number starting with 6-9.';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          height: 48,
                          child: FilledButton(
                            key: const ValueKey('bookings-lookup-button'),
                            onPressed: state.status == MyBookingsStatus.loading
                                ? null
                                : _lookup,
                            style: FilledButton.styleFrom(
                              backgroundColor:
                                  isDark ? colorScheme.primary : _gold,
                              foregroundColor:
                                  isDark ? colorScheme.onPrimary : Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                              ),
                            ),
                            child: const Text('Find'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (state.cancelErrorMessage != null)
                  Container(
                    key: const ValueKey('cancel-error-banner'),
                    margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? colorScheme.errorContainer : _crimsonBg,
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
                          color:
                              isDark ? colorScheme.onErrorContainer : _crimson,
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
                          visualDensity: VisualDensity.compact,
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
                if (state.noticeMessage != null)
                  Container(
                    key: const ValueKey('bookings-notice-banner'),
                    margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? colorScheme.tertiaryContainer : _goldBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _gold.withValues(alpha: 0.45)),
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
                          visualDensity: VisualDensity.compact,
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
                Expanded(
                  child: _buildBody(context, state, isDark, mutedText, primaryText),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    MyBookingsState state,
    bool isDark,
    Color mutedText,
    Color primaryText,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    switch (state.status) {
      case MyBookingsStatus.initial:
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
                  'Enter your mobile number to view bookings.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge?.copyWith(
                    color: primaryText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );

      case MyBookingsStatus.loading:
        return Center(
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
                'Loading bookings...',
                style: textTheme.bodyMedium?.copyWith(color: mutedText),
              ),
            ],
          ),
        );

      case MyBookingsStatus.empty:
        return Center(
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
                  'No bookings found for this phone number.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge?.copyWith(
                    color: primaryText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () =>
                      context.read<MyBookingsBloc>().add(const RefreshBookings()),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        );

      case MyBookingsStatus.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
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
                  state.errorMessage ?? 'Unable to load bookings.',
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
                    backgroundColor: isDark ? colorScheme.primary : _gold,
                    foregroundColor:
                        isDark ? colorScheme.onPrimary : Colors.white,
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        );

      case MyBookingsStatus.loaded:
        return RefreshIndicator(
          color: isDark ? colorScheme.primary : _gold,
          onRefresh: () async {
            context.read<MyBookingsBloc>().add(const RefreshBookings());
          },
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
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
        );
    }
  }
}
