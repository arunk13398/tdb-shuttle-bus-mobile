import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shuttle_bus/api/api_exception.dart';
import 'package:shuttle_bus/api/mock_shuttle_api.dart';
import 'package:shuttle_bus/api/models.dart';
import 'package:shuttle_bus/api/seed_data.dart';
import 'package:shuttle_bus/core/ist.dart';

class _ScriptedRandom implements Random {
  _ScriptedRandom(this._nextDoubleValue);

  double _nextDoubleValue;

  void setNextDouble(double value) {
    _nextDoubleValue = value;
  }

  @override
  bool nextBool() => false;

  @override
  double nextDouble() => _nextDoubleValue;

  @override
  int nextInt(int max) => 0;
}

void main() {
  // 2026-12-23 07:00 IST == 2026-12-23 01:30 UTC
  final defaultNowUtc = DateTime.utc(2026, 12, 23, 1, 30);
  final defaultTodayIst = DateTime.utc(2026, 12, 23);

  MockShuttleApi createApi({
    double failureRate = 0,
    DateTime Function()? clock,
    Random? random,
  }) {
    return MockShuttleApi(
      random: random ?? Random(42),
      failureRate: failureRate,
      minDelay: Duration.zero,
      maxDelay: Duration.zero,
      clock: clock ?? () => defaultNowUtc,
    );
  }

  group('IST time helpers', () {
    test('converts UTC to IST by adding 5h 30m including midnight rollover', () {
      final utc = DateTime.utc(2026, 12, 23, 20, 45);
      final ist = utcToIst(utc);

      expect(ist.isUtc, isTrue);
      expect(ist, DateTime.utc(2026, 12, 24, 2, 15));
      expect(istCalendarDate(utc), DateTime.utc(2026, 12, 24));
    });

    test('round-trips IST wall-clock back to UTC', () {
      final ist = DateTime.utc(2026, 12, 24, 0, 1);
      final utc = istToUtc(ist);

      expect(utc.isUtc, isTrue);
      expect(utc, DateTime.utc(2026, 12, 23, 18, 31));
      expect(utcToIst(utc), ist);
    });

    test('rejects non-UTC DateTime passed to utcToIst', () {
      expect(() => utcToIst(DateTime(2026, 12, 23, 12)), throwsArgumentError);
    });

    test('formats calendar date key with zero padding', () {
      expect(formatIstDateKey(DateTime.utc(2026, 1, 5)), '2026-01-05');
    });
  });

  group('Seed data', () {
    test('seeds 3 required routes and 7 IST days with capacity 40', () async {
      final api = createApi();
      final routes = await api.getRoutes();

      expect(
        routes.map((r) => r.id).toList(),
        ['NLK-PMB', 'PMB-NLK', 'ERM-PMB'],
      );
      expect(routes[0].origin, 'Nilakkal');
      expect(routes[0].destination, 'Pamba');
      expect(routes[1].origin, 'Pamba');
      expect(routes[1].destination, 'Nilakkal');
      expect(routes[2].origin, 'Erumeli');
      expect(routes[2].destination, 'Pamba');

      for (final route in routes) {
        var hasFullTrip = false;
        var hasTenSeatTrip = false;

        for (var day = 0; day < 7; day++) {
          final date = DateTime.utc(
            defaultTodayIst.year,
            defaultTodayIst.month,
            defaultTodayIst.day + day,
          );
          final trips = await api.getTrips(route.id, date);
          expect(trips.length, greaterThanOrEqualTo(3));

          for (final trip in trips) {
            expect(trip.capacity, 40);
            expect(trip.departureUtc.isUtc, isTrue);
            if (trip.isFull) hasFullTrip = true;
            if (trip.remainingSeats == 10) hasTenSeatTrip = true;
          }
        }

        expect(hasFullTrip, isTrue, reason: '${route.id} should have full trip');
        expect(
          hasTenSeatTrip,
          isTrue,
          reason: '${route.id} should have a 10-seat-left trip',
        );

        final day8 = DateTime.utc(
          defaultTodayIst.year,
          defaultTodayIst.month,
          defaultTodayIst.day + 7,
        );
        expect(await api.getTrips(route.id, day8), isEmpty);
      }
    });

    test('includes departed trips today even just after midnight IST',
        () async {
      // 2026-12-23 00:01 IST == 2026-12-22 18:31 UTC
      final justAfterMidnightUtc = DateTime.utc(2026, 12, 22, 18, 31);
      final api = createApi(clock: () => justAfterMidnightUtc);
      final trips = await api.getTrips('NLK-PMB', DateTime(2026, 12, 23));

      final departed =
          trips.where((trip) => trip.hasDeparted(justAfterMidnightUtc));
      expect(departed, isNotEmpty);
    });

    test('trip IDs are stable for the same route, date, and slot', () {
      final first = generateSeedTrips(defaultNowUtc);
      final second = generateSeedTrips(defaultNowUtc.add(const Duration(hours: 2)));

      expect(first.map((t) => t.id).toList(), second.map((t) => t.id).toList());
      expect(buildTripId('NLK-PMB', defaultTodayIst, '0900'),
          'NLK-PMB_2026-12-23_0900');
    });
  });

  group('Booking rules', () {
    test('booking 3 of 10 seats leaves 7', () async {
      final api = createApi();
      final trips = await api.getTrips('NLK-PMB', defaultTodayIst);
      final tenSeatTrip = trips.firstWhere((t) => t.remainingSeats == 10);

      final booking = await api.createBooking(
        BookingRequest(
          tripId: tenSeatTrip.id,
          name: 'Ayyappa Dev',
          phone: '9876543210',
          seats: 3,
        ),
      );

      expect(booking.status, BookingStatus.confirmed);
      expect(booking.seats, 3);
      expect(booking.tripId, tenSeatTrip.id);

      final updated = (await api.getTrips('NLK-PMB', defaultTodayIst))
          .firstWhere((t) => t.id == tenSeatTrip.id);
      expect(updated.remainingSeats, 7);
    });

    test('rejects overbooking and leaves seat count unchanged', () async {
      final api = createApi();
      final trips = await api.getTrips('NLK-PMB', defaultTodayIst);
      final tenSeatTrip = trips.firstWhere((t) => t.remainingSeats == 10);

      // Book 6 seats first -> 4 left.
      await api.createBooking(
        BookingRequest(
          tripId: tenSeatTrip.id,
          name: 'First Pilgrim',
          phone: '9876543210',
          seats: 6,
        ),
      );

      // Requesting 5 more seats must fail.
      await expectLater(
        () => api.createBooking(
          BookingRequest(
            tripId: tenSeatTrip.id,
            name: 'Second Pilgrim',
            phone: '8765432109',
            seats: 5,
          ),
        ),
        throwsA(isA<NotEnoughSeatsException>()),
      );

      final updated = (await api.getTrips('NLK-PMB', defaultTodayIst))
          .firstWhere((t) => t.id == tenSeatTrip.id);
      expect(updated.remainingSeats, 4);
    });

    test('rejects booking on a full trip', () async {
      final api = createApi();
      final trips = await api.getTrips('NLK-PMB', defaultTodayIst);
      final fullTrip = trips.firstWhere((t) => t.isFull);

      await expectLater(
        () => api.createBooking(
          BookingRequest(
            tripId: fullTrip.id,
            name: 'Pilgrim Name',
            phone: '9123456789',
            seats: 1,
          ),
        ),
        throwsA(isA<NotEnoughSeatsException>()),
      );
    });

    test('rejects booking on a departed trip', () async {
      final api = createApi();
      final trips = await api.getTrips('NLK-PMB', defaultTodayIst);
      final departedTrip =
          trips.firstWhere((t) => t.hasDeparted(defaultNowUtc));

      await expectLater(
        () => api.createBooking(
          BookingRequest(
            tripId: departedTrip.id,
            name: 'Late Pilgrim',
            phone: '9123456789',
            seats: 1,
          ),
        ),
        throwsA(isA<TripDepartedException>()),
      );

      final unchanged = (await api.getTrips('NLK-PMB', defaultTodayIst))
          .firstWhere((t) => t.id == departedTrip.id);
      expect(unchanged.remainingSeats, departedTrip.remainingSeats);
    });

    test('two concurrent bookings cannot oversell', () async {
      final api = createApi();
      final trips = await api.getTrips('NLK-PMB', defaultTodayIst);
      final tenSeatTrip = trips.firstWhere((t) => t.remainingSeats == 10);

      final results = await Future.wait<Object>([
        api
            .createBooking(
              BookingRequest(
                tripId: tenSeatTrip.id,
                name: 'Pilgrim One',
                phone: '9876543210',
                seats: 6,
              ),
            )
            .then<Object>((b) => b)
            .catchError((Object e) => e),
        api
            .createBooking(
              BookingRequest(
                tripId: tenSeatTrip.id,
                name: 'Pilgrim Two',
                phone: '8765432109',
                seats: 6,
              ),
            )
            .then<Object>((b) => b)
            .catchError((Object e) => e),
      ]);

      final successes = results.whereType<Booking>().toList();
      final failures = results.whereType<NotEnoughSeatsException>().toList();

      expect(successes, hasLength(1));
      expect(failures, hasLength(1));

      final updated = (await api.getTrips('NLK-PMB', defaultTodayIst))
          .firstWhere((t) => t.id == tenSeatTrip.id);
      expect(updated.remainingSeats, 4);
    });

    test('cancel releases seats only once and is idempotent', () async {
      final api = createApi();
      final trips = await api.getTrips('NLK-PMB', defaultTodayIst);
      final tenSeatTrip = trips.firstWhere((t) => t.remainingSeats == 10);

      final created = await api.createBooking(
        BookingRequest(
          tripId: tenSeatTrip.id,
          name: 'Pilgrim Cancel',
          phone: '7654321098',
          seats: 4,
        ),
      );
      expect(
        (await api.getTrips('NLK-PMB', defaultTodayIst))
            .firstWhere((t) => t.id == tenSeatTrip.id)
            .remainingSeats,
        6,
      );

      final firstCancel = await api.cancelBooking(created.id);
      expect(firstCancel.status, BookingStatus.cancelled);
      expect(
        (await api.getTrips('NLK-PMB', defaultTodayIst))
            .firstWhere((t) => t.id == tenSeatTrip.id)
            .remainingSeats,
        10,
      );

      final secondCancel = await api.cancelBooking(created.id);
      expect(secondCancel, equals(firstCancel));
      expect(
        (await api.getTrips('NLK-PMB', defaultTodayIst))
            .firstWhere((t) => t.id == tenSeatTrip.id)
            .remainingSeats,
        10,
      );
    });

    test('rejects cancelling a booking whose trip has departed', () async {
      var nowUtc = defaultNowUtc;
      final api = createApi(clock: () => nowUtc);
      final trips = await api.getTrips('NLK-PMB', defaultTodayIst);
      final upcoming = trips.firstWhere((t) => t.remainingSeats == 10);

      final booking = await api.createBooking(
        BookingRequest(
          tripId: upcoming.id,
          name: 'Early Pilgrim',
          phone: '6123456789',
          seats: 2,
        ),
      );

      // Advance clock past departure.
      nowUtc = upcoming.departureUtc;

      await expectLater(
        () => api.cancelBooking(booking.id),
        throwsA(isA<BookingTripDepartedException>()),
      );
    });

    test('validates unknown entities and invalid fields', () async {
      final api = createApi();
      final trips = await api.getTrips('NLK-PMB', defaultTodayIst);
      final validTrip = trips.firstWhere((t) => t.remainingSeats == 10);

      await expectLater(
        () => api.getTrips('UNKNOWN', defaultTodayIst),
        throwsA(isA<RouteNotFoundException>()),
      );
      await expectLater(
        () => api.createBooking(
          const BookingRequest(
            tripId: 'UNKNOWN-TRIP',
            name: 'Valid Name',
            phone: '9876543210',
            seats: 1,
          ),
        ),
        throwsA(isA<TripNotFoundException>()),
      );
      await expectLater(
        () => api.cancelBooking('BKG-9999'),
        throwsA(isA<BookingNotFoundException>()),
      );
      await expectLater(
        () => api.createBooking(
          BookingRequest(
            tripId: validTrip.id,
            name: ' A ',
            phone: '9876543210',
            seats: 1,
          ),
        ),
        throwsA(isA<InvalidNameException>()),
      );
      await expectLater(
        () => api.createBooking(
          BookingRequest(
            tripId: validTrip.id,
            name: 'Valid Name',
            phone: '5876543210',
            seats: 1,
          ),
        ),
        throwsA(isA<InvalidPhoneException>()),
      );
      await expectLater(
        () => api.createBooking(
          BookingRequest(
            tripId: validTrip.id,
            name: 'Valid Name',
            phone: '987654321',
            seats: 1,
          ),
        ),
        throwsA(isA<InvalidPhoneException>()),
      );
      await expectLater(
        () => api.createBooking(
          BookingRequest(
            tripId: validTrip.id,
            name: 'Valid Name',
            phone: '9876543210',
            seats: 0,
          ),
        ),
        throwsA(isA<InvalidSeatsException>()),
      );
      await expectLater(
        () => api.createBooking(
          BookingRequest(
            tripId: validTrip.id,
            name: 'Valid Name',
            phone: '9876543210',
            seats: 7,
          ),
        ),
        throwsA(isA<InvalidSeatsException>()),
      );
      await expectLater(
        () => api.getBookings('12345'),
        throwsA(isA<InvalidPhoneException>()),
      );
    });

    test('getBookings returns BookingDetails with matching trip and route',
        () async {
      final api = createApi();
      final trips = await api.getTrips('ERM-PMB', defaultTodayIst);
      final target = trips.firstWhere((t) => t.remainingSeats == 10);

      final booking = await api.createBooking(
        BookingRequest(
          tripId: target.id,
          name: 'Devotee',
          phone: '9988776655',
          seats: 2,
        ),
      );

      final detailsList = await api.getBookings(' 9988776655 ');
      expect(detailsList, hasLength(1));
      expect(detailsList.single.booking, equals(booking));
      expect(detailsList.single.trip.id, target.id);
      expect(detailsList.single.trip.remainingSeats, 8);
      expect(detailsList.single.route.id, 'ERM-PMB');
    });
  });

  group('Network failure simulation', () {
    test('failureRate 1 throws NetworkException on every call', () async {
      final failingApi = createApi(failureRate: 1);

      await expectLater(
        () => failingApi.getRoutes(),
        throwsA(isA<NetworkException>()),
      );
      await expectLater(
        () => failingApi.getTrips('NLK-PMB', defaultTodayIst),
        throwsA(isA<NetworkException>()),
      );
      await expectLater(
        () => failingApi.createBooking(
          BookingRequest(
            tripId: buildTripId('NLK-PMB', defaultTodayIst, '1200'),
            name: 'Valid Name',
            phone: '9876543210',
            seats: 3,
          ),
        ),
        throwsA(isA<NetworkException>()),
      );
      await expectLater(
        () => failingApi.getBookings('9876543210'),
        throwsA(isA<NetworkException>()),
      );
      await expectLater(
        () => failingApi.cancelBooking('BKG-0001'),
        throwsA(isA<NetworkException>()),
      );
    });

    test('simulated failure occurs before mutating seats or bookings',
        () async {
      final rng = _ScriptedRandom(0.99);
      final api = createApi(failureRate: 0.5, random: rng);
      final tripsBefore = await api.getTrips('NLK-PMB', defaultTodayIst);
      final trip = tripsBefore.firstWhere((t) => t.remainingSeats == 10);

      // Force nextDouble() < failureRate so createBooking fails.
      rng.setNextDouble(0.0);
      await expectLater(
        () => api.createBooking(
          BookingRequest(
            tripId: trip.id,
            name: 'Valid Name',
            phone: '9876543210',
            seats: 3,
          ),
        ),
        throwsA(isA<NetworkException>()),
      );

      // Verify state is completely unchanged.
      rng.setNextDouble(0.99);
      expect(
        (await api.getTrips('NLK-PMB', defaultTodayIst))
            .firstWhere((t) => t.id == trip.id)
            .remainingSeats,
        10,
      );
      expect(await api.getBookings('9876543210'), isEmpty);

      // Create a booking successfully, then force cancelBooking to fail.
      final booking = await api.createBooking(
        BookingRequest(
          tripId: trip.id,
          name: 'Valid Name',
          phone: '9876543210',
          seats: 3,
        ),
      );
      rng.setNextDouble(0.0);
      await expectLater(
        () => api.cancelBooking(booking.id),
        throwsA(isA<NetworkException>()),
      );

      // Booking remains confirmed and seats remain decremented.
      rng.setNextDouble(0.99);
      final details = await api.getBookings('9876543210');
      expect(details.single.booking.status, BookingStatus.confirmed);
      expect(details.single.trip.remainingSeats, 7);
    });

    test('repeated requestId returns original booking without double-charging',
        () async {
      final api = createApi();
      final trips = await api.getTrips('NLK-PMB', defaultTodayIst);
      final trip = trips.firstWhere((t) => t.remainingSeats == 10);

      final request = BookingRequest(
        tripId: trip.id,
        name: 'Idempotent Pilgrim',
        phone: '9876543210',
        seats: 3,
        requestId: 'req-same-001',
      );

      final first = await api.createBooking(request);
      final second = await api.createBooking(request);

      expect(second, equals(first));
      expect(await api.getBookings('9876543210'), hasLength(1));
      expect(
        (await api.getTrips('NLK-PMB', defaultTodayIst))
            .firstWhere((t) => t.id == trip.id)
            .remainingSeats,
        7,
      );
    });

    test('lost response after save does not duplicate booking on retry',
        () async {
      final rng = _ScriptedRandom(0.99);
      // Pre-save failure rate 0; post-save failure rate 0.5 (controlled by rng).
      final api = MockShuttleApi(
        random: rng,
        failureRate: 0,
        postSaveFailureRate: 0.5,
        minDelay: Duration.zero,
        maxDelay: Duration.zero,
        clock: () => defaultNowUtc,
      );

      final trips = await api.getTrips('NLK-PMB', defaultTodayIst);
      final trip = trips.firstWhere((t) => t.remainingSeats == 10);

      final request = BookingRequest(
        tripId: trip.id,
        name: 'Lost Response Pilgrim',
        phone: '9876543210',
        seats: 3,
        requestId: 'req-lost-001',
      );

      // Force post-save NetworkException (booking IS saved, response lost).
      rng.setNextDouble(0.0);
      await expectLater(
        () => api.createBooking(request),
        throwsA(isA<NetworkException>()),
      );

      // Verify booking WAS saved on the server and seats decremented once.
      rng.setNextDouble(0.99);
      final savedBeforeRetry = await api.getBookings('9876543210');
      expect(savedBeforeRetry, hasLength(1));
      expect(savedBeforeRetry.single.trip.remainingSeats, 7);

      // Retry with the exact same requestId -> returns original booking!
      final retried = await api.createBooking(request);
      expect(retried, equals(savedBeforeRetry.single.booking));
      expect(await api.getBookings('9876543210'), hasLength(1));
      expect(
        (await api.getTrips('NLK-PMB', defaultTodayIst))
            .firstWhere((t) => t.id == trip.id)
            .remainingSeats,
        7,
      );
    });
  });
}
