import 'package:shuttle_bus/main_bloc_provider.dart';
import 'package:shuttle_bus/src/core/flavors/build_config.dart';
import 'package:shuttle_bus/src/core/flavors/environment.dart';
import 'package:shuttle_bus/src/core/services/shared_pref_service/pref_utils.dart';
import 'package:shuttle_bus/src/core/services/shared_pref_service/sharedPrefKeys.dart';
import 'package:shuttle_bus/src/feature/Login/login_screen.dart';
import 'package:shuttle_bus/src/feature/settings/settings_screen.dart';
import 'package:shuttle_bus/src/feature/splash/animated_splash_screen.dart';
import 'package:shuttle_bus/src/feature/splash/splash_screen.dart';
import 'package:shuttle_bus/src/localization/app_localization.dart';
import 'package:shuttle_bus/src/routing/app_router_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
    testWidgets('navigates from SplashScreen to LoginScreen when not logged in',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        SharedPrefKey.isLoggedIn: false,
      });
      await PrefServices().init();

      await tester.pumpWidget(_buildRouterApp());
      expect(find.byType(SplashScreen), findsOneWidget);

      // Complete fade animation (800ms) + splash duration (1500ms) + route transition (300ms).
      await tester.pump(const Duration(milliseconds: 900));
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pumpAndSettle();

      expect(find.byType(SplashScreen), findsNothing);
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('navigates from SplashScreen to SettingsScreen when logged in',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        SharedPrefKey.isLoggedIn: true,
      });
      await PrefServices().init();

      await tester.pumpWidget(_buildRouterApp());
      expect(find.byType(SplashScreen), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 900));
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pumpAndSettle();

      expect(find.byType(SplashScreen), findsNothing);
      expect(find.byType(SettingsScreen), findsOneWidget);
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

      // Replace widget before 1500ms splash duration finishes.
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
