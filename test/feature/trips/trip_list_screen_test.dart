import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shuttle_bus/api/api_exception.dart';
import 'package:shuttle_bus/api/mock_shuttle_api.dart';
import 'package:shuttle_bus/api/models.dart';
import 'package:shuttle_bus/api/shuttle_api.dart';
import 'package:shuttle_bus/l10n/app_localizations.dart';
import 'package:shuttle_bus/src/core/localization/locale_bloc.dart';
import 'package:shuttle_bus/src/feature/trips/bloc/trip_list_bloc.dart';
import 'package:shuttle_bus/src/feature/trips/repo/i_trips.dart';
import 'package:shuttle_bus/src/feature/trips/repo/trips_repo.dart';
import 'package:shuttle_bus/src/feature/trips/trip_list_screen.dart';
import 'package:shuttle_bus/src/feature/trips/widget/booking_form_sheet.dart';

class _ControlledShuttleApi implements ShuttleApi {
  _ControlledShuttleApi({
    required this.routes,
    required this.tripsByRoute,
  });

  final List<ShuttleRoute> routes;
  final Map<String, List<Trip>> tripsByRoute;
  int createBookingCalls = 0;
  bool shouldFailNextTrips = false;
  Completer<List<Trip>>? pendingTrips;

  @override
  Future<List<ShuttleRoute>> getRoutes() async => routes;

  @override
  Future<List<Trip>> getTrips(String routeId, DateTime date) async {
    if (pendingTrips != null) {
      return pendingTrips!.future;
    }
    if (shouldFailNextTrips) {
      shouldFailNextTrips = false;
      throw const NetworkException('Failed to fetch trips');
    }
    return tripsByRoute[routeId] ?? const [];
  }

  @override
  Future<Booking> createBooking(BookingRequest request) async {
    createBookingCalls++;
    return Booking(
      id: 'BKG-TEST',
      tripId: request.tripId,
      name: request.name,
      phone: request.phone,
      seats: request.seats,
      status: BookingStatus.confirmed,
    );
  }

  @override
  Future<List<BookingDetails>> getBookings(String phone) async => const [];

  @override
  Future<Booking> cancelBooking(String bookingId) async {
    throw BookingNotFoundException(bookingId);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  // 2026-12-23 07:00 IST == 2026-12-23 01:30 UTC
  final nowUtc = DateTime.utc(2026, 12, 23, 1, 30);

  Widget buildTestApp(ShuttleApi api) {
    final tripsRepo = ITrips(api);
    return RepositoryProvider<TripsRepo>.value(
      value: tripsRepo,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<LocaleBloc>(create: (_) => LocaleBloc()),
          BlocProvider<TripListBloc>(
            create: (_) => TripListBloc(tripsRepo, clock: () => nowUtc)
              ..add(const InitializeTripList()),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: TripListScreen(),
        ),
      ),
    );
  }

  MockShuttleApi createMockApi() {
    return MockShuttleApi(
      random: Random(7),
      failureRate: 0,
      minDelay: Duration.zero,
      maxDelay: Duration.zero,
      clock: () => nowUtc,
    );
  }

