import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shuttle_bus/api/api_exception.dart';
import 'package:shuttle_bus/api/models.dart';
import 'package:shuttle_bus/api/shuttle_api.dart';

part 'booking_event.dart';
part 'booking_state.dart';

class BookingBloc extends Bloc<BookingEvent, BookingState> {
  BookingBloc(this._api) : super(const BookingState()) {
    on<SubmitBooking>(_onSubmitBooking);
  }

  final ShuttleApi _api;

  Future<void> _onSubmitBooking(
    SubmitBooking event,
    Emitter<BookingState> emit,
  ) async {
    emit(
      state.copyWith(
        status: BookingFormStatus.submitting,
        clearError: true,
      ),
    );

    try {
      final booking = await _api.createBooking(event.request);
      emit(
        BookingState(
          status: BookingFormStatus.success,
          booking: booking,
        ),
      );
    } on ApiException catch (e) {
      emit(
        BookingState(
          status: BookingFormStatus.failure,
          error: e,
        ),
      );
    } catch (_) {
      emit(
        const BookingState(
          status: BookingFormStatus.failure,
          error: NetworkException('Unable to complete booking. Please try again.'),
        ),
      );
    }
  }
}
