import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shuttle_bus/api/api_exception.dart';
import 'package:shuttle_bus/api/models.dart';
import 'package:shuttle_bus/api/shuttle_api.dart';
import 'package:shuttle_bus/core/ist.dart';
import 'package:shuttle_bus/src/routing/deep_link_parser.dart';

import '../repo/trip_selection_storage.dart';

part 'trip_list_event.dart';
part 'trip_list_state.dart';

/// Allows overlapping requests to start immediately instead of queuing so that
/// `_requestSequence` always discards stale responses when users switch fast.
EventTransformer<T> _concurrentTransformer<T>() {
  return (events, mapper) {
    final controller = StreamController<T>();
    final subscriptions = <StreamSubscription<T>>[];
    var inputDone = false;

    final inputSub = events.listen(
      (event) {
        late final StreamSubscription<T> sub;
        sub = mapper(event).listen(
          controller.add,
          onError: controller.addError,
          onDone: () {
            subscriptions.remove(sub);
            if (inputDone && subscriptions.isEmpty && !controller.isClosed) {
              controller.close();
            }
          },
        );
        subscriptions.add(sub);
      },
      onError: controller.addError,
      onDone: () {
        inputDone = true;
        if (subscriptions.isEmpty && !controller.isClosed) {
          controller.close();
        }
      },
    );

    controller.onCancel = () async {
      await inputSub.cancel();
      for (final sub in List<StreamSubscription<T>>.from(subscriptions)) {
        await sub.cancel();
      }
      subscriptions.clear();
    };

    return controller.stream;
  };
}

class TripListBloc extends Bloc<TripListEvent, TripListState> {
  TripListBloc(
    this._api, {
    DateTime Function()? clock,
    TripSelectionStorage? storage,
  })  : _clock = clock ?? _defaultClock,
        _storage = storage ?? SharedPrefsTripSelectionStorage(),
        super(
          TripListState.initial(nowUtc: (clock ?? _defaultClock)().toUtc()),
        ) {
    on<TripListEvent>(
      _onEvent,
      transformer: _concurrentTransformer(),
    );
  }

  final ShuttleApi _api;
  final DateTime Function() _clock;
  final TripSelectionStorage _storage;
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

  Future<void> _onEvent(
    TripListEvent event,
    Emitter<TripListState> emit,
  ) async {
    switch (event) {
      case InitializeTripList():
        await _onInitialize(emit);
      case ApplyDeepLink():
        await _onApplyDeepLink(event, emit);
      case SelectRoute():
        await _onSelectRoute(event, emit);
      case SelectDate():
        await _onSelectDate(event, emit);
      case RestorePreviousSelection():
        await _onRestorePreviousSelection(emit);
      case DismissNotice():
        emit(state.copyWith(clearNotice: true));
      case RetryLoadTrips():
        await _onRetry(emit);
      case RefreshTrips():
        await _onRefresh(emit);
      case TripSeatsBooked():
        _onTripSeatsBooked(event, emit);
    }
  }

  Future<void> _onInitialize(Emitter<TripListState> emit) async {
    await _loadRoutesAndTrips(emit, useSavedSelection: true);
  }

