part of 'my_bookings_bloc.dart';

sealed class MyBookingsEvent extends Equatable {
  const MyBookingsEvent();

  @override
  List<Object?> get props => [];
}

final class LookupBookings extends MyBookingsEvent {
  const LookupBookings(this.phone);

  final String phone;

  @override
  List<Object?> get props => [phone];
}

final class RefreshBookings extends MyBookingsEvent {
  const RefreshBookings();
}

final class CancelBookingRequested extends MyBookingsEvent {
  const CancelBookingRequested(this.bookingId);

  final String bookingId;

  @override
  List<Object?> get props => [bookingId];
}

final class DismissBookingsBanner extends MyBookingsEvent {
  const DismissBookingsBanner();
}
