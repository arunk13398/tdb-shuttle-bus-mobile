import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shuttle_bus/api/models.dart';
import 'package:shuttle_bus/src/core/utils/api_failure.dart';

import '../repo/bookings_repo.dart';

part 'my_bookings_event.dart';
part 'my_bookings_state.dart';

class MyBookingsBloc extends Bloc<MyBookingsEvent, MyBookingsState> {
  MyBookingsBloc(
    this.repo, {
    DateTime Function()? clock,
  })  : _clock = clock ?? _defaultClock,
        super(
          MyBookingsState.initial(nowUtc: (clock ?? _defaultClock)().toUtc()),
        ) {
    on<LookupBookings>(_onLookupBookings);
    on<RefreshBookings>(_onRefreshBookings);
    on<CancelBookingRequested>(_onCancelBooking);
    on<DismissBookingsBanner>(
      (_, emit) => emit(
        state.copyWith(clearCancelError: true, clearNotice: true),
      ),
    );
  }

  static final RegExp _phonePattern = RegExp(r'^[6-9]\d{9}$');

  final BookingsRepo repo;
  final DateTime Function() _clock;
  int _lookupSequence = 0;

  static DateTime _defaultClock() => DateTime.now().toUtc();

  DateTime _nowUtc() => _clock().toUtc();

  bool _isServerFailure(ApiFailure failure) {
    return failure.when(
      serverError: (_) => true,
      clientError: (_) => false,
    );
  }

  Future<void> _onLookupBookings(
    LookupBookings event,
    Emitter<MyBookingsState> emit,
  ) async {
    final trimmed = event.phone.trim();
    if (!_phonePattern.hasMatch(trimmed)) {
      emit(
        state.copyWith(
          status: MyBookingsStatus.error,
          phone: trimmed,
          bookings: const [],
          errorMessage: 'Enter a valid 10-digit mobile number starting with 6-9.',
          clearCancelError: true,
          clearNotice: true,
          nowUtc: _nowUtc(),
        ),
      );
      return;
    }

    await _loadBookings(trimmed, emit);
  }

  Future<void> _onRefreshBookings(
    RefreshBookings event,
    Emitter<MyBookingsState> emit,
  ) async {
    final phone = state.phone;
    if (phone == null || !_phonePattern.hasMatch(phone)) return;
    await _loadBookings(phone, emit, showLoading: false);
  }

  Future<void> _loadBookings(
    String phone,
    Emitter<MyBookingsState> emit, {
    bool showLoading = true,
  }) async {
    final requestId = ++_lookupSequence;
    emit(
      state.copyWith(
        status: showLoading ? MyBookingsStatus.loading : state.status,
        phone: phone,
        clearError: true,
        clearCancelError: true,
        clearNotice: true,
        nowUtc: _nowUtc(),
      ),
    );

    final response = await repo.getBookings(phone);
    if (requestId != _lookupSequence) return;

    response.fold(
      (failure) {
        emit(
          state.copyWith(
            status: MyBookingsStatus.error,
            bookings: const [],
            errorMessage: failure.message,
            nowUtc: _nowUtc(),
          ),
        );
      },
      (results) {
        emit(
          state.copyWith(
            status: results.isEmpty
                ? MyBookingsStatus.empty
                : MyBookingsStatus.loaded,
            bookings: results,
            nowUtc: _nowUtc(),
            clearError: true,
          ),
        );
      },
    );
  }

