part of 'booking_bloc.dart';

sealed class BookingEvent extends Equatable {
  const BookingEvent();

  @override
  List<Object?> get props => [];
}

final class SubmitBooking extends BookingEvent {
  const SubmitBooking(this.request);

  final BookingRequest request;

  @override
  List<Object?> get props => [request];
}
