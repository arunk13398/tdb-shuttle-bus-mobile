import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../routing/route_path.dart';
import '../../widgets/custom_image_view.dart';
import '../../widgets/page_transition.dart';

enum SplashType { simpleSplash, backgroundScreenReturn }

enum SplashTransition {
  slideTransition,
  scaleTransition,
  rotationTransition,
  sizeTransition,
  fadeTransition,
  decoratedBoxTransition,
}

class AnimatedSplashScreen extends StatefulWidget {
  final PageTransitionType transitionType;

  final SplashTransition splashTransition;

  final Future<dynamic> Function()? function;

  final Animatable<dynamic>? customAnimation;

  final Color? backgroundColor;

  final SplashType type;

  final bool centered;

  final bool disableNavigation;

  final dynamic splash;

  final int duration;

  final Curve curve;

  final Duration? animationDuration;

  final double? splashIconSize;

  final String? nextRoute;

  factory AnimatedSplashScreen({
    Key? key,
    Curve curve = Curves.easeInCirc,
    Future<dynamic> Function()? function,
    int duration = 2500,
    required dynamic splash,
    Color? backgroundColor,
    Animatable<dynamic>? customTween,
    bool centered = true,
    bool disableNavigation = false,
    SplashTransition? splashTransition,
    PageTransitionType? pageTransitionType,
    Duration? animationDuration,
    double? splashIconSize,
    String? nextRoute,
  }) {
    return AnimatedSplashScreen._internal(
      key: key,
      backgroundColor: backgroundColor,
      animationDuration: animationDuration,
      transitionType: pageTransitionType ?? PageTransitionType.bottomToTop,
      splashTransition: splashTransition ?? SplashTransition.fadeTransition,
      splashIconSize: splashIconSize,
      customAnimation: customTween,
      function: function,
      nextRoute: nextRoute,
      duration: duration,
      centered: centered,
      disableNavigation: disableNavigation,
      splash: splash,
      type: SplashType.simpleSplash,
      curve: curve,
    );
  }

  factory AnimatedSplashScreen.withScreenFunction({
    Key? key,
    Curve curve = Curves.easeInCirc,
    bool centered = true,
    bool disableNavigation = false,
    int duration = 2500,
    required dynamic splash,
    required Future<Widget> Function() screenFunction,
    Animatable<dynamic>? customTween,
    Color? backgroundColor,
    SplashTransition? splashTransition,
    PageTransitionType? pageTransitionType,
    Duration? animationDuration,
    double? splashIconSize,
  }) {
    return AnimatedSplashScreen._internal(
      key: key,
      type: SplashType.backgroundScreenReturn,
      animationDuration: animationDuration,
      transitionType: pageTransitionType ?? PageTransitionType.bottomToTop,
      splashTransition: splashTransition ?? SplashTransition.fadeTransition,
      backgroundColor: backgroundColor,
      splashIconSize: splashIconSize,
      customAnimation: customTween,
      function: screenFunction,
      duration: duration,
      centered: centered,
      disableNavigation: disableNavigation,
      nextRoute: null,
      splash: splash,
      curve: curve,
    );
  }

  factory AnimatedSplashScreen.withScreenRouteFunction({
    Key? key,
    Curve curve = Curves.easeInCirc,
    bool centered = true,
    bool disableNavigation = false,
    int duration = 2500,
    required dynamic splash,
    required Future<String> Function() screenRouteFunction,
    Animatable<dynamic>? customTween,
    Color? backgroundColor,
    SplashTransition? splashTransition,
    PageTransitionType? pageTransitionType,
    Duration? animationDuration,
    double? splashIconSize,
  }) {
    return AnimatedSplashScreen._internal(
      key: key,
      type: SplashType.backgroundScreenReturn,
      animationDuration: animationDuration,
      transitionType: pageTransitionType ?? PageTransitionType.bottomToTop,
      splashTransition: splashTransition ?? SplashTransition.fadeTransition,
      backgroundColor: backgroundColor,
      splashIconSize: splashIconSize,
      customAnimation: customTween,
      function: screenRouteFunction,
      duration: duration,
      centered: centered,
      disableNavigation: disableNavigation,
      nextRoute: null,
      splash: splash,
      curve: curve,
    );
  }

  const AnimatedSplashScreen._internal({
    super.key,
    required this.animationDuration,
    required this.splashTransition,
    required this.customAnimation,
    required this.backgroundColor,
    required this.transitionType,
    required this.splashIconSize,
    required this.function,
    required this.duration,
    required this.centered,
    required this.disableNavigation,
    required this.splash,
    required this.curve,
    required this.type,
    required this.nextRoute,
  });

