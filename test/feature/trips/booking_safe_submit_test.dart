import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shuttle_bus/api/api_exception.dart';
import 'package:shuttle_bus/api/models.dart';
import 'package:shuttle_bus/api/shuttle_api.dart';
import 'package:shuttle_bus/l10n/app_localizations.dart';
import 'package:shuttle_bus/src/feature/trips/bloc/booking_bloc.dart';
import 'package:shuttle_bus/src/feature/trips/repo/i_trips.dart';
import 'package:shuttle_bus/src/feature/trips/widget/booking_form_sheet.dart';

class _RecordingShuttleApi implements ShuttleApi {
  _RecordingShuttleApi({
    this.onCreateBooking,
    this.onGetBookings,
  });

  final Future<Booking> Function(BookingRequest request)? onCreateBooking;
  final Future<List<BookingDetails>> Function(String phone)? onGetBookings;
  final List<BookingRequest> receivedRequests = [];
  int getBookingsCalls = 0;

  @override
  Future<List<ShuttleRoute>> getRoutes() async => const [];

  @override
  Future<List<Trip>> getTrips(String routeId, DateTime date) async => const [];

  @override
  Future<Booking> createBooking(BookingRequest request) async {
    receivedRequests.add(request);
    if (onCreateBooking != null) {
      return onCreateBooking!(request);
    }
    return Booking(
      id: 'BKG-${receivedRequests.length}',
      tripId: request.tripId,
      name: request.name,
      phone: request.phone,
      seats: request.seats,
      status: BookingStatus.confirmed,
    );
  }

  @override
  Future<List<BookingDetails>> getBookings(String phone) async {
    getBookingsCalls++;
    if (onGetBookings != null) {
      return onGetBookings!(phone);
    }
    return const [];
  }

  @override
  Future<Booking> cancelBooking(String bookingId) async {
    throw BookingNotFoundException(bookingId);
  }
}

