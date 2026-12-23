part of 'booking_bloc.dart';

enum BookingFormStatus {
  initial,
  submitting,
  success,
  failure,
}

class BookingState extends Equatable {
  const BookingState({
    this.status = BookingFormStatus.initial,
    this.booking,
    this.error,
    this.activeRequestId,
    this.editedAfterFailure = false,
  });

  final BookingFormStatus status;
  final Booking? booking;
  final ApiFailure? error;
  final String? activeRequestId;
  final bool editedAfterFailure;

  bool get isStaleAvailability {
    final current = error;
    if (current == null) return false;
    return current.when(
      serverError: (_) => false,
      clientError: (message) =>
          message.contains('is full') ||
          message.contains('seats remaining') ||
          message.contains('has already departed'),
    );
  }

  BookingState copyWith({
    BookingFormStatus? status,
    Booking? booking,
    ApiFailure? error,
    bool clearError = false,
    String? activeRequestId,
    bool? editedAfterFailure,
  }) {
    return BookingState(
      status: status ?? this.status,
      booking: booking ?? this.booking,
      error: clearError ? null : (error ?? this.error),
      activeRequestId: activeRequestId ?? this.activeRequestId,
      editedAfterFailure: editedAfterFailure ?? this.editedAfterFailure,
    );
  }

  @override
  List<Object?> get props => [
        status,
        booking,
        error,
        activeRequestId,
        editedAfterFailure,
      ];
}
