import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shuttle_bus/api/api_exception.dart';
import 'package:shuttle_bus/api/models.dart';
import 'package:shuttle_bus/api/shuttle_api.dart';
import 'package:shuttle_bus/l10n/app_localizations.dart';
import 'package:shuttle_bus/src/core/localization/locale_bloc.dart';
import 'package:shuttle_bus/src/feature/trips/bloc/trip_list_bloc.dart';
import 'package:shuttle_bus/src/feature/trips/repo/i_trips.dart';
import 'package:shuttle_bus/src/feature/trips/repo/trip_selection_storage.dart';
import 'package:shuttle_bus/src/feature/trips/repo/trips_repo.dart';
import 'package:shuttle_bus/src/feature/trips/trip_list_screen.dart';
import 'package:shuttle_bus/src/routing/app_router_config.dart';
import 'package:shuttle_bus/src/routing/deep_link_parser.dart';

class _InMemorySelectionStorage implements TripSelectionStorage {
  _InMemorySelectionStorage({SavedTripSelection? initial})
      : saved = initial ?? const SavedTripSelection();

  SavedTripSelection saved;

  @override
  Future<SavedTripSelection> read() async => saved;

  @override
  Future<void> save({
    required String routeId,
    required DateTime dateIst,
  }) async {
    saved = SavedTripSelection(routeId: routeId, dateIst: dateIst);
  }
}

class _RacingShuttleApi implements ShuttleApi {
  _RacingShuttleApi({
    required this.routes,
    this.onGetTrips,
  });

  final List<ShuttleRoute> routes;
  final Future<List<Trip>> Function(String routeId, DateTime date)? onGetTrips;

  @override
  Future<List<ShuttleRoute>> getRoutes() async => routes;

  @override
  Future<List<Trip>> getTrips(String routeId, DateTime date) async {
    if (onGetTrips != null) {
      return onGetTrips!(routeId, date);
    }
    return [
      Trip(
        id: '${routeId}_${date.year}-${date.month}-${date.day}',
        routeId: routeId,
        departureUtc: DateTime.utc(date.year, date.month, date.day, 6, 30),
        capacity: 40,
        remainingSeats: 10,
      ),
    ];
  }

  @override
  Future<Booking> createBooking(BookingRequest request) async {
    throw TripNotFoundException(request.tripId);
  }

  @override
  Future<List<BookingDetails>> getBookings(String phone) async => const [];

  @override
  Future<Booking> cancelBooking(String bookingId) async {
    throw BookingNotFoundException(bookingId);
  }
}

