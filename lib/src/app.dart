import 'package:shuttle_bus/src/routing/app_router_config.dart';
import 'package:shuttle_bus/src/routing/deep_link_parser.dart';
import 'package:shuttle_bus/src/theme/theme.dart';
import 'package:feedback/feedback.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/flavors/build_config.dart';
import 'feature/settings/alerts/bloc/settings_bloc.dart';
import 'localization/app_localization.dart';

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _router = AppRouter.returnRouter();

  @override
  Widget build(BuildContext context) {
    return BetterFeedback(
      themeMode: ThemeMode.light,
      theme: FeedbackThemeData(
        sheetIsDraggable: true,
        dragHandleColor: Colors.black,
        feedbackSheetColor: Colors.grey[50]!,
        drawColors: [
          Colors.red,
          Colors.green,
          Colors.blue,
          Colors.yellow,
        ],
      ),
      darkTheme: FeedbackThemeData.dark(),
      localizationsDelegates: [
        GlobalFeedbackLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      localeOverride: const Locale('en'),
      mode: FeedbackMode.navigate,
      pixelRatio: 1,
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          return MaterialApp.router(
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(1.0)),
                child: GestureDetector(
                    onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                    child: child!),
              );
            },
            scrollBehavior: const ScrollBehaviorModified(),
            debugShowCheckedModeBanner: false,
            localizationsDelegates: const [
              AppLocalizationDelegate(),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              // CountryLocalizations.delegate,
            ],
            routeInformationParser:
                ShuttleRouteInformationParser(_router.routeInformationParser),
            routerDelegate: _router.routerDelegate,
            routeInformationProvider: _router.routeInformationProvider,
            backButtonDispatcher: _router.backButtonDispatcher,
            locale: state.language,
            themeAnimationCurve: Curves.decelerate,
            title: BuildConfig.instance.config.appName,
            supportedLocales: const [
              Locale('en', 'US'),
              Locale('es', 'US'),
            ],
            localeResolutionCallback: (locale, supportedLocales) {
              for (var supportedLocale in supportedLocales) {
                if (supportedLocale.languageCode == locale?.languageCode &&
                    supportedLocale.countryCode == locale?.countryCode) {
                  return supportedLocale;
                }
              }
              return supportedLocales.first;
            },
            theme: ThemeData.light(useMaterial3: true).copyWith(
              colorScheme: MaterialTheme.lightScheme(),
              textTheme: GoogleFonts.poppinsTextTheme(),
              pageTransitionsTheme:  const PageTransitionsTheme(
                builders: <TargetPlatform, PageTransitionsBuilder>{
                  TargetPlatform.android:
                  PredictiveBackPageTransitionsBuilder(),
                },
              ),
            ),
            darkTheme: ThemeData.dark(useMaterial3: true).copyWith(
                colorScheme: MaterialTheme.darkScheme(),
                textTheme: GoogleFonts.poppinsTextTheme(),
                pageTransitionsTheme:  const PageTransitionsTheme(
                  builders: <TargetPlatform, PageTransitionsBuilder>{
                    TargetPlatform.android:
                    PredictiveBackPageTransitionsBuilder(),
                  },
                )
            ),


            // theme: FlexThemeData.light(
            //   scheme: state.themeColor,
            //   // colorScheme: MaterialTheme.lightScheme(),
            //   surfaceMode: state.themeSurfaceMode,
            //   blendLevel: 7,
            //   subThemesData: const FlexSubThemesData(
            //     blendOnLevel: 10,
            //     blendOnColors: false,
            //     useTextTheme: true,
            //     useM2StyleDividerInM3: true,
            //   ),
            //   visualDensity: FlexColorScheme.comfortablePlatformDensity,
            //   useMaterial3: true,
            //   swapLegacyOnMaterial3: true,
            //   fontFamily: GoogleFonts.poppins().fontFamily,
            // ),

            // darkTheme: ThemeData.dark(useMaterial3: true)
            //     .copyWith(colorScheme: MaterialTheme.darkScheme()),

            // darkTheme: FlexThemeData.dark(
            //   scheme: state.themeColor,
            //   // colorScheme: MaterialTheme.darkScheme(),
            //   surfaceMode: state.themeSurfaceMode,
            //   blendLevel: 13,
            //   subThemesData: const FlexSubThemesData(
            //     blendOnLevel: 20,
            //     useTextTheme: true,
            //     useM2StyleDividerInM3: true,
            //   ),
            //   visualDensity: FlexColorScheme.comfortablePlatformDensity,
            //   useMaterial3: true,
            //   swapLegacyOnMaterial3: true,
            //   fontFamily: GoogleFonts.poppins().fontFamily,
            // ),

            themeMode: state.themeMode,
            themeAnimationStyle: AnimationStyle(
              curve: Easing.legacyAccelerate,
              duration: const Duration(seconds: 1),
            ),
          );
        },
      ),
    );
  }
}

class ScrollBehaviorModified extends ScrollBehavior {
  const ScrollBehaviorModified();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    switch (getPlatform(context)) {
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.android:
        return const ClampingScrollPhysics();
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
        return const ClampingScrollPhysics();
    }
  }
}