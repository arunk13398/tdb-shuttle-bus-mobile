import 'package:dartz/dartz.dart';
import 'package:shuttle_bus/api/models.dart';
import 'package:shuttle_bus/src/core/utils/api_failure.dart';

abstract class BookingsRepo {
  Future<Either<ApiFailure, List<BookingDetails>>> getBookings(String phone);
  Future<Either<ApiFailure, Booking>> cancelBooking(String bookingId);
}
