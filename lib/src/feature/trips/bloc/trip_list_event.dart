part of 'trip_list_bloc.dart';

sealed class TripListEvent extends Equatable {
  const TripListEvent();

  @override
  List<Object?> get props => [];
}

final class InitializeTripList extends TripListEvent {
  const InitializeTripList();
}

final class ApplyDeepLink extends TripListEvent {
  const ApplyDeepLink({
    this.routeParam,
    this.dateParam,
  });

  final String? routeParam;
  final String? dateParam;

  @override
  List<Object?> get props => [routeParam, dateParam];
}

final class SelectRoute extends TripListEvent {
  const SelectRoute(this.routeId);

  final String routeId;

  @override
  List<Object?> get props => [routeId];
}

final class SelectDate extends TripListEvent {
  const SelectDate(this.dateIst);

  final DateTime dateIst;

  @override
  List<Object?> get props => [dateIst];
}

final class RestorePreviousSelection extends TripListEvent {
  const RestorePreviousSelection();
}

final class DismissNotice extends TripListEvent {
  const DismissNotice();
}

final class RetryLoadTrips extends TripListEvent {
  const RetryLoadTrips();
}

final class RefreshTrips extends TripListEvent {
  const RefreshTrips();
}

final class TripSeatsBooked extends TripListEvent {
  const TripSeatsBooked({
    required this.tripId,
    required this.seatsBooked,
  });

  final String tripId;
  final int seatsBooked;

  @override
  List<Object?> get props => [tripId, seatsBooked];
}
