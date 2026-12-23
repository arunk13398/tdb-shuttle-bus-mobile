import 'package:flutter/material.dart';
import 'package:shuttle_bus/l10n/app_localizations.dart';

import '../../routing/route_path.dart';
import '../../widgets/page_transition.dart';
import '../../widgets/shimmer/shuttle_shimmers.dart';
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

  Future<String> _defaultResolveRoute() async => '/${RoutePath.trips}';

  @override
  Widget build(BuildContext context) {
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final title = l10n?.appTitle ?? 'Shuttle Bus';
    final subtitle = l10n?.splashSubtitle ?? 'Pilgrim Express • IST';

    return AnimatedSplashScreen.withScreenRouteFunction(
      animationDuration: animationDuration,
      duration: duration,
      splashTransition: SplashTransition.fadeTransition,
      pageTransitionType: PageTransitionType.fade,
      backgroundColor: const Color(0xFF0E1116),
      splash: Semantics(
        label: '$title. $subtitle',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF0B64D9).withValues(alpha: 0.18),
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF0B64D9).withValues(alpha: 0.5),
                ),
              ),
              child: const Icon(
                Icons.directions_bus_rounded,
                size: 56,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 1.0,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 24),
            ShimmerProgressBar(
              width: 112,
              height: 4,
              baseColor: const Color(0xFF0B64D9).withValues(alpha: 0.35),
              highlightColor: const Color(0xFF60A5FA),
            ),
          ],
        ),
      ),
      screenRouteFunction: resolveRoute ?? _defaultResolveRoute,
    );
  }
}
