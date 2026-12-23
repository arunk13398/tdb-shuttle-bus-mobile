part of 'trip_list_bloc.dart';

enum TripListStatus {
  initial,
  loading,
  loaded,
  empty,
  error,
}

class TripSelection extends Equatable {
  const TripSelection({
    required this.routeId,
    required this.dateIst,
  });

  final String routeId;
  final DateTime dateIst;

  @override
  List<Object?> get props => [routeId, dateIst];
}

class TripListState extends Equatable {
  const TripListState({
    required this.status,
    required this.routes,
    required this.trips,
    required this.availableDates,
    required this.selectedDateIst,
    required this.nowUtc,
    this.selectedRouteId,
    this.errorMessage,
    this.noticeMessage,
    this.selectionHistory = const [],
  });

  factory TripListState.initial({required DateTime nowUtc}) {
    final todayIst = istCalendarDate(nowUtc);
    final dates = List<DateTime>.generate(
      7,
      (offset) => DateTime.utc(
        todayIst.year,
        todayIst.month,
        todayIst.day + offset,
      ),
    );
    return TripListState(
      status: TripListStatus.initial,
      routes: const [],
      trips: const [],
      availableDates: dates,
      selectedDateIst: todayIst,
      nowUtc: nowUtc,
    );
  }

  final TripListStatus status;
  final List<ShuttleRoute> routes;
  final List<Trip> trips;
  final List<DateTime> availableDates;
  final DateTime selectedDateIst;
  final DateTime nowUtc;
  final String? selectedRouteId;
  final String? errorMessage;
  final String? noticeMessage;
  final List<TripSelection> selectionHistory;

  bool get canGoBack => selectionHistory.isNotEmpty;

  ShuttleRoute? get selectedRoute {
    final id = selectedRouteId;
    if (id == null) return null;
    for (final route in routes) {
      if (route.id == id) return route;
    }
    return null;
  }

  TripListState copyWith({
    TripListStatus? status,
    List<ShuttleRoute>? routes,
    List<Trip>? trips,
    List<DateTime>? availableDates,
    DateTime? selectedDateIst,
    DateTime? nowUtc,
    String? selectedRouteId,
    String? errorMessage,
    bool clearError = false,
    String? noticeMessage,
    bool clearNotice = false,
    List<TripSelection>? selectionHistory,
  }) {
    return TripListState(
      status: status ?? this.status,
      routes: routes ?? this.routes,
      trips: trips ?? this.trips,
      availableDates: availableDates ?? this.availableDates,
      selectedDateIst: selectedDateIst ?? this.selectedDateIst,
      nowUtc: nowUtc ?? this.nowUtc,
      selectedRouteId: selectedRouteId ?? this.selectedRouteId,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      noticeMessage: clearNotice ? null : (noticeMessage ?? this.noticeMessage),
      selectionHistory: selectionHistory ?? this.selectionHistory,
    );
  }

  @override
  List<Object?> get props => [
        status,
        routes,
        trips,
        availableDates,
        selectedDateIst,
        nowUtc,
        selectedRouteId,
        errorMessage,
        noticeMessage,
        selectionHistory,
      ];
}