  Future<void> _onCancelBooking(
    CancelBookingRequested event,
    Emitter<MyBookingsState> emit,
  ) async {
    final bookingId = event.bookingId;
    if (state.cancellingIds.contains(bookingId)) return;

    final index = state.bookings.indexWhere((d) => d.booking.id == bookingId);
    if (index == -1) return;

    final previous = state.bookings[index];
    if (previous.booking.status == BookingStatus.cancelled) {
      return;
    }

    final nowUtc = _nowUtc();
    if (previous.trip.hasDeparted(nowUtc)) {
      emit(
        state.copyWith(
          nowUtc: nowUtc,
          cancelErrorMessage:
              'Trip has already departed and can no longer be cancelled.',
          clearNotice: true,
        ),
      );
      return;
    }

    // Optimistic update: mark cancelled immediately without waiting for network.
    final optimisticBooking =
        previous.booking.copyWith(status: BookingStatus.cancelled);
    final optimisticTrip = previous.trip.copyWith(
      remainingSeats: (previous.trip.remainingSeats + previous.booking.seats)
          .clamp(0, previous.trip.capacity),
    );
    final optimisticList = List<BookingDetails>.from(state.bookings);
    optimisticList[index] = BookingDetails(
      booking: optimisticBooking,
      trip: optimisticTrip,
      route: previous.route,
    );

    final nextCancelling = Set<String>.from(state.cancellingIds)..add(bookingId);
    emit(
      state.copyWith(
        bookings: optimisticList,
        cancellingIds: nextCancelling,
        nowUtc: nowUtc,
        clearCancelError: true,
        clearNotice: true,
      ),
    );

    final response = await repo.cancelBooking(bookingId);
    await response.fold<Future<void>>(
      (failure) async {
        // Revert immediately so a failed cancellation never looks successful.
        final revertedList = state.bookings.map((item) {
          if (item.booking.id != bookingId) return item;
          return previous;
        }).toList(growable: false);

        final remainingCancelling = Set<String>.from(state.cancellingIds)
          ..remove(bookingId);

        emit(
          state.copyWith(
            bookings: revertedList,
            cancellingIds: remainingCancelling,
            cancelErrorMessage: failure.message,
            clearNotice: true,
            nowUtc: _nowUtc(),
          ),
        );

        // If the response may have been lost after the server cancelled,
        // refresh the list so the UI reflects the true server state.
        if (_isServerFailure(failure) && state.phone != null) {
          await _reconcileAfterLostCancelResponse(
            phone: state.phone!,
            bookingId: bookingId,
            emit: emit,
          );
        }
      },
      (serverBooking) async {
        final updatedList = state.bookings.map((item) {
          if (item.booking.id != bookingId) return item;
          return BookingDetails(
            booking: serverBooking,
            trip: item.trip,
            route: item.route,
          );
        }).toList(growable: false);

        final remainingCancelling = Set<String>.from(state.cancellingIds)
          ..remove(bookingId);

        emit(
          state.copyWith(
            bookings: updatedList,
            cancellingIds: remainingCancelling,
            noticeMessage: 'Booking ${serverBooking.id} has been cancelled.',
            clearCancelError: true,
            hasSeatChange: true,
            nowUtc: _nowUtc(),
          ),
        );
      },
    );
  }

  Future<void> _reconcileAfterLostCancelResponse({
    required String phone,
    required String bookingId,
    required Emitter<MyBookingsState> emit,
  }) async {
    final response = await repo.getBookings(phone);
    response.fold(
      (_) {
        // Keep the reverted state and error banner when refresh also fails.
      },
      (refreshed) {
        final matched = refreshed.where((d) => d.booking.id == bookingId);
        final serverAlreadyCancelled = matched.isNotEmpty &&
            matched.first.booking.status == BookingStatus.cancelled;

        emit(
          state.copyWith(
            status: refreshed.isEmpty
                ? MyBookingsStatus.empty
                : MyBookingsStatus.loaded,
            bookings: refreshed,
            nowUtc: _nowUtc(),
            clearCancelError: serverAlreadyCancelled,
            noticeMessage: serverAlreadyCancelled
                ? 'Booking $bookingId was cancelled on the server.'
                : null,
            hasSeatChange: serverAlreadyCancelled ? true : state.hasSeatChange,
          ),
        );
      },
    );
  }
}
