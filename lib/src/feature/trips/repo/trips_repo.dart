import 'package:dartz/dartz.dart';
import 'package:shuttle_bus/api/models.dart';
import 'package:shuttle_bus/src/core/utils/api_failure.dart';

abstract class TripsRepo {
  Future<Either<ApiFailure, List<ShuttleRoute>>> getRoutes();
  Future<Either<ApiFailure, List<Trip>>> getTrips(
    String routeId,
    DateTime date,
  );
  Future<Either<ApiFailure, Booking>> createBooking(BookingRequest request);
  Future<Either<ApiFailure, List<BookingDetails>>> getBookings(String phone);
}
