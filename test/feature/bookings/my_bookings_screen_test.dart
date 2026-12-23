import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shuttle_bus/api/api_exception.dart';
import 'package:shuttle_bus/api/models.dart';
import 'package:shuttle_bus/api/shuttle_api.dart';
import 'package:shuttle_bus/l10n/app_localizations.dart';
import 'package:shuttle_bus/src/feature/bookings/bloc/my_bookings_bloc.dart';
import 'package:shuttle_bus/src/feature/bookings/my_bookings_screen.dart';
import 'package:shuttle_bus/src/feature/bookings/repo/i_bookings.dart';

class _FakeBookingsApi implements ShuttleApi {
  _FakeBookingsApi({
    required this.bookings,
    this.onCancel,
  });

  List<BookingDetails> bookings;
  Future<Booking> Function(String bookingId)? onCancel;
  int getBookingsCalls = 0;

  @override
  Future<List<ShuttleRoute>> getRoutes() async => const [];

  @override
  Future<List<Trip>> getTrips(String routeId, DateTime date) async => const [];

  @override
  Future<Booking> createBooking(BookingRequest request) async {
    throw TripNotFoundException(request.tripId);
  }

  @override
  Future<List<BookingDetails>> getBookings(String phone) async {
    getBookingsCalls++;
    return bookings
        .where((d) => d.booking.phone == phone.trim())
        .toList(growable: false);
  }

  @override
  Future<Booking> cancelBooking(String bookingId) async {
    if (onCancel != null) {
      return onCancel!(bookingId);
    }
    final index = bookings.indexWhere((d) => d.booking.id == bookingId);
    if (index == -1) throw BookingNotFoundException(bookingId);
    final item = bookings[index];
    final cancelled = item.booking.copyWith(status: BookingStatus.cancelled);
    bookings = List<BookingDetails>.from(bookings)
      ..[index] = BookingDetails(
        booking: cancelled,
        trip: item.trip.copyWith(
          remainingSeats: item.trip.remainingSeats + item.booking.seats,
        ),
        route: item.route,
      );
    return cancelled;
  }
}