  @override
  State<AnimatedSplashScreen> createState() => _AnimatedSplashScreenState();
}

class _AnimatedSplashScreenState extends State<AnimatedSplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<dynamic> _animation;
  Timer? _navigationTimer;
  Completer<void>? _delayCompleter;

  AnimatedSplashScreen get w => widget;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: w.animationDuration ?? const Duration(milliseconds: 800),
      vsync: this,
    );

    final Animatable<dynamic> animatable = w.customAnimation ??
        switch (w.splashTransition) {
          SplashTransition.slideTransition => Tween<Offset>(
              end: Offset.zero,
              begin: const Offset(1, 0),
            ),
          SplashTransition.decoratedBoxTransition => DecorationTween(
              end: const BoxDecoration(color: Colors.black87),
              begin: const BoxDecoration(color: Colors.redAccent),
            ),
          _ => Tween<double>(begin: 0.0, end: 1.0),
        };

    _animation = animatable.animate(
      CurvedAnimation(parent: _animationController, curve: w.curve),
    );

    _animationController.addStatusListener(_onAnimationStatus);
    _animationController.forward();
  }

  void _onAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _doTransition();
    }
  }

  Future<void> _doTransition() async {
    if (!mounted) return;
    if (w.disableNavigation) {
      return;
    }

    final delay = Duration(milliseconds: w.duration < 100 ? 100 : w.duration);
    final completer = Completer<void>();
    _delayCompleter = completer;
    _navigationTimer = Timer(delay, () {
      if (!completer.isCompleted) {
        completer.complete();
      }
    });

    dynamic functionResult;
    if (w.function != null) {
      functionResult = await w.function!();
    }

    await completer.future;
    if (!mounted) return;

    if (w.type == SplashType.backgroundScreenReturn) {
      if (functionResult is String && functionResult.isNotEmpty) {
        GoRouter.maybeOf(context)?.go(functionResult);
      } else if (functionResult is Widget) {
        await Navigator.of(context).pushReplacement(
          PageTransition<void>(
            type: w.transitionType,
            child: functionResult,
          ),
        );
      }
      return;
    }

    final targetRoute = w.nextRoute ?? '/${RoutePath.login}';
    GoRouter.maybeOf(context)?.go(targetRoute);
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    if (_delayCompleter != null && !_delayCompleter!.isCompleted) {
      _delayCompleter!.complete();
    }
    _animationController.removeStatusListener(_onAnimationStatus);
    _animationController.dispose();
    super.dispose();
  }

  Widget _buildSplashContent() {
    final size =
        w.splashIconSize ?? MediaQuery.of(context).size.shortestSide * 0.2;

    final Widget splashChild;
    if (w.splash is Widget) {
      splashChild = w.splash as Widget;
    } else if (w.splash is IconData) {
      splashChild = Icon(
        w.splash as IconData,
        size: size,
        color: Theme.of(context).colorScheme.primary,
      );
    } else if (w.splash is String) {
      splashChild = CustomImageView(
        imagePath: w.splash as String,
        height: size,
        width: size,
      );
    } else {
      splashChild = const SizedBox.shrink();
    }

    final Widget aligned = w.centered ? Center(child: splashChild) : splashChild;

    return _getTransition(
      child: Hero(
        tag: 'Logo',
        child: aligned,
      ),
    );
  }

  Widget _getTransition({required Widget child}) {
    switch (w.splashTransition) {
      case SplashTransition.slideTransition:
        return SlideTransition(
          position: _animation as Animation<Offset>,
          child: child,
        );

      case SplashTransition.scaleTransition:
        return ScaleTransition(
          scale: _animation as Animation<double>,
          child: child,
        );

      case SplashTransition.rotationTransition:
        return RotationTransition(
          turns: _animation as Animation<double>,
          child: child,
        );

      case SplashTransition.sizeTransition:
        return SizeTransition(
          sizeFactor: _animation as Animation<double>,
          child: child,
        );

      case SplashTransition.fadeTransition:
        return FadeTransition(
          opacity: _animation as Animation<double>,
          child: child,
        );

      case SplashTransition.decoratedBoxTransition:
        return DecoratedBoxTransition(
          decoration: _animation as Animation<Decoration>,
          child: child,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          w.backgroundColor ?? Theme.of(context).colorScheme.surface,
      body: _buildSplashContent(),
    );
  }
}
