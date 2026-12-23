import 'dart:math';

import '../core/ist.dart';
import 'api_exception.dart';
import 'models.dart';
import 'seed_data.dart';
import 'shuttle_api.dart';

/// In-memory implementation of [ShuttleApi] with configurable latency,
/// failure rate, RNG, and clock for deterministic testing.
class MockShuttleApi implements ShuttleApi {
  MockShuttleApi({
    Random? random,
    this.failureRate = 0.2,
    double? postSaveFailureRate,
    this.minDelay = const Duration(milliseconds: 200),
    this.maxDelay = const Duration(milliseconds: 1500),
    DateTime Function()? clock,
  })  : _random = random ?? Random(),
        _clock = clock ?? _defaultClock,
        postSaveFailureRate =
            postSaveFailureRate ?? (failureRate == 0 ? 0.0 : 0.1) {
    if (failureRate < 0.0 || failureRate > 1.0) {
      throw RangeError.range(failureRate, 0, 1, 'failureRate');
    }
    if (this.postSaveFailureRate < 0.0 || this.postSaveFailureRate > 1.0) {
      throw RangeError.range(
        this.postSaveFailureRate,
        0,
        1,
        'postSaveFailureRate',
      );
    }
    if (minDelay.isNegative) {
      throw ArgumentError.value(minDelay, 'minDelay', 'Must be non-negative.');
    }
    if (maxDelay < minDelay) {
      throw ArgumentError.value(
        maxDelay,
        'maxDelay',
        'Must be greater than or equal to minDelay.',
      );
    }

    _routes = {for (final route in seedRoutes) route.id: route};
    _trips = {for (final trip in generateSeedTrips(_nowUtc())) trip.id: trip};
  }

  static final RegExp _phonePattern = RegExp(r'^[6-9]\d{9}$');
  static const int _minNameLength = 2;
  static const int _minSeatsPerBooking = 1;
  static const int _maxSeatsPerBooking = 6;

  final Random _random;
  final double failureRate;

  /// Probability that `createBooking` throws [NetworkException] *after* saving
  /// the booking (simulating a dropped response).
  ///
  /// Defaults to `0.1` when [failureRate] > 0, and `0.0` when [failureRate] == 0
  /// so deterministic tests remain predictable unless explicitly enabled.
  final double postSaveFailureRate;
  final Duration minDelay;
  final Duration maxDelay;
  final DateTime Function() _clock;

  late final Map<String, ShuttleRoute> _routes;
  late final Map<String, Trip> _trips;
  final Map<String, Booking> _bookings = {};
  final Map<String, Booking> _bookingsByRequestId = {};
  final List<String> _bookingOrder = [];
  int _nextBookingNumber = 1;

  static DateTime _defaultClock() => DateTime.now().toUtc();

  DateTime _nowUtc() => _clock().toUtc();

  Future<void> _simulateNetwork() async {
    final spanMs = maxDelay.inMilliseconds - minDelay.inMilliseconds;
    final delayMs =
        spanMs > 0 ? minDelay.inMilliseconds + _random.nextInt(spanMs + 1) : minDelay.inMilliseconds;
    await Future<void>.delayed(Duration(milliseconds: delayMs));

    if (failureRate > 0 && _random.nextDouble() < failureRate) {
      throw const NetworkException();
    }
  }

  String _validateName(String rawName) {
    final trimmed = rawName.trim();
    if (trimmed.length < _minNameLength) {
      throw InvalidNameException(rawName);
    }
    return trimmed;
  }

  String _validatePhone(String rawPhone) {
    final trimmed = rawPhone.trim();
    if (!_phonePattern.hasMatch(trimmed)) {
      throw InvalidPhoneException(rawPhone);
    }
    return trimmed;
  }

  void _validateSeats(int seats) {
    if (seats < _minSeatsPerBooking || seats > _maxSeatsPerBooking) {
      throw InvalidSeatsException(seats);
    }
  }

  @override
  Future<List<ShuttleRoute>> getRoutes() async {
    await _simulateNetwork();
    return List.unmodifiable(_routes.values);
  }

