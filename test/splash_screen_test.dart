import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shuttle_bus/main_bloc_provider.dart';
import 'package:shuttle_bus/src/core/flavors/build_config.dart';
import 'package:shuttle_bus/src/core/flavors/environment.dart';
import 'package:shuttle_bus/src/core/services/shared_pref_service/pref_utils.dart';
import 'package:shuttle_bus/src/feature/splash/animated_splash_screen.dart';
import 'package:shuttle_bus/src/feature/splash/splash_screen.dart';
import 'package:shuttle_bus/src/feature/trips/trip_list_screen.dart';
import 'package:shuttle_bus/src/localization/app_localization.dart';
import 'package:shuttle_bus/src/routing/app_router_config.dart';

Widget _buildRouterApp() {
  final router = AppRouter.returnRouter();
  return MainBlocProvider(
    child: MaterialApp.router(
      routerConfig: router,
      localizationsDelegates: const [
        AppLocalizationDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', 'US'),
        Locale('es', 'US'),
      ],
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    BuildConfig.instantiate(
      envType: Environment.dev,
      envConfig: Environment.dev.buildConfig,
    );
  });

  group('SplashScreen & AppRouter', () {
    testWidgets('navigates from SplashScreen to TripListScreen', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await PrefServices().init();

      await tester.pumpWidget(_buildRouterApp());
      expect(find.byType(SplashScreen), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 900));
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(SplashScreen), findsNothing);
      expect(find.byType(TripListScreen), findsOneWidget);

      // Drain simulated MockShuttleApi timers started by TripListScreen.
      await tester.pump(const Duration(seconds: 4));
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('cancels pending navigation timer cleanly on dispose',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await PrefServices().init();

      await tester.pumpWidget(
        const MaterialApp(
          home: SplashScreen(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 900));

      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      await tester.pumpAndSettle();
    });

    testWidgets('AnimatedSplashScreen supports IconData splash', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: AnimatedSplashScreen(
            splash: Icons.star,
            disableNavigation: true,
          ),
        ),
      );

      expect(find.byIcon(Icons.star), findsOneWidget);
    });
  });
}
