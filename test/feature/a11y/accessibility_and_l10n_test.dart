import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shuttle_bus/api/api_exception.dart';
import 'package:shuttle_bus/api/models.dart';
import 'package:shuttle_bus/api/shuttle_api.dart';
import 'package:shuttle_bus/core/ist.dart';
import 'package:shuttle_bus/l10n/app_localizations.dart';
import 'package:shuttle_bus/src/core/localization/locale_bloc.dart';
import 'package:shuttle_bus/src/feature/bookings/bloc/my_bookings_bloc.dart';
import 'package:shuttle_bus/src/feature/bookings/my_bookings_screen.dart';
import 'package:shuttle_bus/src/feature/bookings/repo/i_bookings.dart';
import 'package:shuttle_bus/src/feature/trips/bloc/trip_list_bloc.dart';
import 'package:shuttle_bus/src/feature/trips/repo/i_trips.dart';
import 'package:shuttle_bus/src/feature/trips/repo/trips_repo.dart';
import 'package:shuttle_bus/src/feature/trips/trip_list_screen.dart';
import 'package:shuttle_bus/src/feature/trips/widget/booking_form_sheet.dart';

class _TestShuttleApi implements ShuttleApi {
  _TestShuttleApi({
    required this.routes,
    required this.trips,
    this.bookings = const [],
  });

  final List<ShuttleRoute> routes;
  final List<Trip> trips;
  final List<BookingDetails> bookings;

  @override
  Future<List<ShuttleRoute>> getRoutes() async => routes;

  @override
  Future<List<Trip>> getTrips(String routeId, DateTime date) async =>
      trips.where((t) => t.routeId == routeId).toList(growable: false);

  @override
  Future<Booking> createBooking(BookingRequest request) async {
    return Booking(
      id: 'BKG-A11Y-1',
      tripId: request.tripId,
      name: request.name,
      phone: request.phone,
      seats: request.seats,
      status: BookingStatus.confirmed,
    );
  }

  @override
  Future<List<BookingDetails>> getBookings(String phone) async => bookings;

