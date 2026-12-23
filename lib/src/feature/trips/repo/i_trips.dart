import 'package:dartz/dartz.dart';
import 'package:shuttle_bus/api/api_exception.dart';
import 'package:shuttle_bus/api/models.dart';
import 'package:shuttle_bus/api/shuttle_api.dart';
import 'package:shuttle_bus/src/core/utils/api_failure.dart';

import 'trips_repo.dart';

class ITrips extends TripsRepo {
  ITrips(this._api);

  final ShuttleApi _api;

  ApiFailure _mapException(ApiException error) {
    if (error is NetworkException) {
      return ApiFailure.serverError(message: error.message);
    }
    return ApiFailure.clientError(message: error.message);
  }

  @override
  Future<Either<ApiFailure, List<ShuttleRoute>>> getRoutes() async {
    try {
      final routes = await _api.getRoutes();
      return right(routes);
    } on ApiException catch (e) {
      return left(_mapException(e));
    } catch (_) {
      return left(
        const ApiFailure.serverError(
          message: 'Unable to load shuttle routes. Please try again.',
        ),
      );
    }
  }

  @override
  Future<Either<ApiFailure, List<Trip>>> getTrips(
    String routeId,
    DateTime date,
  ) async {
    try {
      final trips = await _api.getTrips(routeId, date);
      return right(trips);
    } on ApiException catch (e) {
      return left(_mapException(e));
    } catch (_) {
      return left(
        const ApiFailure.serverError(
          message: 'Unable to load trips. Please try again.',
        ),
      );
    }
  }

  @override
  Future<Either<ApiFailure, Booking>> createBooking(
    BookingRequest request,
  ) async {
    try {
      final booking = await _api.createBooking(request);
      return right(booking);
    } on ApiException catch (e) {
      return left(_mapException(e));
    } catch (_) {
      return left(
        const ApiFailure.serverError(
          message: 'Unable to complete booking. Please try again.',
        ),
      );
    }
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
}
