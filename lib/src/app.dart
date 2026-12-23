import 'package:feedback/feedback.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shuttle_bus/l10n/app_localizations.dart';
import 'package:shuttle_bus/src/core/localization/locale_bloc.dart';
import 'package:shuttle_bus/src/routing/app_router_config.dart';
import 'package:shuttle_bus/src/routing/deep_link_parser.dart';
import 'package:shuttle_bus/src/theme/theme.dart';

import 'core/flavors/build_config.dart';
import 'localization/app_localization.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _router = AppRouter.returnRouter();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocaleBloc, Locale>(
      builder: (context, activeLocale) {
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
          child: MaterialApp.router(
            builder: (context, child) {
              return GestureDetector(
                onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                child: child!,
              );
            },
            scrollBehavior: const ScrollBehaviorModified(),
            debugShowCheckedModeBanner: false,
            localizationsDelegates: const [
              ...AppLocalizations.localizationsDelegates,
              AppLocalizationDelegate(),
            ],
            routeInformationParser:
                ShuttleRouteInformationParser(_router.routeInformationParser),
            routerDelegate: _router.routerDelegate,
            routeInformationProvider: _router.routeInformationProvider,
            backButtonDispatcher: _router.backButtonDispatcher,
            locale: activeLocale,
            themeAnimationCurve: Curves.decelerate,
            title: BuildConfig.instance.config.appName,
            supportedLocales: AppLocalizations.supportedLocales,
            localeResolutionCallback: (locale, supportedLocales) {
              for (final supportedLocale in supportedLocales) {
                if (supportedLocale.languageCode == locale?.languageCode) {
                  return supportedLocale;
                }
              }
              return supportedLocales.first;
            },
            theme: ThemeData.light(useMaterial3: true).copyWith(
              colorScheme: MaterialTheme.lightScheme(),
              textTheme: GoogleFonts.poppinsTextTheme(),
              pageTransitionsTheme: const PageTransitionsTheme(
                builders: <TargetPlatform, PageTransitionsBuilder>{
                  TargetPlatform.android:
                      PredictiveBackPageTransitionsBuilder(),
                },
              ),
            ),
            darkTheme: ThemeData.dark(useMaterial3: true).copyWith(
              colorScheme: MaterialTheme.darkScheme(),
              textTheme: GoogleFonts.poppinsTextTheme(),
              pageTransitionsTheme: const PageTransitionsTheme(
                builders: <TargetPlatform, PageTransitionsBuilder>{
                  TargetPlatform.android:
                      PredictiveBackPageTransitionsBuilder(),
                },
              ),
            ),
            themeMode: ThemeMode.system,
            themeAnimationStyle: AnimationStyle(
              curve: Easing.legacyAccelerate,
              duration: const Duration(seconds: 1),
            ),
          ),
        );
      },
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
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
        return const ClampingScrollPhysics();
    }
  }
}