  Future<void> _onApplyDeepLink(
    ApplyDeepLink event,
    Emitter<TripListState> emit,
  ) async {
    final hasParams =
        (event.routeParam != null && event.routeParam!.trim().isNotEmpty) ||
            (event.dateParam != null && event.dateParam!.trim().isNotEmpty);

    if (!hasParams) {
      if (state.routes.isEmpty) {
        await _loadRoutesAndTrips(emit, useSavedSelection: true);
      }
      return;
    }

    if (state.routes.isEmpty) {
      await _loadRoutesAndTrips(
        emit,
        useSavedSelection: false,
        deepLinkRouteParam: event.routeParam,
        deepLinkDateParam: event.dateParam,
      );
      return;
    }

    final nowUtc = _nowUtc();
    final dates = _buildDateWindow(nowUtc);
    final resolved = _resolveSelection(
      routes: state.routes,
      dates: dates,
      requestedRouteId: event.routeParam,
      requestedDateRaw: event.dateParam,
      isDeepLink: true,
    );

    final nextHistory = _pushHistory(
      state.selectionHistory,
      currentRouteId: state.selectedRouteId,
      currentDateIst: state.selectedDateIst,
      nextRouteId: resolved.routeId,
      nextDateIst: resolved.dateIst,
    );

    emit(
      state.copyWith(
        status: TripListStatus.loading,
        availableDates: dates,
        selectedRouteId: resolved.routeId,
        selectedDateIst: resolved.dateIst,
        nowUtc: nowUtc,
        noticeMessage: resolved.noticeMessage,
        clearNotice: resolved.noticeMessage == null,
        clearError: true,
        selectionHistory: nextHistory,
      ),
    );

    await _saveSelection(resolved.routeId, resolved.dateIst);
    await _loadTrips(
      routeId: resolved.routeId,
      dateIst: resolved.dateIst,
      emit: emit,
    );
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

    final nextHistory = _pushHistory(
      state.selectionHistory,
      currentRouteId: state.selectedRouteId,
      currentDateIst: state.selectedDateIst,
      nextRouteId: event.routeId,
      nextDateIst: state.selectedDateIst,
    );

    emit(
      state.copyWith(
        selectedRouteId: event.routeId,
        status: TripListStatus.loading,
        clearError: true,
        clearNotice: true,
        selectionHistory: nextHistory,
      ),
    );

    await _saveSelection(event.routeId, state.selectedDateIst);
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

    if (isSameCalendarDate(normalized, state.selectedDateIst) &&
        (state.status == TripListStatus.loaded ||
            state.status == TripListStatus.empty)) {
      return;
    }

    final nextHistory = _pushHistory(
      state.selectionHistory,
      currentRouteId: state.selectedRouteId,
      currentDateIst: state.selectedDateIst,
      nextRouteId: state.selectedRouteId,
      nextDateIst: normalized,
    );

    emit(
      state.copyWith(
        selectedDateIst: normalized,
        status: TripListStatus.loading,
        clearError: true,
        clearNotice: true,
        selectionHistory: nextHistory,
      ),
    );

    final routeId = state.selectedRouteId;
    if (routeId == null) {
      await _loadRoutesAndTrips(
        emit,
        useSavedSelection: false,
        deepLinkDateParam: formatIstDateKey(normalized),
      );
      return;
    }

    await _saveSelection(routeId, normalized);
    await _loadTrips(routeId: routeId, dateIst: normalized, emit: emit);
  }

  Future<void> _onRestorePreviousSelection(
    Emitter<TripListState> emit,
  ) async {
    if (state.selectionHistory.isEmpty) return;

    final previous = state.selectionHistory.last;
    final remaining = state.selectionHistory
        .sublist(0, state.selectionHistory.length - 1);

    emit(
      state.copyWith(
        selectedRouteId: previous.routeId,
        selectedDateIst: previous.dateIst,
        status: TripListStatus.loading,
        clearError: true,
        clearNotice: true,
        selectionHistory: remaining,
      ),
    );

    await _saveSelection(previous.routeId, previous.dateIst);
    await _loadTrips(
      routeId: previous.routeId,
      dateIst: previous.dateIst,
      emit: emit,
    );
  }