void main() {
  // 2026-12-23 07:00 IST == 2026-12-23 01:30 UTC
  final nowUtc = DateTime.utc(2026, 12, 23, 1, 30);
  const routes = [
    ShuttleRoute(id: 'NLK-PMB', origin: 'Nilakkal', destination: 'Pamba'),
    ShuttleRoute(id: 'PMB-NLK', origin: 'Pamba', destination: 'Nilakkal'),
    ShuttleRoute(id: 'ERM-PMB', origin: 'Erumeli', destination: 'Pamba'),
  ];

  group('Deep link parsing & redirect', () {
    test('redirects tdbshuttle://trips host URI to /trips with query params', () {
      final uri =
          Uri.parse('tdbshuttle://trips?route=NLK-PMB&date=2026-12-27');
      expect(uri.host, 'trips');
      expect(uri.path, isEmpty);
      expect(
        resolveDeepLinkRedirect(uri),
        '/trips?route=NLK-PMB&date=2026-12-27',
      );
    });

    test('returns null for already-normalized in-app routes', () {
      expect(
        resolveDeepLinkRedirect(
          Uri.parse('/trips?route=NLK-PMB&date=2026-12-27'),
        ),
        isNull,
      );
    });

    test('parses strict YYYY-MM-DD dates and rejects invalid calendar dates',
        () {
      expect(parseIstDateParam('2026-12-27'), DateTime.utc(2026, 12, 27));
      expect(parseIstDateParam('2026-02-31'), isNull);
      expect(parseIstDateParam('27-12-2026'), isNull);
      expect(parseIstDateParam(null), isNull);
    });
  });

  group('State restoration & stale responses (BLoC)', () {
    test('persists route and date and restores them on reopen', () async {
      final storage = _InMemorySelectionStorage();
      final api = _RacingShuttleApi(routes: routes);

      final firstBloc = TripListBloc(
        ITrips(api),
        clock: () => nowUtc,
        storage: storage,
      );
      firstBloc.add(const InitializeTripList());
      await firstBloc.stream
          .firstWhere((s) => s.status == TripListStatus.loaded);

      final targetDate = DateTime.utc(2026, 12, 27);
      firstBloc.add(const SelectRoute('PMB-NLK'));
      await firstBloc.stream.firstWhere(
        (s) => s.selectedRouteId == 'PMB-NLK' && s.status == TripListStatus.loaded,
      );
      firstBloc.add(SelectDate(targetDate));
      await firstBloc.stream.firstWhere(
        (s) =>
            s.selectedDateIst == targetDate &&
            s.status == TripListStatus.loaded,
      );
      await firstBloc.close();

      // Reopen a fresh bloc backed by the same storage.
      final secondBloc = TripListBloc(
        ITrips(api),
        clock: () => nowUtc,
        storage: storage,
      );
      secondBloc.add(const InitializeTripList());
      final restored = await secondBloc.stream
          .firstWhere((s) => s.status == TripListStatus.loaded);

      expect(restored.selectedRouteId, 'PMB-NLK');
      expect(restored.selectedDateIst, targetDate);
      await secondBloc.close();
    });

    test('deep link overrides saved selection', () async {
      final storage = _InMemorySelectionStorage(
        initial: SavedTripSelection(
          routeId: 'ERM-PMB',
          dateIst: DateTime.utc(2026, 12, 25),
        ),
      );
      final api = _RacingShuttleApi(routes: routes);
      final bloc = TripListBloc(
        ITrips(api),
        clock: () => nowUtc,
        storage: storage,
      );

      bloc.add(
        const ApplyDeepLink(
          routeParam: 'NLK-PMB',
          dateParam: '2026-12-27',
        ),
      );
      final state = await bloc.stream
          .firstWhere((s) => s.status == TripListStatus.loaded);

      expect(state.selectedRouteId, 'NLK-PMB');
      expect(state.selectedDateIst, DateTime.utc(2026, 12, 27));
      expect(state.noticeMessage, isNull);
      expect(storage.saved.routeId, 'NLK-PMB');
      expect(storage.saved.dateIst, DateTime.utc(2026, 12, 27));
      await bloc.close();
    });

    test('invalid route or past date shows notice and falls back safely',
        () async {
      final storage = _InMemorySelectionStorage();
      final api = _RacingShuttleApi(routes: routes);
      final bloc = TripListBloc(
        ITrips(api),
        clock: () => nowUtc,
        storage: storage,
      );

      bloc.add(
        const ApplyDeepLink(
          routeParam: 'UNKNOWN-ROUTE',
          dateParam: '2020-01-01',
        ),
      );
      final state = await bloc.stream
          .firstWhere((s) => s.status == TripListStatus.loaded);

      expect(state.selectedRouteId, 'NLK-PMB');
      expect(state.selectedDateIst, DateTime.utc(2026, 12, 23));
      expect(state.noticeMessage, contains('UNKNOWN-ROUTE'));
      expect(state.noticeMessage, contains('past'));
      await bloc.close();
    });

    test('slow earlier response does not overwrite the current selection',
        () async {
      final slowFirst = Completer<List<Trip>>();
      final fastSecond = Completer<List<Trip>>();

      final api = _RacingShuttleApi(
        routes: routes,
        onGetTrips: (routeId, date) {
          if (routeId == 'NLK-PMB') {
            return slowFirst.future;
          }
          if (routeId == 'PMB-NLK') {
            return fastSecond.future;
          }
          return Future.value(const []);
        },
      );

      final storage = _InMemorySelectionStorage();
      final bloc = TripListBloc(
        ITrips(api),
        clock: () => nowUtc,
        storage: storage,
      );

      // Start initial load on NLK-PMB (blocks on slowFirst).
      bloc.add(const InitializeTripList());
      await bloc.stream.firstWhere((s) => s.selectedRouteId == 'NLK-PMB');

      // Quickly switch to PMB-NLK before slowFirst completes.
      bloc.add(const SelectRoute('PMB-NLK'));
      await bloc.stream.firstWhere((s) => s.selectedRouteId == 'PMB-NLK');

      final pmbTrip = Trip(
        id: 'PMB-NLK-FAST',
        routeId: 'PMB-NLK',
        departureUtc: DateTime.utc(2026, 12, 23, 8, 0),
        capacity: 40,
        remainingSeats: 20,
      );
      fastSecond.complete([pmbTrip]);

      final loadedCurrent = await bloc.stream.firstWhere(
        (s) => s.status == TripListStatus.loaded && s.selectedRouteId == 'PMB-NLK',
      );
      expect(loadedCurrent.trips.single.id, 'PMB-NLK-FAST');

      // Now complete the slow earlier NLK-PMB response LATE.
      final staleTrip = Trip(
        id: 'NLK-PMB-STALE',
        routeId: 'NLK-PMB',
        departureUtc: DateTime.utc(2026, 12, 23, 9, 0),
        capacity: 40,
        remainingSeats: 5,
      );
      slowFirst.complete([staleTrip]);
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.selectedRouteId, 'PMB-NLK');
      expect(bloc.state.trips.single.id, 'PMB-NLK-FAST');
      await bloc.close();
    });
  });

  group('Deep link & back navigation (Widget)', () {
    testWidgets('opening deep link via AppRouter selects route and date',
        (tester) async {
      final storage = _InMemorySelectionStorage();
      final api = _RacingShuttleApi(routes: routes);
      final router = AppRouter.returnRouter();
      final parser = ShuttleRouteInformationParser(
        router.routeInformationParser,
      );
      final provider = PlatformRouteInformationProvider(
        initialRouteInformation: RouteInformation(
          uri: Uri.parse('tdbshuttle://trips?route=NLK-PMB&date=2026-12-27'),
          state: router.routeInformationProvider.value.state,
        ),
      );

      final repo = ITrips(api);
      await tester.pumpWidget(
        RepositoryProvider<TripsRepo>.value(
          value: repo,
          child: MultiBlocProvider(
            providers: [
              BlocProvider<LocaleBloc>(create: (_) => LocaleBloc()),
              BlocProvider<TripListBloc>(
                create: (_) => TripListBloc(
                  repo,
                  clock: () => nowUtc,
                  storage: storage,
                ),
              ),
            ],
            child: MaterialApp.router(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routeInformationParser: parser,
              routerDelegate: router.routerDelegate,
              routeInformationProvider: provider,
              backButtonDispatcher: router.backButtonDispatcher,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final routeChip = tester.widget<ChoiceChip>(
        find.byKey(const ValueKey('route-chip-NLK-PMB')),
      );
      final dateChip = tester.widget<ChoiceChip>(
        find.byKey(const ValueKey('date-chip-2026-12-27')),
      );
      expect(routeChip.selected, isTrue);
      expect(dateChip.selected, isTrue);
    });

    testWidgets('system back returns to the previous route/date selection',
        (tester) async {
      final storage = _InMemorySelectionStorage();
      final api = _RacingShuttleApi(routes: routes);

      final repo = ITrips(api);
      await tester.pumpWidget(
        RepositoryProvider<TripsRepo>.value(
          value: repo,
          child: MultiBlocProvider(
            providers: [
              BlocProvider<LocaleBloc>(create: (_) => LocaleBloc()),
              BlocProvider<TripListBloc>(
                create: (_) => TripListBloc(
                  repo,
                  clock: () => nowUtc,
                  storage: storage,
                ),
              ),
            ],
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: TripListScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Switch NLK-PMB -> PMB-NLK.
      await tester.tap(find.byKey(const ValueKey('route-chip-PMB-NLK')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ChoiceChip>(find.byKey(const ValueKey('route-chip-PMB-NLK')))
            .selected,
        isTrue,
      );

      // System back restores NLK-PMB.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ChoiceChip>(find.byKey(const ValueKey('route-chip-NLK-PMB')))
            .selected,
        isTrue,
      );
    });

    testWidgets('copy link button copies current deep link to clipboard',
        (tester) async {
      String? copiedText;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            final args = call.arguments as Map<dynamic, dynamic>;
            copiedText = args['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(() {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        );
      });

      final storage = _InMemorySelectionStorage();
      final api = _RacingShuttleApi(routes: routes);

      final repo = ITrips(api);
      await tester.pumpWidget(
        RepositoryProvider<TripsRepo>.value(
          value: repo,
          child: MultiBlocProvider(
            providers: [
              BlocProvider<LocaleBloc>(create: (_) => LocaleBloc()),
              BlocProvider<TripListBloc>(
                create: (_) => TripListBloc(
                  repo,
                  clock: () => nowUtc,
                  storage: storage,
                ),
              ),
            ],
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: TripListScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('copy-deep-link-button')));
      await tester.pumpAndSettle();

      const expectedLink = 'tdbshuttle://trips?route=NLK-PMB&date=2026-12-23';
      expect(copiedText, expectedLink);
      expect(find.text('Link copied: $expectedLink'), findsOneWidget);
    });
  });
}
