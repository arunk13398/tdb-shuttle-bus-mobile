import 'models.dart';

/// Contract for querying shuttle routes/trips and managing seat bookings.
abstract interface class ShuttleApi {
  Future<List<ShuttleRoute>> getRoutes();

  /// Returns trips for [routeId] on the IST calendar [date]
  /// (`year`, `month`, `day` only).
  Future<List<Trip>> getTrips(String routeId, DateTime date);

  Future<Booking> createBooking(BookingRequest request);

  Future<List<BookingDetails>> getBookings(String phone);

  Future<Booking> cancelBooking(String bookingId);
}
