import 'dart:math';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shuttle_bus/api/models.dart';
import 'package:shuttle_bus/src/core/utils/api_failure.dart';

import '../repo/trips_repo.dart';

part 'booking_event.dart';
part 'booking_state.dart';

class BookingBloc extends Bloc<BookingEvent, BookingState> {
  BookingBloc(
    this.repo, {
    String Function()? requestIdGenerator,
  })  : _requestIdGenerator = requestIdGenerator ?? _defaultRequestIdGenerator(),
        super(const BookingState()) {
    on<SubmitBooking>(_onSubmitBooking);
    on<BookingFormEdited>(_onFormEdited);
  }

  final TripsRepo repo;
  final String Function() _requestIdGenerator;

  bool _inFlight = false;
  String? _activeRequestId;
  BookingRequest? _lastAttemptRequest;
  ApiFailure? _lastAttemptError;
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

  bool _isServerFailure(ApiFailure? failure) {
    if (failure == null) return false;
    return failure.when(
      serverError: (_) => true,
      clientError: (_) => false,
    );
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
      final mustVerifyPrevious = _editedSinceLastAttempt &&
          previousRequest != null &&
          _isServerFailure(_lastAttemptError);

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

      final response = await repo.createBooking(requestToSend);
      response.fold(
        (failure) {
          _lastAttemptError = failure;
          emit(
            BookingState(
              status: BookingFormStatus.failure,
              error: failure,
              activeRequestId: _activeRequestId,
              editedAfterFailure: _editedSinceLastAttempt,
            ),
          );
        },
        (booking) {
          _lastAttemptError = null;
          emit(
            BookingState(
              status: BookingFormStatus.success,
              booking: booking,
              activeRequestId: _activeRequestId,
            ),
          );
        },
      );
    } finally {
      _inFlight = false;
    }
  }

  Future<Booking?> _findMatchingConfirmedBooking(
    BookingRequest previousRequest,
  ) async {
    final response = await repo.getBookings(previousRequest.phone);
    return response.fold(
      (_) => null,
      (details) {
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
      },
    );
  }
}