  group('TripListScreen & BookingFormSheet', () {
    testWidgets('booking 3 seats on a trip with 10 remaining shows 7 remaining',
        (tester) async {
      final api = createMockApi();
      await tester.pumpWidget(buildTestApp(api));
      await tester.pumpAndSettle();

      const tripId = 'NLK-PMB_2026-12-23_1200';
      final cardFinder = find.byKey(const ValueKey('trip-card-$tripId'));
      await tester.scrollUntilVisible(
        cardFinder,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: cardFinder, matching: find.text('10 seats left')),
        findsOneWidget,
      );

      await tester.tap(cardFinder);
      await tester.pumpAndSettle();
      expect(find.byType(BookingFormSheet), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('booking-name-field')),
        'Ayyappa Pilgrim',
      );
      await tester.enterText(
        find.byKey(const ValueKey('booking-phone-field')),
        '9876543210',
      );

      // Increase seats from 1 -> 3.
      final increment = find.byKey(const ValueKey('seats-increment'));
      await tester.tap(increment);
      await tester.tap(increment);
      await tester.pump();
      expect(find.text('3'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('confirm-booking-button')));
      await tester.pumpAndSettle();

      expect(find.byType(BookingFormSheet), findsNothing);
      expect(
        find.descendant(of: cardFinder, matching: find.text('7 seats left')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: cardFinder,
          matching: find.text('7 of 40 seats available'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('form does not allow more seats than remain', (tester) async {
      final api = _ControlledShuttleApi(
        routes: const [
          ShuttleRoute(id: 'NLK-PMB', origin: 'Nilakkal', destination: 'Pamba'),
        ],
        tripsByRoute: {
          'NLK-PMB': [
            Trip(
              id: 'T-2-LEFT',
              routeId: 'NLK-PMB',
              departureUtc: DateTime.utc(2026, 12, 23, 6, 30),
              capacity: 40,
              remainingSeats: 2,
            ),
          ],
        },
      );

      await tester.pumpWidget(buildTestApp(api));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('trip-card-T-2-LEFT')));
      await tester.pumpAndSettle();

      expect(find.text('Max 2 seats for this trip'), findsOneWidget);

      final increment = find.byKey(const ValueKey('seats-increment'));
      await tester.tap(increment);
      await tester.pump();
      expect(find.text('2'), findsOneWidget);

      // Button must now be disabled so tapping does not exceed 2.
      final iconButton = tester.widget<IconButton>(increment);
      expect(iconButton.onPressed, isNull);
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('validates name and phone before sending booking request',
        (tester) async {
      final api = _ControlledShuttleApi(
        routes: const [
          ShuttleRoute(id: 'NLK-PMB', origin: 'Nilakkal', destination: 'Pamba'),
        ],
        tripsByRoute: {
          'NLK-PMB': [
            Trip(
              id: 'T-VAL',
              routeId: 'NLK-PMB',
              departureUtc: DateTime.utc(2026, 12, 23, 6, 30),
              capacity: 40,
              remainingSeats: 10,
            ),
          ],
        },
      );

      await tester.pumpWidget(buildTestApp(api));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('trip-card-T-VAL')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('booking-name-field')),
        ' A ',
      );
      await tester.enterText(
        find.byKey(const ValueKey('booking-phone-field')),
        '5123456789',
      );
      await tester.tap(find.byKey(const ValueKey('confirm-booking-button')));
      await tester.pump();

      expect(find.text('Enter at least 2 characters.'), findsOneWidget);
      expect(
        find.text('Enter a valid 10-digit mobile number starting with 6-9.'),
        findsOneWidget,
      );
      expect(api.createBookingCalls, 0);
    });

    testWidgets('full and departed trips cannot be booked', (tester) async {
      final api = createMockApi();
      await tester.pumpWidget(buildTestApp(api));
      await tester.pumpAndSettle();

      final departedCard =
          find.byKey(const ValueKey('trip-card-NLK-PMB_2026-12-23_0000'));
      expect(
        find.descendant(of: departedCard, matching: find.text('Departed')),
        findsOneWidget,
      );
      await tester.tap(departedCard);
      await tester.pumpAndSettle();
      expect(find.byType(BookingFormSheet), findsNothing);

      final fullCard =
          find.byKey(const ValueKey('trip-card-NLK-PMB_2026-12-23_0900'));
      await tester.scrollUntilVisible(
        fullCard,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: fullCard, matching: find.text('Full')),
        findsOneWidget,
      );
      await tester.tap(fullCard);
      await tester.pumpAndSettle();
      expect(find.byType(BookingFormSheet), findsNothing);
    });

    testWidgets('shows loading, error with Retry, and empty states',
        (tester) async {
      final pending = Completer<List<Trip>>();
      final api = _ControlledShuttleApi(
        routes: const [
          ShuttleRoute(id: 'NLK-PMB', origin: 'Nilakkal', destination: 'Pamba'),
        ],
        tripsByRoute: {},
      )..pendingTrips = pending;

      await tester.pumpWidget(buildTestApp(api));
      await tester.pump();
      expect(find.text('Loading trips...'), findsOneWidget);

      // Complete with empty list -> empty state.
      pending.complete(const []);
      api.pendingTrips = null;
      await tester.pumpAndSettle();
      expect(find.text('No trips scheduled for this date.'), findsOneWidget);

      // Trigger error state on retry -> error + Retry button.
      api.shouldFailNextTrips = true;
      await tester.tap(
        find.byKey(const ValueKey('trip-list-empty-retry-button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Failed to fetch trips'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('trip-list-retry-button')),
        findsOneWidget,
      );

      // Tap Retry again -> recovers cleanly.
      api.tripsByRoute['NLK-PMB'] = [
        Trip(
          id: 'T-RECOVERED',
          routeId: 'NLK-PMB',
          departureUtc: DateTime.utc(2026, 12, 23, 6, 30),
          capacity: 40,
          remainingSeats: 10,
        ),
      ];
      await tester.tap(find.byKey(const ValueKey('trip-list-retry-button')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('trip-card-T-RECOVERED')),
        findsOneWidget,
      );
    });
  });
}
