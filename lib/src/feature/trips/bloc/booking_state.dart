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
  });

  final BookingFormStatus status;
  final Booking? booking;
  final ApiException? error;

  BookingState copyWith({
    BookingFormStatus? status,
    Booking? booking,
    ApiException? error,
    bool clearError = false,
  }) {
    return BookingState(
      status: status ?? this.status,
      booking: booking ?? this.booking,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [status, booking, error];
}
