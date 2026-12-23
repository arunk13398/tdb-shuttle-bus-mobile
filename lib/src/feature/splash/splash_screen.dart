import 'package:flutter/material.dart';

import '../../core/services/shared_pref_service/pref_utils.dart';
import '../../core/services/shared_pref_service/sharedPrefKeys.dart';
import '../../routing/route_path.dart';
import '../../widgets/page_transition.dart';
import 'animated_splash_screen.dart';

class SplashScreen extends StatelessWidget {
  final Duration animationDuration;
  final int duration;
  final Future<String> Function()? resolveRoute;

  const SplashScreen({
    super.key,
    this.animationDuration = const Duration(milliseconds: 800),
    this.duration = 1500,
    this.resolveRoute,
  });

  Future<String> _defaultResolveRoute() async {
    final isLoggedIn = PrefServices.getBool(SharedPrefKey.isLoggedIn) ?? false;
    return isLoggedIn ? '/${RoutePath.settings}' : '/${RoutePath.login}';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedSplashScreen.withScreenRouteFunction(
      animationDuration: animationDuration,
      duration: duration,
      splashTransition: SplashTransition.fadeTransition,
      pageTransitionType: PageTransitionType.fade,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      splash: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.layers_rounded,
              size: 56,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          CircularProgressIndicator(
            strokeWidth: 2.5,
            color: colorScheme.primary,
          ),
        ],
      ),
      screenRouteFunction: resolveRoute ?? _defaultResolveRoute,
    );
  }
}