  Future<void> _onRetry(Emitter<TripListState> emit) async {
    if (state.routes.isEmpty || state.selectedRouteId == null) {
      await _loadRoutesAndTrips(emit, useSavedSelection: true);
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

  Future<void> _onRefresh(Emitter<TripListState> emit) async {
    if (state.routes.isEmpty || state.selectedRouteId == null) {
      await _loadRoutesAndTrips(emit, useSavedSelection: true);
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
      final nextRemaining =
          (trip.remainingSeats - event.seatsBooked).clamp(0, trip.capacity);
      return trip.copyWith(remainingSeats: nextRemaining);
    }).toList(growable: false);

    emit(
      state.copyWith(
        trips: updatedTrips,
        nowUtc: _nowUtc(),
      ),
    );
  }

  List<TripSelection> _pushHistory(
    List<TripSelection> history, {
    required String? currentRouteId,
    required DateTime currentDateIst,
    required String? nextRouteId,
    required DateTime nextDateIst,
  }) {
    if (currentRouteId == null) return history;
    final sameRoute = currentRouteId == nextRouteId;
    final sameDate = isSameCalendarDate(currentDateIst, nextDateIst);
    if (sameRoute && sameDate) return history;
    return [
      ...history,
      TripSelection(routeId: currentRouteId, dateIst: currentDateIst),
    ];
  }

  _ResolvedSelection _resolveSelection({
    required List<ShuttleRoute> routes,
    required List<DateTime> dates,
    String? requestedRouteId,
    String? requestedDateRaw,
    DateTime? savedDateIst,
    required bool isDeepLink,
  }) {
    final notices = <String>[];
    final firstRoute = routes.first;
    final todayIst = dates.first;
    final lastDateIst = dates.last;

    String routeId = firstRoute.id;
    final trimmedRoute = requestedRouteId?.trim();
    if (trimmedRoute != null && trimmedRoute.isNotEmpty) {
      final exists = routes.any((r) => r.id == trimmedRoute);
      if (exists) {
        routeId = trimmedRoute;
      } else if (isDeepLink) {
        notices.add(
          'Route "$trimmedRoute" is invalid. Showing ${firstRoute.origin} → ${firstRoute.destination}.',
        );
      }
    }

    DateTime dateIst = todayIst;
    final trimmedDate = requestedDateRaw?.trim();
    if (trimmedDate != null && trimmedDate.isNotEmpty) {
      final parsed = parseIstDateParam(trimmedDate);
      if (parsed == null) {
        if (isDeepLink) {
          notices.add(
            'Date "$trimmedDate" is invalid. Showing ${formatIstShortDate(todayIst)}.',
          );
        }
      } else if (parsed.isBefore(todayIst)) {
        if (isDeepLink) {
          notices.add(
            'Date "$trimmedDate" is in the past. Showing ${formatIstShortDate(todayIst)}.',
          );
        }
      } else if (parsed.isAfter(lastDateIst)) {
        if (isDeepLink) {
          notices.add(
            'Date "$trimmedDate" is outside the next 7 days. Showing ${formatIstShortDate(todayIst)}.',
          );
        }
      } else {
        dateIst = parsed;
      }
    } else if (savedDateIst != null &&
        !savedDateIst.isBefore(todayIst) &&
        !savedDateIst.isAfter(lastDateIst)) {
      dateIst = savedDateIst;
    }

    return _ResolvedSelection(
      routeId: routeId,
      dateIst: dateIst,
      noticeMessage: notices.isEmpty ? null : notices.join(' '),
    );
  }

  Future<void> _saveSelection(String routeId, DateTime dateIst) async {
    try {
      await _storage.save(routeId: routeId, dateIst: dateIst);
    } catch (_) {
      // Persistence failures should not block viewing or booking trips.
    }
  }

  Future<SavedTripSelection> _readSavedSelection() async {
    try {
      return await _storage.read();
    } catch (_) {
      return const SavedTripSelection();
    }
  }

  Future<void> _loadRoutesAndTrips(
    Emitter<TripListState> emit, {
    required bool useSavedSelection,
    String? deepLinkRouteParam,
    String? deepLinkDateParam,
  }) async {
    final requestId = ++_requestSequence;
    final nowUtc = _nowUtc();
    final dates = _buildDateWindow(nowUtc);

    emit(
      state.copyWith(
        status: TripListStatus.loading,
        availableDates: dates,
        selectedDateIst: dates.first,
        nowUtc: nowUtc,
        clearError: true,
        clearNotice: true,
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

      SavedTripSelection saved = const SavedTripSelection();
      if (useSavedSelection) {
        saved = await _readSavedSelection();
        if (requestId != _requestSequence) return;
      }

      final isDeepLink =
          deepLinkRouteParam != null || deepLinkDateParam != null;
      final resolved = _resolveSelection(
        routes: routes,
        dates: dates,
        requestedRouteId: isDeepLink ? deepLinkRouteParam : saved.routeId,
        requestedDateRaw: isDeepLink ? deepLinkDateParam : null,
        savedDateIst: isDeepLink ? null : saved.dateIst,
        isDeepLink: isDeepLink,
      );

      emit(
        state.copyWith(
          routes: routes,
          selectedRouteId: resolved.routeId,
          selectedDateIst: resolved.dateIst,
          noticeMessage: resolved.noticeMessage,
          clearNotice: resolved.noticeMessage == null,
          nowUtc: _nowUtc(),
        ),
      );

      await _saveSelection(resolved.routeId, resolved.dateIst);
      if (requestId != _requestSequence) return;

      await _loadTrips(
        routeId: resolved.routeId,
        dateIst: resolved.dateIst,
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

class _ResolvedSelection {
  const _ResolvedSelection({
    required this.routeId,
    required this.dateIst,
    this.noticeMessage,
  });

  final String routeId;
  final DateTime dateIst;
  final String? noticeMessage;
}
