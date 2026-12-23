import 'package:flutter/widgets.dart';
import 'package:shuttle_bus/core/ist.dart';

import 'route_path.dart';

const String shuttleDeepLinkScheme = 'tdbshuttle';
const String shuttleTripsHost = 'trips';

/// Maps incoming custom-scheme deep links such as
/// `tdbshuttle://trips?route=NLK-PMB&date=2026-12-27` (where `trips` is the
/// URI host rather than the path) into an in-app GoRouter location.
///
/// Returns `null` when [uri] does not need redirecting.
String? resolveDeepLinkRedirect(Uri uri) {
  if (uri.scheme == shuttleDeepLinkScheme && uri.host == shuttleTripsHost) {
    final query = uri.queryParameters;
    return Uri(
      path: '/${RoutePath.trips}',
      queryParameters: query.isEmpty ? null : query,
    ).toString();
  }
  return null;
}

/// Builds a shareable custom-scheme deep link for the selected [routeId] and
/// IST calendar [dateIst].
Uri buildTripsDeepLink({
  required String routeId,
  required DateTime dateIst,
}) {
  return Uri(
    scheme: shuttleDeepLinkScheme,
    host: shuttleTripsHost,
    queryParameters: {
      'route': routeId,
      'date': formatIstDateKey(dateIst),
    },
  );
}

/// Normalizes custom-scheme `tdbshuttle://trips?...` URIs before handing them
/// to `go_router` 13.x, whose parser calls `Uri.origin` (valid only for
/// `http`/`https`) before running `redirect`.
class ShuttleRouteInformationParser extends RouteInformationParser<Object> {
  const ShuttleRouteInformationParser(this._delegate);

  final RouteInformationParser<Object> _delegate;

  RouteInformation _normalize(RouteInformation routeInformation) {
    final redirected = resolveDeepLinkRedirect(routeInformation.uri);
    if (redirected == null) return routeInformation;
    return RouteInformation(
      uri: Uri.parse(redirected),
      state: routeInformation.state,
    );
  }

  @override
  Future<Object> parseRouteInformation(RouteInformation routeInformation) {
    return _delegate.parseRouteInformation(_normalize(routeInformation));
  }

  @override
  Future<Object> parseRouteInformationWithDependencies(
    RouteInformation routeInformation,
    BuildContext context,
  ) {
    return _delegate.parseRouteInformationWithDependencies(
      _normalize(routeInformation),
      context,
    );
  }

  @override
  RouteInformation? restoreRouteInformation(Object configuration) {
    return _delegate.restoreRouteInformation(configuration);
  }
}

final RegExp _isoDatePattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

/// Parses a strict `YYYY-MM-DD` query parameter into a UTC date-only
/// [DateTime] representing an IST calendar date.
///
/// Returns `null` if [raw] is missing, malformed, or not a valid calendar date
/// (for example `2026-02-31`).
DateTime? parseIstDateParam(String? raw) {
  if (raw == null) return null;
  final trimmed = raw.trim();
  final match = _isoDatePattern.firstMatch(trimmed);
  if (match == null) return null;

  final year = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final day = int.parse(match.group(3)!);

  final candidate = DateTime.utc(year, month, day);
  if (candidate.year != year ||
      candidate.month != month ||
      candidate.day != day) {
    return null;
  }
  return candidate;
}
