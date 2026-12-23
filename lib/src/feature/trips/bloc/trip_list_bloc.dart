import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shuttle_bus/api/api_exception.dart';
import 'package:shuttle_bus/api/models.dart';
import 'package:shuttle_bus/api/shuttle_api.dart';
import 'package:shuttle_bus/core/ist.dart';

part 'trip_list_event.dart';
part 'trip_list_state.dart';

class TripListBloc extends Bloc<TripListEvent, TripListState> {
  TripListBloc(
    this._api, {
    DateTime Function()? clock,
  })  : _clock = clock ?? _defaultClock,
        super(TripListState.initial(nowUtc: (clock ?? _defaultClock)().toUtc())) {
    on<InitializeTripList>(_onInitialize);
    on<SelectRoute>(_onSelectRoute);
    on<SelectDate>(_onSelectDate);
    on<RetryLoadTrips>(_onRetry);
    on<RefreshTrips>(_onRefresh);
    on<TripSeatsBooked>(_onTripSeatsBooked);
  }

  final ShuttleApi _api;
  final DateTime Function() _clock;
  int _requestSequence = 0;

  static DateTime _defaultClock() => DateTime.now().toUtc();

  DateTime _nowUtc() => _clock().toUtc();

  List<DateTime> _buildDateWindow(DateTime nowUtc) {
    final todayIst = istCalendarDate(nowUtc);
    return List<DateTime>.generate(
      7,
      (offset) => DateTime.utc(
        todayIst.year,
        todayIst.month,
        todayIst.day + offset,
      ),
    );
  }

  Future<void> _onInitialize(
    InitializeTripList event,
    Emitter<TripListState> emit,
  ) async {
    await _loadRoutesAndTrips(emit);
  }

  Future<void> _onSelectRoute(
    SelectRoute event,
    Emitter<TripListState> emit,
  ) async {
    if (event.routeId == state.selectedRouteId &&
        (state.status == TripListStatus.loaded ||
            state.status == TripListStatus.empty)) {
      return;
    }
    emit(
      state.copyWith(
        selectedRouteId: event.routeId,
        status: TripListStatus.loading,
        clearError: true,
      ),
    );
    await _loadTrips(
      routeId: event.routeId,
      dateIst: state.selectedDateIst,
      emit: emit,
    );
  }

  Future<void> _onSelectDate(
    SelectDate event,
    Emitter<TripListState> emit,
  ) async {
    final normalized = DateTime.utc(
      event.dateIst.year,
      event.dateIst.month,
      event.dateIst.day,
    );
    emit(
      state.copyWith(
        selectedDateIst: normalized,
        status: TripListStatus.loading,
        clearError: true,
      ),
    );

    final routeId = state.selectedRouteId;
    if (routeId == null) {
      await _loadRoutesAndTrips(emit, preferredDateIst: normalized);
      return;
    }
    await _loadTrips(routeId: routeId, dateIst: normalized, emit: emit);
  }

  Future<void> _onRetry(
    RetryLoadTrips event,
    Emitter<TripListState> emit,
  ) async {
    if (state.routes.isEmpty || state.selectedRouteId == null) {
      await _loadRoutesAndTrips(emit, preferredDateIst: state.selectedDateIst);
      return;
    }
    emit(
      state.copyWith(
        status: TripListStatus.loading,
        clearError: true,
      ),
    );
    await _loadTrips(
      routeId: state.selectedRouteId!,
      dateIst: state.selectedDateIst,
      emit: emit,
    );
  }

  Future<void> _onRefresh(
    RefreshTrips event,
    Emitter<TripListState> emit,
  ) async {
    if (state.routes.isEmpty || state.selectedRouteId == null) {
      await _loadRoutesAndTrips(emit, preferredDateIst: state.selectedDateIst);
      return;
    }
    await _loadTrips(
      routeId: state.selectedRouteId!,
      dateIst: state.selectedDateIst,
      emit: emit,
    );
  }

  void _onTripSeatsBooked(
    TripSeatsBooked event,
    Emitter<TripListState> emit,
  ) {
    final updatedTrips = state.trips.map((trip) {
      if (trip.id != event.tripId) return trip;
      final nextRemaining = (trip.remainingSeats - event.seatsBooked)
          .clamp(0, trip.capacity);
      return trip.copyWith(remainingSeats: nextRemaining);
    }).toList(growable: false);

    emit(
      state.copyWith(
        trips: updatedTrips,
        nowUtc: _nowUtc(),
      ),
    );
  }

  Future<void> _loadRoutesAndTrips(
    Emitter<TripListState> emit, {
    DateTime? preferredDateIst,
  }) async {
    final requestId = ++_requestSequence;
    final nowUtc = _nowUtc();
    final dates = _buildDateWindow(nowUtc);
    final targetDate = preferredDateIst ?? dates.first;

    emit(
      state.copyWith(
        status: TripListStatus.loading,
        availableDates: dates,
        selectedDateIst: targetDate,
        nowUtc: nowUtc,
        clearError: true,
      ),
    );

    try {
      final routes = await _api.getRoutes();
      if (requestId != _requestSequence) return;

      if (routes.isEmpty) {
        emit(
          state.copyWith(
            status: TripListStatus.empty,
            routes: const [],
            trips: const [],
            nowUtc: _nowUtc(),
          ),
        );
        return;
      }

      final routeId = state.selectedRouteId != null &&
              routes.any((r) => r.id == state.selectedRouteId)
          ? state.selectedRouteId!
          : routes.first.id;

      emit(
        state.copyWith(
          routes: routes,
          selectedRouteId: routeId,
          nowUtc: _nowUtc(),
        ),
      );

      await _loadTrips(
        routeId: routeId,
        dateIst: targetDate,
        emit: emit,
        existingRequestId: requestId,
      );
    } on ApiException catch (e) {
      if (requestId != _requestSequence) return;
      emit(
        state.copyWith(
          status: TripListStatus.error,
          errorMessage: e.message,
          nowUtc: _nowUtc(),
        ),
      );
    } catch (_) {
      if (requestId != _requestSequence) return;
      emit(
        state.copyWith(
          status: TripListStatus.error,
          errorMessage: 'Unable to load shuttle routes. Please try again.',
          nowUtc: _nowUtc(),
        ),
      );
    }
  }

  Future<void> _loadTrips({
    required String routeId,
    required DateTime dateIst,
    required Emitter<TripListState> emit,
    int? existingRequestId,
  }) async {
    final requestId = existingRequestId ?? ++_requestSequence;

    try {
      final trips = await _api.getTrips(routeId, dateIst);
      if (requestId != _requestSequence) return;

      emit(
        state.copyWith(
          status: trips.isEmpty ? TripListStatus.empty : TripListStatus.loaded,
          trips: trips,
          nowUtc: _nowUtc(),
          clearError: true,
        ),
      );
    } on ApiException catch (e) {
      if (requestId != _requestSequence) return;
      emit(
        state.copyWith(
          status: TripListStatus.error,
          trips: const [],
          errorMessage: e.message,
          nowUtc: _nowUtc(),
        ),
      );
    } catch (_) {
      if (requestId != _requestSequence) return;
      emit(
        state.copyWith(
          status: TripListStatus.error,
          trips: const [],
          errorMessage: 'Unable to load trips. Please try again.',
          nowUtc: _nowUtc(),
        ),
      );
    }
  }
}
