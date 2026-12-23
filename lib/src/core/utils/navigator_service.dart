import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NavigatorService {
  static GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static Future<dynamic> pushExtra(
    String routeName,
    BuildContext context, {
    extra,
    Map<String, dynamic> queryParameters = const {},
    Map<String, String> pathParameters = const {},
  }) async {
    return context.pushNamed(routeName,
        extra: extra,
        pathParameters: pathParameters,
        queryParameters: queryParameters);
  }

  static Future<dynamic> push(
    String routeName,
    BuildContext context,
  ) async {
    return context.push('/$routeName');
  }

  static Future<dynamic> pushInTo(
      String routeName, BuildContext context) async {
    return context.push(routeName);
  }

  static Future<dynamic> pushReplacement(
      String routeName, BuildContext context) async {
    return context.pushReplacement('/$routeName');
  }

  static void goBack(BuildContext context) {
    return navigatorKey.currentContext?.pop();
  }

  static Future<dynamic> pushNamedAndRemoveUntil(String routeName,
      {bool routePredicate = false, arguments}) async {
    return navigatorKey.currentState?.pushNamedAndRemoveUntil(
        routeName, (route) => routePredicate,
        arguments: arguments);
  }

  static Future<dynamic> popAndPushNamed(String routeName,
      {dynamic arguments}) async {
    return navigatorKey.currentContext
        ?.replaceNamed(routeName, queryParameters: arguments);
  }
}
