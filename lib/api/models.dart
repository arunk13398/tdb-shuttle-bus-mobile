import 'package:flutter/foundation.dart';

/// Booking lifecycle status.
enum BookingStatus {
  confirmed,
  cancelled,
}

/// A shuttle bus route between an origin and a destination.
@immutable
class ShuttleRoute {
  const ShuttleRoute({
    required this.id,
    required this.origin,
    required this.destination,
  });

  final String id;
  final String origin;
  final String destination;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ShuttleRoute &&
            other.id == id &&
            other.origin == origin &&
            other.destination == destination;
  }

  @override
  int get hashCode => Object.hash(id, origin, destination);

  @override
  String toString() =>
      'ShuttleRoute(id: $id, origin: $origin, destination: $destination)';
}

/// A scheduled shuttle trip on a [ShuttleRoute].
@immutable
class Trip {
  Trip({
    required this.id,
    required this.routeId,
    required this.departureUtc,
    required this.capacity,
    required this.remainingSeats,
  })  : assert(departureUtc.isUtc, 'departureUtc must be in UTC.'),
        assert(capacity > 0, 'capacity must be positive.'),
        assert(
          remainingSeats >= 0 && remainingSeats <= capacity,
          'remainingSeats must be within 0..capacity.',
        );

  final String id;
  final String routeId;
  final DateTime departureUtc;
  final int capacity;
  final int remainingSeats;

  bool get isFull => remainingSeats == 0;

  bool hasDeparted(DateTime nowUtc) {
    if (!nowUtc.isUtc) {
      throw ArgumentError.value(nowUtc, 'nowUtc', 'Expected a UTC DateTime.');
    }
    return !departureUtc.isAfter(nowUtc);
  }

  Trip copyWith({int? remainingSeats}) {
    return Trip(
      id: id,
      routeId: routeId,
      departureUtc: departureUtc,
      capacity: capacity,
      remainingSeats: remainingSeats ?? this.remainingSeats,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Trip &&
            other.id == id &&
            other.routeId == routeId &&
            other.departureUtc == departureUtc &&
            other.capacity == capacity &&
            other.remainingSeats == remainingSeats;
  }

  @override
  int get hashCode =>
      Object.hash(id, routeId, departureUtc, capacity, remainingSeats);

  @override
  String toString() =>
      'Trip(id: $id, routeId: $routeId, departureUtc: $departureUtc, '
      'capacity: $capacity, remainingSeats: $remainingSeats)';
}

/// Input payload for creating a new seat booking.
@immutable
class BookingRequest {
  const BookingRequest({
    required this.tripId,
    required this.name,
    required this.phone,
    required this.seats,
    this.requestId,
  });

  final String tripId;
  final String name;
  final String phone;
  final int seats;

  /// Optional client-generated idempotency key. Repeated requests carrying the
  /// same [requestId] return the original booking without creating duplicates.
  final String? requestId;

  BookingRequest copyWith({
    String? tripId,
    String? name,
    String? phone,
    int? seats,
    String? requestId,
  }) {
    return BookingRequest(
      tripId: tripId ?? this.tripId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      seats: seats ?? this.seats,
      requestId: requestId ?? this.requestId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is BookingRequest &&
            other.tripId == tripId &&
            other.name == name &&
            other.phone == phone &&
            other.seats == seats &&
            other.requestId == requestId;
  }

  @override
  int get hashCode => Object.hash(tripId, name, phone, seats, requestId);

  @override
  String toString() =>
      'BookingRequest(tripId: $tripId, name: $name, phone: $phone, '
      'seats: $seats, requestId: $requestId)';
}

/// A persisted seat booking record.
@immutable
class Booking {
  const Booking({
    required this.id,
    required this.tripId,
    required this.name,
    required this.phone,
    required this.seats,
    required this.status,
  });

  final String id;
  final String tripId;
  final String name;
  final String phone;
  final int seats;
  final BookingStatus status;

  Booking copyWith({BookingStatus? status}) {
    return Booking(
      id: id,
      tripId: tripId,
      name: name,
      phone: phone,
      seats: seats,
      status: status ?? this.status,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Booking &&
            other.id == id &&
            other.tripId == tripId &&
            other.name == name &&
            other.phone == phone &&
            other.seats == seats &&
            other.status == status;
  }

  @override
  int get hashCode => Object.hash(id, tripId, name, phone, seats, status);

  @override
  String toString() =>
      'Booking(id: $id, tripId: $tripId, name: $name, phone: $phone, '
      'seats: $seats, status: $status)';
}

/// A booking bundled with its associated [Trip] and [ShuttleRoute].
@immutable
class BookingDetails {
  const BookingDetails({
    required this.booking,
    required this.trip,
    required this.route,
  });

  final Booking booking;
  final Trip trip;
  final ShuttleRoute route;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is BookingDetails &&
            other.booking == booking &&
            other.trip == trip &&
            other.route == route;
  }

  @override
  int get hashCode => Object.hash(booking, trip, route);

  @override
  String toString() =>
      'BookingDetails(booking: $booking, trip: $trip, route: $route)';
}
