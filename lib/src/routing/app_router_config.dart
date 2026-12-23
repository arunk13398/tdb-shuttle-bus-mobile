import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/utils/navigator_service.dart';
import '../feature/Login/login_screen.dart';
import '../feature/settings/settings_screen.dart';
import '../feature/splash/splash_screen.dart';
import '../feature/trips/trip_list_screen.dart';
import 'deep_link_parser.dart';
import 'route_path.dart';

class AppRouter {
  static GoRouter returnRouter({String? initialLocation}) {
    final resolvedInitial = initialLocation == null
        ? '/${RoutePath.trips}'
        : (resolveDeepLinkRedirect(Uri.parse(initialLocation)) ??
            initialLocation);

    final GoRouter router = GoRouter(
      observers: [GoRouterObserver()],
      debugLogDiagnostics: kDebugMode,
      onException: (context, state, router) {},
      overridePlatformDefaultLocation: false,
      restorationScopeId: 'Shuttle Bus',
      requestFocus: true,
      redirectLimit: 5,
      navigatorKey: NavigatorService.navigatorKey,
      initialLocation: resolvedInitial,
      redirect: (context, state) => resolveDeepLinkRedirect(state.uri),
      routes: [
        GoRoute(
          name: RoutePath.trips,
          path: '/${RoutePath.trips}',
          pageBuilder: (context, state) {
            final routeParam = state.uri.queryParameters['route'];
            final dateParam = state.uri.queryParameters['date'];
            return buildPageWithDefaultTransition<void>(
              context: context,
              state: state,
              child: TripListScreen(
                deepLinkRoute: routeParam,
                deepLinkDate: dateParam,
              ),
            );
          },
        ),
        GoRoute(
          name: RoutePath.splashRoute,
          path: RoutePath.root,
          pageBuilder: (context, state) {
            return buildPageWithDefaultTransition<void>(
              context: context,
              state: state,
              child: const SplashScreen(),
            );
          },
        ),
        GoRoute(
          name: RoutePath.login,
          path: '/${RoutePath.login}',
          pageBuilder: (context, state) {
            return buildPageWithDefaultTransition<void>(
              context: context,
              state: state,
              child: const LoginScreen(),
            );
          },
        ),
        GoRoute(
          name: RoutePath.settings,
          path: '/${RoutePath.settings}',
          pageBuilder: (context, state) {
            return buildPageWithDefaultTransition<void>(
              context: context,
              state: state,
              child: const SettingsScreen(),
            );
          },
        ),
      ],
    );
    return router;
  }
}

CustomTransitionPage<T> buildPageWithDefaultTransition<T>({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) {
  const Offset begin = Offset(1.0, 0.0);
  const Offset end = Offset.zero;

  return CustomTransitionPage<T>(
    reverseTransitionDuration: const Duration(milliseconds: 300),
    transitionDuration: const Duration(milliseconds: 300),
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final slideAnimation = Tween<Offset>(
        begin: begin,
        end: end,
      ).animate(
        CurvedAnimation(
          parent: animation,
          curve: Curves.ease,
        ),
      );

      return SlideTransition(
        position: slideAnimation,
        child: child,
      );
    },
  );
}

class GoRouterObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    debugPrint('GoRouterObserver didPush: $route');
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    debugPrint('GoRouterObserver didPop: $route');
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    debugPrint('GoRouterObserver didRemove: $route');
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    debugPrint('GoRouterObserver didReplace: $newRoute');
  }
}