void main() {
  // 2026-12-23 07:00 IST == 2026-12-23 01:30 UTC
  final nowUtc = DateTime.utc(2026, 12, 23, 1, 30);
  const route = ShuttleRoute(
    id: 'NLK-PMB',
    origin: 'Nilakkal',
    destination: 'Pamba',
  );
  // 2026-12-23 12:00 IST == 2026-12-23 06:30 UTC
  final upcomingTrip = Trip(
    id: 'NLK-PMB_2026-12-23_1200',
    routeId: 'NLK-PMB',
    departureUtc: DateTime.utc(2026, 12, 23, 6, 30),
    capacity: 40,
    remainingSeats: 7,
  );
  // 2026-12-23 00:00 IST == 2026-12-22 18:30 UTC (departed relative to nowUtc)
  final departedTrip = Trip(
    id: 'NLK-PMB_2026-12-23_0000',
    routeId: 'NLK-PMB',
    departureUtc: DateTime.utc(2026, 12, 22, 18, 30),
    capacity: 40,
    remainingSeats: 18,
  );

  BookingDetails makeUpcoming() => BookingDetails(
        booking: const Booking(
          id: 'BKG-0001',
          tripId: 'NLK-PMB_2026-12-23_1200',
          name: 'Ayyappa Dev',
          phone: '9876543210',
          seats: 3,
          status: BookingStatus.confirmed,
        ),
        trip: upcomingTrip,
        route: route,
      );

  BookingDetails makeDeparted() => BookingDetails(
        booking: const Booking(
          id: 'BKG-0002',
          tripId: 'NLK-PMB_2026-12-23_0000',
          name: 'Early Pilgrim',
          phone: '9876543210',
          seats: 2,
          status: BookingStatus.confirmed,
        ),
        trip: departedTrip,
        route: route,
      );

  Widget buildApp(ShuttleApi api) {
    return BlocProvider<MyBookingsBloc>(
      create: (_) => MyBookingsBloc(IBookings(api), clock: () => nowUtc),
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MyBookingsScreen(),
      ),
    );
  }

  Future<void> lookupPhone(WidgetTester tester, String phone) async {
    await tester.enterText(
      find.byKey(const ValueKey('bookings-phone-field')),
      phone,
    );
    await tester.tap(find.byKey(const ValueKey('bookings-lookup-button')));
    await tester.pumpAndSettle();
  }

  group('MyBookingsScreen', () {
    testWidgets('shows route, IST date, IST time, seats, and status on lookup',
        (tester) async {
      final api = _FakeBookingsApi(bookings: [makeUpcoming()]);
      await tester.pumpWidget(buildApp(api));

      await lookupPhone(tester, '9876543210');

      expect(find.text('BKG-0001'), findsOneWidget);
      expect(find.text('Nilakkal → Pamba'), findsOneWidget);
      expect(find.text('Wed, 23 Dec • 12:00 PM IST'), findsOneWidget);
      expect(find.text('3 seats'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('booking-status-BKG-0001')),
          matching: find.text('Confirmed'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('rejects invalid phone number before calling API',
        (tester) async {
      final api = _FakeBookingsApi(bookings: const []);
      await tester.pumpWidget(buildApp(api));

      await lookupPhone(tester, '5123456789');

      expect(
        find.text('Enter a valid 10-digit mobile number starting with 6-9.'),
        findsOneWidget,
      );
      expect(api.getBookingsCalls, 0);
    });

    testWidgets(
        'optimistically shows Cancelled immediately and reverts on API failure',
        (tester) async {
      final cancelCompleter = Completer<Booking>();
      final api = _FakeBookingsApi(
        bookings: [makeUpcoming()],
        onCancel: (_) => cancelCompleter.future,
      );

      await tester.pumpWidget(buildApp(api));
      await lookupPhone(tester, '9876543210');

      // Tap Cancel Booking and confirm in dialog.
      await tester.tap(find.byKey(const ValueKey('cancel-booking-BKG-0001')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('cancel-dialog-confirm')));
      await tester.pump();
      await tester.pump();

      // Immediately shows Cancelled BEFORE cancelCompleter finishes.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('booking-status-BKG-0001')),
          matching: find.text('Cancelled'),
        ),
        findsOneWidget,
      );

      // Fail the API call -> must revert back to Confirmed and show error.
      cancelCompleter.completeError(
        const NetworkException('Could not cancel booking.'),
      );
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byKey(const ValueKey('booking-status-BKG-0001')),
          matching: find.text('Confirmed'),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('cancel-error-banner')),
        findsOneWidget,
      );
      expect(find.text('Could not cancel booking.'), findsOneWidget);
    });

    testWidgets('refreshes to true Cancelled state after lost cancel response',
        (tester) async {
      final upcoming = makeUpcoming();
      final api = _FakeBookingsApi(bookings: [upcoming]);
      api.onCancel = (id) async {
        // Server cancels the booking, then the response is lost!
        api.bookings = [
          BookingDetails(
            booking: upcoming.booking.copyWith(status: BookingStatus.cancelled),
            trip: upcoming.trip.copyWith(remainingSeats: 10),
            route: upcoming.route,
          ),
        ];
        throw const NetworkException('Connection dropped after cancel');
      };

      await tester.pumpWidget(buildApp(api));
      await lookupPhone(tester, '9876543210');

      await tester.tap(find.byKey(const ValueKey('cancel-booking-BKG-0001')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('cancel-dialog-confirm')));
      await tester.pumpAndSettle();

      // Reconciled via getBookings -> shows true server Cancelled state.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('booking-status-BKG-0001')),
          matching: find.text('Cancelled'),
        ),
        findsOneWidget,
      );
      expect(
        find.text('Booking BKG-0001 was cancelled on the server.'),
        findsOneWidget,
      );
    });

    testWidgets(
        'departed booking has no active cancel action and shows visible reason',
        (tester) async {
      final api = _FakeBookingsApi(bookings: [makeDeparted()]);
      await tester.pumpWidget(buildApp(api));

      await lookupPhone(tester, '9876543210');

      expect(find.text('Departed'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('cancel-booking-BKG-0002')),
        findsNothing,
      );
      expect(
        find.text('Trip has already departed and can no longer be cancelled.'),
        findsOneWidget,
      );
    });
  });
}