  @override
  Future<List<Trip>> getTrips(String routeId, DateTime date) async {
    await _simulateNetwork();

    if (!_routes.containsKey(routeId)) {
      throw RouteNotFoundException(routeId);
    }

    final matching = _trips.values
        .where(
          (trip) =>
              trip.routeId == routeId &&
              isSameCalendarDate(utcToIst(trip.departureUtc), date),
        )
        .toList()
      ..sort((a, b) => a.departureUtc.compareTo(b.departureUtc));

    return List.unmodifiable(matching);
  }

  @override
  Future<Booking> createBooking(BookingRequest request) async {
    await _simulateNetwork();

    // Everything from here through updating _trips, _bookings, and
    // _bookingsByRequestId is strictly synchronous (no awaits) so concurrent
    // calls cannot oversell or create duplicate idempotent bookings.
    final requestKey = request.requestId?.trim();
    if (requestKey != null && requestKey.isNotEmpty) {
      final existing = _bookingsByRequestId[requestKey];
      if (existing != null) {
        return existing;
      }
    }

    final name = _validateName(request.name);
    final phone = _validatePhone(request.phone);
    _validateSeats(request.seats);

    final trip = _trips[request.tripId];
    if (trip == null) {
      throw TripNotFoundException(request.tripId);
    }

    final nowUtc = _nowUtc();
    if (trip.hasDeparted(nowUtc)) {
      throw TripDepartedException(
        tripId: trip.id,
        departureUtc: trip.departureUtc,
      );
    }

    if (trip.remainingSeats < request.seats) {
      throw NotEnoughSeatsException(
        tripId: trip.id,
        requestedSeats: request.seats,
        remainingSeats: trip.remainingSeats,
      );
    }

    _trips[trip.id] = trip.copyWith(
      remainingSeats: trip.remainingSeats - request.seats,
    );

    final id = 'BKG-${(_nextBookingNumber++).toString().padLeft(4, '0')}';
    final booking = Booking(
      id: id,
      tripId: trip.id,
      name: name,
      phone: phone,
      seats: request.seats,
      status: BookingStatus.confirmed,
    );

    _bookings[id] = booking;
    _bookingOrder.add(id);
    if (requestKey != null && requestKey.isNotEmpty) {
      _bookingsByRequestId[requestKey] = booking;
    }

    // Simulate a lost response *after* the booking has already been saved.
    // A retry with the same requestId will return the stored booking above.
    if (postSaveFailureRate > 0 && _random.nextDouble() < postSaveFailureRate) {
      throw const NetworkException(
        'Connection lost after saving booking. Please retry safely.',
      );
    }

    return booking;
  }

  @override
  Future<List<BookingDetails>> getBookings(String phone) async {
    await _simulateNetwork();

    final normalizedPhone = _validatePhone(phone);
    final details = <BookingDetails>[];

    for (final id in _bookingOrder) {
      final booking = _bookings[id]!;
      if (booking.phone != normalizedPhone) continue;

      final trip = _trips[booking.tripId]!;
      final route = _routes[trip.routeId]!;
      details.add(
        BookingDetails(
          booking: booking,
          trip: trip,
          route: route,
        ),
      );
    }

    return List.unmodifiable(details);
  }

  @override
  Future<Booking> cancelBooking(String bookingId) async {
    await _simulateNetwork();

    // Strictly synchronous check-and-update with no awaits so repeated or
    // concurrent cancels release seats at most once.
    final booking = _bookings[bookingId];
    if (booking == null) {
      throw BookingNotFoundException(bookingId);
    }

    if (booking.status == BookingStatus.cancelled) {
      return booking;
    }

    final trip = _trips[booking.tripId];
    if (trip == null) {
      throw TripNotFoundException(booking.tripId);
    }

    final nowUtc = _nowUtc();
    if (trip.hasDeparted(nowUtc)) {
      throw BookingTripDepartedException(
        bookingId: booking.id,
        tripId: trip.id,
        departureUtc: trip.departureUtc,
      );
    }

    final cancelled = booking.copyWith(status: BookingStatus.cancelled);
    _bookings[bookingId] = cancelled;
    _trips[trip.id] = trip.copyWith(
      remainingSeats: trip.remainingSeats + booking.seats,
    );

    return cancelled;
  }
}
