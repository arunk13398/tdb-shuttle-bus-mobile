import 'package:dartz/dartz.dart';
import 'package:shuttle_bus/api/api_exception.dart';
import 'package:shuttle_bus/api/models.dart';
import 'package:shuttle_bus/api/shuttle_api.dart';
import 'package:shuttle_bus/src/core/utils/api_failure.dart';

import 'bookings_repo.dart';

class IBookings extends BookingsRepo {
  IBookings(this._api);

  final ShuttleApi _api;

  ApiFailure _mapException(ApiException error) {
    if (error is NetworkException) {
      return ApiFailure.serverError(message: error.message);
    }
    return ApiFailure.clientError(message: error.message);
  }

  @override
  Future<Either<ApiFailure, List<BookingDetails>>> getBookings(
    String phone,
  ) async {
    try {
      final bookings = await _api.getBookings(phone);
      return right(bookings);
    } on ApiException catch (e) {
      return left(_mapException(e));
    } catch (_) {
      return left(
        const ApiFailure.serverError(
          message: 'Unable to load bookings. Please try again.',
        ),
      );
    }
  }

  @override
  Future<Either<ApiFailure, Booking>> cancelBooking(String bookingId) async {
    try {
      final booking = await _api.cancelBooking(bookingId);
      return right(booking);
    } on ApiException catch (e) {
      return left(_mapException(e));
    } catch (_) {
      return left(
        const ApiFailure.serverError(
          message: 'Unable to cancel booking. Please try again.',
        ),
      );
    }
  }
}
