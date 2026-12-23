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
            title: 'Shuttle Bus',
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
              tooltipTheme: TooltipThemeData(
                preferBelow: true,
                verticalOffset: 24,
                waitDuration: const Duration(milliseconds: 350),
                showDuration: const Duration(seconds: 2),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF0E1116),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFF0B64D9).withValues(alpha: 0.6),
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x280E1116),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                textStyle: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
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
              tooltipTheme: TooltipThemeData(
                preferBelow: true,
                verticalOffset: 24,
                waitDuration: const Duration(milliseconds: 350),
                showDuration: const Duration(seconds: 2),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFF3B82F6).withValues(alpha: 0.6),
                  ),
                ),
                textStyle: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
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
