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

/// Signals that the pilgrim modified name, phone, or seats after an attempt.
///
/// If the previous attempt failed with an ambiguous [NetworkException], the
/// next submit first checks whether that earlier attempt reached the server
/// before rotating to a new `requestId`.
final class BookingFormEdited extends BookingEvent {
  const BookingFormEdited();
}
