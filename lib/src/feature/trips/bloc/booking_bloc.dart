import 'dart:math';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shuttle_bus/api/api_exception.dart';
import 'package:shuttle_bus/api/models.dart';
import 'package:shuttle_bus/api/shuttle_api.dart';

part 'booking_event.dart';
part 'booking_state.dart';

class BookingBloc extends Bloc<BookingEvent, BookingState> {
  BookingBloc(
    this._api, {
    String Function()? requestIdGenerator,
  })  : _requestIdGenerator = requestIdGenerator ?? _defaultRequestIdGenerator(),
        super(const BookingState()) {
    on<SubmitBooking>(_onSubmitBooking);
    on<BookingFormEdited>(_onFormEdited);
  }

  final ShuttleApi _api;
  final String Function() _requestIdGenerator;

  bool _inFlight = false;
  String? _activeRequestId;
  BookingRequest? _lastAttemptRequest;
  ApiException? _lastAttemptError;
  bool _editedSinceLastAttempt = false;

  static String Function() _defaultRequestIdGenerator() {
    final random = Random();
    var counter = 0;
    return () {
      counter++;
      final micros = DateTime.now().toUtc().microsecondsSinceEpoch;
      final suffix = random.nextInt(0xFFFFFF).toRadixString(16).padLeft(6, '0');
      return 'req-$micros-$counter-$suffix';
    };
  }

  void _onFormEdited(
    BookingFormEdited event,
    Emitter<BookingState> emit,
  ) {
    if (_activeRequestId == null) return;
    if (state.status != BookingFormStatus.failure) return;

    _editedSinceLastAttempt = true;
    if (!state.editedAfterFailure) {
      emit(state.copyWith(editedAfterFailure: true));
    }
  }

  Future<void> _onSubmitBooking(
    SubmitBooking event,
    Emitter<BookingState> emit,
  ) async {
    // Hard synchronous guard so double taps or overlapping events cannot send
    // two booking requests concurrently or re-submit after success.
    if (_inFlight ||
        state.status == BookingFormStatus.submitting ||
        state.status == BookingFormStatus.success) {
      return;
    }
    _inFlight = true;

    try {
      final previousRequest = _lastAttemptRequest;
      final previousError = _lastAttemptError;
      final mustVerifyPrevious = _editedSinceLastAttempt &&
          previousRequest != null &&
          previousError is NetworkException;

      if (mustVerifyPrevious) {
        emit(
          state.copyWith(
            status: BookingFormStatus.submitting,
            clearError: true,
            activeRequestId: _activeRequestId,
            editedAfterFailure: true,
          ),
        );

        final existing = await _findMatchingConfirmedBooking(previousRequest);
        if (existing != null) {
          _lastAttemptError = null;
          _editedSinceLastAttempt = false;
          emit(
            BookingState(
              status: BookingFormStatus.success,
              booking: existing,
              activeRequestId: _activeRequestId,
            ),
          );
          return;
        }
      }

      if (_editedSinceLastAttempt || _activeRequestId == null) {
        _activeRequestId = event.request.requestId ?? _requestIdGenerator();
        _editedSinceLastAttempt = false;
      }

      final requestToSend = event.request.copyWith(
        requestId: _activeRequestId,
      );
      _lastAttemptRequest = requestToSend;

      emit(
        BookingState(
          status: BookingFormStatus.submitting,
          activeRequestId: _activeRequestId,
        ),
      );

      final booking = await _api.createBooking(requestToSend);
      _lastAttemptError = null;
      emit(
        BookingState(
          status: BookingFormStatus.success,
          booking: booking,
          activeRequestId: _activeRequestId,
        ),
      );
    } on ApiException catch (e) {
      _lastAttemptError = e;
      emit(
        BookingState(
          status: BookingFormStatus.failure,
          error: e,
          activeRequestId: _activeRequestId,
          editedAfterFailure: _editedSinceLastAttempt,
        ),
      );
    } catch (_) {
      const error =
          NetworkException('Unable to complete booking. Please try again.');
      _lastAttemptError = error;
      emit(
        BookingState(
          status: BookingFormStatus.failure,
          error: error,
          activeRequestId: _activeRequestId,
          editedAfterFailure: _editedSinceLastAttempt,
        ),
      );
    } finally {
      _inFlight = false;
    }
  }

  Future<Booking?> _findMatchingConfirmedBooking(
    BookingRequest previousRequest,
  ) async {
    final details = await _api.getBookings(previousRequest.phone);
    for (final item in details) {
      final b = item.booking;
      if (b.status == BookingStatus.confirmed &&
          b.tripId == previousRequest.tripId &&
          b.name == previousRequest.name.trim() &&
          b.phone == previousRequest.phone.trim() &&
          b.seats == previousRequest.seats) {
        return b;
      }
    }
    return null;
  }
}