  @override
  Future<Booking> cancelBooking(String bookingId) async {
    throw BookingNotFoundException(bookingId);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // 2026-12-23 07:00 IST == 2026-12-23 01:30 UTC
  final nowUtc = DateTime.utc(2026, 12, 23, 1, 30);
  const routes = [
    ShuttleRoute(id: 'NLK-PMB', origin: 'Nilakkal', destination: 'Pamba'),
    ShuttleRoute(id: 'PMB-NLK', origin: 'Pamba', destination: 'Nilakkal'),
  ];
  final trips = [
    Trip(
      id: 'T-OPEN',
      routeId: 'NLK-PMB',
      // 2026-12-23 12:00 IST == 2026-12-23 06:30 UTC
      departureUtc: DateTime.utc(2026, 12, 23, 6, 30),
      capacity: 40,
      remainingSeats: 10,
    ),
    Trip(
      id: 'T-FULL',
      routeId: 'NLK-PMB',
      departureUtc: DateTime.utc(2026, 12, 23, 8, 30),
      capacity: 40,
      remainingSeats: 0,
    ),
    Trip(
      id: 'T-DEP',
      routeId: 'NLK-PMB',
      // 2026-12-23 00:00 IST == 2026-12-22 18:30 UTC
      departureUtc: DateTime.utc(2026, 12, 22, 18, 30),
      capacity: 40,
      remainingSeats: 15,
    ),
  ];

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget buildTripsApp({
    required ShuttleApi api,
    LocaleBloc? localeBloc,
    TextScaler textScaler = TextScaler.noScaling,
  }) {
    final ownedLocaleBloc = localeBloc ?? LocaleBloc();
    final tripsRepo = ITrips(api);
    return RepositoryProvider<TripsRepo>.value(
      value: tripsRepo,
      child: MultiBlocProvider(
        providers: [
          if (localeBloc != null)
            BlocProvider<LocaleBloc>.value(value: localeBloc)
          else
            BlocProvider<LocaleBloc>(create: (_) => ownedLocaleBloc),
          BlocProvider<TripListBloc>(
            create: (_) => TripListBloc(tripsRepo, clock: () => nowUtc)
              ..add(const InitializeTripList()),
          ),
        ],
        child: BlocBuilder<LocaleBloc, Locale>(
          builder: (context, locale) {
            return MaterialApp(
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: textScaler),
                child: child!,
              ),
              home: const TripListScreen(),
            );
          },
        ),
      ),
    );
  }

  group('Malayalam localization & persistence', () {
    test('LocaleBloc persists selected language across restarts', () async {
      final bloc1 = LocaleBloc();
      bloc1.add(const SetLocale(Locale('ml')));
      await bloc1.stream.firstWhere((l) => l.languageCode == 'ml');
      await bloc1.close();

      final bloc2 = LocaleBloc();
      bloc2.add(const LoadLocale());
      final restored = await bloc2.stream.firstWhere(
        (l) => l.languageCode == 'ml',
      );
      expect(restored.languageCode, 'ml');
      await bloc2.close();
    });

    testWidgets(
      'switching to Malayalam updates labels, buttons, routes, and IST dates',
      (tester) async {
        final api = _TestShuttleApi(routes: routes, trips: trips);
        await tester.pumpWidget(buildTripsApp(api: api));
        await tester.pumpAndSettle();

        expect(find.text('Shuttle Bus'), findsOneWidget);
        expect(find.text('Nilakkal → Pamba'), findsOneWidget);
        expect(find.text('Book'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('toggle-language-button')));
        await tester.pumpAndSettle();

        expect(find.text('ഷട്ടിൽ ബസ്'), findsOneWidget);
        expect(find.text('നിലയ്ക്കൽ → പമ്പ'), findsOneWidget);
        expect(find.text('ബുക്ക് ചെയ്യുക'), findsOneWidget);
        expect(find.text('ഇന്ന്'), findsOneWidget);

        // Date formatting follows the active Malayalam locale via intl.
        final expectedMlDate =
            DateFormat('EEE, d MMM', 'ml').format(DateTime.utc(2026, 12, 23));
        expect(
          formatIstShortDateLocalized(DateTime.utc(2026, 12, 23), 'ml'),
          expectedMlDate,
        );
        expect(find.text(expectedMlDate), findsOneWidget);
      },
    );
  });

  group('Accessibility guidelines, semantics, and focus', () {
    testWidgets(
      'TripListScreen meets tap target and labeled tap target guidelines',
      (tester) async {
        final handle = tester.ensureSemantics();
        final api = _TestShuttleApi(routes: routes, trips: trips);
        await tester.pumpWidget(buildTripsApp(api: api));
        await tester.pumpAndSettle();

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      },
    );

    testWidgets(
      'BookingFormSheet meets guidelines and labels every form field',
      (tester) async {
        final handle = tester.ensureSemantics();
        final api = _TestShuttleApi(routes: routes, trips: trips);
        await tester.pumpWidget(buildTripsApp(api: api));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('trip-card-T-OPEN')));
        await tester.pumpAndSettle();
        expect(find.byType(BookingFormSheet), findsOneWidget);

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

        final nameSemantics = tester.getSemantics(
          find.byKey(const ValueKey('booking-name-field')),
        );
        final phoneSemantics = tester.getSemantics(
          find.byKey(const ValueKey('booking-phone-field')),
        );
        final decSemantics = tester.getSemantics(
          find.byKey(const ValueKey('seats-decrement')),
        );
        final incSemantics = tester.getSemantics(
          find.byKey(const ValueKey('seats-increment')),
        );

        expect(nameSemantics.label, contains('Full Name'));
        expect(phoneSemantics.label, contains('Mobile Number'));
        expect(decSemantics.tooltip, 'Decrease seats');
        expect(incSemantics.tooltip, 'Increase seats');
        handle.dispose();
      },
    );

    testWidgets(
      'booking success displays live-region banner and moves focus to it',
      (tester) async {
        final handle = tester.ensureSemantics();
        final api = _TestShuttleApi(routes: routes, trips: trips);
        await tester.pumpWidget(buildTripsApp(api: api));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('trip-card-T-OPEN')));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey('booking-name-field')),
          'Ayyappa Pilgrim',
        );
        await tester.enterText(
          find.byKey(const ValueKey('booking-phone-field')),
          '9876543210',
        );
        await tester.tap(find.byKey(const ValueKey('confirm-booking-button')));
        await tester.pumpAndSettle();

        final bannerFinder = find.byKey(const ValueKey('booking-success-banner'));
        expect(bannerFinder, findsOneWidget);

        final bannerElement = tester.element(bannerFinder);
        expect(Focus.of(bannerElement).hasFocus, isTrue);

        final semanticsNode = tester.getSemantics(bannerFinder);
        expect(semanticsNode.label, contains('BKG-A11Y-1'));
        handle.dispose();
      },
    );
  });

  group('Largest system font scale (TextScaler 2.5)', () {
    testWidgets(
      'TripListScreen and BookingFormSheet do not overflow at 2.5x text scale',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final api = _TestShuttleApi(routes: routes, trips: trips);
        await tester.pumpWidget(
          buildTripsApp(
            api: api,
            textScaler: const TextScaler.linear(2.5),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final openCard = find.byKey(const ValueKey('trip-card-T-OPEN'));
        await tester.scrollUntilVisible(
          openCard,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(openCard);
        await tester.pumpAndSettle();
        expect(find.byType(BookingFormSheet), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'MyBookingsScreen does not overflow at 2.5x text scale',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final api = _TestShuttleApi(
          routes: routes,
          trips: trips,
          bookings: [
            BookingDetails(
              booking: const Booking(
                id: 'BKG-LARGE',
                tripId: 'T-OPEN',
                name: 'Pilgrim Name',
                phone: '9876543210',
                seats: 2,
                status: BookingStatus.confirmed,
              ),
              trip: trips.first,
              route: routes.first,
            ),
          ],
        );

        await tester.pumpWidget(
          BlocProvider<MyBookingsBloc>(
            create: (_) => MyBookingsBloc(IBookings(api), clock: () => nowUtc),
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(2.5),
                ),
                child: child!,
              ),
              home: const MyBookingsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.enterText(
          find.byKey(const ValueKey('bookings-phone-field')),
          '9876543210',
        );
        await tester.tap(find.byKey(const ValueKey('bookings-lookup-button')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  });
}