void main() {
  const route = ShuttleRoute(
    id: 'NLK-PMB',
    origin: 'Nilakkal',
    destination: 'Pamba',
  );
  final trip = Trip(
    id: 'NLK-PMB_2026-12-23_1200',
    routeId: 'NLK-PMB',
    departureUtc: DateTime.utc(2026, 12, 23, 6, 30),
    capacity: 40,
    remainingSeats: 10,
  );

  group('BookingBloc safe submit', () {
    test('ignores duplicate SubmitBooking events while in flight and after success',
        () async {
      final pending = Completer<Booking>();
      final api = _RecordingShuttleApi(
        onCreateBooking: (_) => pending.future,
      );
      var counter = 0;
      final bloc = BookingBloc(
        ITrips(api),
        requestIdGenerator: () => 'req-${++counter}',
      );

      final request = BookingRequest(
        tripId: trip.id,
        name: 'Slow Network Pilgrim',
        phone: '9876543210',
        seats: 2,
      );

      bloc.add(SubmitBooking(request));
      bloc.add(SubmitBooking(request));
      await Future<void>.delayed(Duration.zero);

      expect(api.receivedRequests, hasLength(1));
      expect(api.receivedRequests.single.requestId, 'req-1');

      pending.complete(
        Booking(
          id: 'BKG-1',
          tripId: trip.id,
          name: request.name,
          phone: request.phone,
          seats: request.seats,
          status: BookingStatus.confirmed,
        ),
      );
      await bloc.stream.firstWhere((s) => s.status == BookingFormStatus.success);

      // Even after success, a stray duplicate event must not create another booking.
      bloc.add(SubmitBooking(request));
      await Future<void>.delayed(Duration.zero);
      expect(api.receivedRequests, hasLength(1));
      await bloc.close();
    });

    test('reuses same requestId on retry after failure', () async {
      var attempt = 0;
      final api = _RecordingShuttleApi(
        onCreateBooking: (req) async {
          attempt++;
          if (attempt == 1) {
            throw const NetworkException('Dropped response');
          }
          return Booking(
            id: 'BKG-1',
            tripId: req.tripId,
            name: req.name,
            phone: req.phone,
            seats: req.seats,
            status: BookingStatus.confirmed,
          );
        },
      );
      var counter = 0;
      final bloc = BookingBloc(
        ITrips(api),
        requestIdGenerator: () => 'req-${++counter}',
      );

      final request = BookingRequest(
        tripId: trip.id,
        name: 'Retry Pilgrim',
        phone: '9876543210',
        seats: 3,
      );

      bloc.add(SubmitBooking(request));
      await bloc.stream.firstWhere((s) => s.status == BookingFormStatus.failure);

      bloc.add(SubmitBooking(request));
      await bloc.stream.firstWhere((s) => s.status == BookingFormStatus.success);

      expect(api.receivedRequests, hasLength(2));
      expect(api.receivedRequests[0].requestId, 'req-1');
      expect(api.receivedRequests[1].requestId, 'req-1');
      await bloc.close();
    });

    test('editing after lost response returns existing booking if server saved it',
        () async {
      final savedBooking = Booking(
        id: 'BKG-SAVED',
        tripId: trip.id,
        name: 'Ayyappa Dev',
        phone: '9876543210',
        seats: 2,
        status: BookingStatus.confirmed,
      );

      final api = _RecordingShuttleApi(
        onCreateBooking: (_) async {
          throw const NetworkException('Connection lost after save');
        },
        onGetBookings: (_) async => [
          BookingDetails(booking: savedBooking, trip: trip, route: route),
        ],
      );

      var counter = 0;
      final bloc = BookingBloc(
        ITrips(api),
        requestIdGenerator: () => 'req-${++counter}',
      );

      bloc.add(
        SubmitBooking(
          BookingRequest(
            tripId: trip.id,
            name: 'Ayyappa Dev',
            phone: '9876543210',
            seats: 2,
          ),
        ),
      );
      await bloc.stream.firstWhere((s) => s.status == BookingFormStatus.failure);

      // Pilgrim edits seats and submits again.
      bloc.add(const BookingFormEdited());
      bloc.add(
        SubmitBooking(
          BookingRequest(
            tripId: trip.id,
            name: 'Ayyappa Dev',
            phone: '9876543210',
            seats: 3,
          ),
        ),
      );

      final result = await bloc.stream
          .firstWhere((s) => s.status == BookingFormStatus.success);
      expect(api.getBookingsCalls, 1);
      expect(api.receivedRequests, hasLength(1));
      expect(result.booking, equals(savedBooking));
      await bloc.close();
    });

    test('editing after failed attempt rotates requestId when earlier did not save',
        () async {
      var attempt = 0;
      final api = _RecordingShuttleApi(
        onCreateBooking: (req) async {
          attempt++;
          if (attempt == 1) {
            throw const NetworkException('Offline before reaching server');
          }
          return Booking(
            id: 'BKG-NEW',
            tripId: req.tripId,
            name: req.name,
            phone: req.phone,
            seats: req.seats,
            status: BookingStatus.confirmed,
          );
        },
        onGetBookings: (_) async => const [],
      );

      var counter = 0;
      final bloc = BookingBloc(
        ITrips(api),
        requestIdGenerator: () => 'req-${++counter}',
      );

      bloc.add(
        SubmitBooking(
          BookingRequest(
            tripId: trip.id,
            name: 'Ayyappa Dev',
            phone: '9876543210',
            seats: 2,
          ),
        ),
      );
      await bloc.stream.firstWhere((s) => s.status == BookingFormStatus.failure);

      bloc.add(const BookingFormEdited());
      bloc.add(
        SubmitBooking(
          BookingRequest(
            tripId: trip.id,
            name: 'Ayyappa Dev',
            phone: '9876543210',
            seats: 3,
          ),
        ),
      );
      await bloc.stream.firstWhere((s) => s.status == BookingFormStatus.success);

      expect(api.getBookingsCalls, 1);
      expect(api.receivedRequests, hasLength(2));
      expect(api.receivedRequests[0].requestId, 'req-1');
      expect(api.receivedRequests[1].requestId, 'req-2');
      expect(api.receivedRequests[1].seats, 3);
      await bloc.close();
    });
  });

  group('BookingFormSheet safe submit (Widget)', () {
    testWidgets('double-tapping Confirm Booking creates only one booking',
        (tester) async {
      final pending = Completer<Booking>();
      final api = _RecordingShuttleApi(
        onCreateBooking: (_) => pending.future,
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: BlocProvider<BookingBloc>(
              create: (_) => BookingBloc(ITrips(api)),
              child: BookingFormSheet(route: route, trip: trip),
            ),
          ),
        ),
      );

      await tester.enterText(
        find.byKey(const ValueKey('booking-name-field')),
        'Double Tap Pilgrim',
      );
      await tester.enterText(
        find.byKey(const ValueKey('booking-phone-field')),
        '9876543210',
      );

      final button = find.byKey(const ValueKey('confirm-booking-button'));
      await tester.tap(button);
      await tester.tap(button, warnIfMissed: false);
      await tester.pump();

      // Button is disabled while request is in flight.
      expect(tester.widget<FilledButton>(button).onPressed, isNull);
      expect(api.receivedRequests, hasLength(1));

      pending.complete(
        Booking(
          id: 'BKG-ONCE',
          tripId: trip.id,
          name: 'Double Tap Pilgrim',
          phone: '9876543210',
          seats: 1,
          status: BookingStatus.confirmed,
        ),
      );
      await tester.pumpAndSettle();
      expect(api.receivedRequests, hasLength(1));
    });

    testWidgets('after failure the form keeps typed values and retry succeeds',
        (tester) async {
      var attempt = 0;
      final api = _RecordingShuttleApi(
        onCreateBooking: (req) async {
          attempt++;
          if (attempt == 1) {
            throw const NetworkException('Connection lost. Please retry.');
          }
          return Booking(
            id: 'BKG-RETRY-OK',
            tripId: req.tripId,
            name: req.name,
            phone: req.phone,
            seats: req.seats,
            status: BookingStatus.confirmed,
          );
        },
      );

      Booking? poppedBooking;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  poppedBooking = await showModalBottomSheet<Booking>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => BlocProvider<BookingBloc>(
                      create: (_) => BookingBloc(
                        ITrips(api),
                        requestIdGenerator: () => 'req-fixed-1',
                      ),
                      child: BookingFormSheet(route: route, trip: trip),
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('booking-name-field')),
        'Safe Retry Pilgrim',
      );
      await tester.enterText(
        find.byKey(const ValueKey('booking-phone-field')),
        '9876543210',
      );
      final increment = find.byKey(const ValueKey('seats-increment'));
      await tester.tap(increment);
      await tester.tap(increment);
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('confirm-booking-button')));
      await tester.pumpAndSettle();

      // Error shown, typed values preserved!
      expect(find.text('Connection lost. Please retry.'), findsOneWidget);
      expect(find.text('Safe Retry Pilgrim'), findsOneWidget);
      expect(find.text('9876543210'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);

      // Tap Retry -> reuses same requestId and succeeds!
      await tester.tap(find.byKey(const ValueKey('booking-retry-button')));
      await tester.pumpAndSettle();

      expect(poppedBooking?.id, 'BKG-RETRY-OK');
      expect(api.receivedRequests, hasLength(2));
      expect(api.receivedRequests[0].requestId, 'req-fixed-1');
      expect(api.receivedRequests[1].requestId, 'req-fixed-1');
    });
  });
}
