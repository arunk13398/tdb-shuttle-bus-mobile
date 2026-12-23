/// Base class for all typed exceptions thrown by `ShuttleApi`.
sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Thrown when a simulated or real network failure prevents the request from
/// completing.
class NetworkException extends ApiException {
  const NetworkException([
    super.message = 'Network request failed. Please try again.',
  ]);
}

/// Thrown when the requested route ID does not exist.
class RouteNotFoundException extends ApiException {
  RouteNotFoundException(this.routeId)
      : super('Route "$routeId" was not found.');

  final String routeId;
}

/// Thrown when the requested trip ID does not exist.
class TripNotFoundException extends ApiException {
  TripNotFoundException(this.tripId) : super('Trip "$tripId" was not found.');

  final String tripId;
}

/// Thrown when the requested booking ID does not exist.
class BookingNotFoundException extends ApiException {
  BookingNotFoundException(this.bookingId)
      : super('Booking "$bookingId" was not found.');

  final String bookingId;
}

/// Thrown when the passenger name is shorter than 2 characters after trimming.
class InvalidNameException extends ApiException {
  const InvalidNameException(this.name)
      : super('Name must be at least 2 characters long.');

  final String name;
}

/// Thrown when the phone number is not a 10-digit Indian mobile number
/// starting with 6–9.
class InvalidPhoneException extends ApiException {
  const InvalidPhoneException(this.phone)
      : super('Phone must be a 10-digit number starting with 6-9.');

  final String phone;
}

/// Thrown when the requested seat count is outside 1–6.
class InvalidSeatsException extends ApiException {
  InvalidSeatsException(this.seats)
      : super('Seats must be between 1 and 6 (got $seats).');

  final int seats;
}

/// Thrown when attempting to book a trip that has already departed.
class TripDepartedException extends ApiException {
  TripDepartedException({
    required this.tripId,
    required this.departureUtc,
  }) : super('Trip "$tripId" has already departed.');

  final String tripId;
  final DateTime departureUtc;
}

/// Thrown when a trip does not have enough remaining seats (including full
/// trips).
class NotEnoughSeatsException extends ApiException {
  NotEnoughSeatsException({
    required this.tripId,
    required this.requestedSeats,
    required this.remainingSeats,
  }) : super(
          remainingSeats == 0
              ? 'Trip "$tripId" is full.'
              : 'Trip "$tripId" only has $remainingSeats seats remaining '
                  '(requested $requestedSeats).',
        );

  final String tripId;
  final int requestedSeats;
  final int remainingSeats;
}

/// Thrown when attempting to cancel a booking whose trip has already departed.
class BookingTripDepartedException extends ApiException {
  BookingTripDepartedException({
    required this.bookingId,
    required this.tripId,
    required this.departureUtc,
  }) : super(
          'Cannot cancel booking "$bookingId" because trip "$tripId" has '
          'already departed.',
        );

  final String bookingId;
  final String tripId;
  final DateTime departureUtc;
}
