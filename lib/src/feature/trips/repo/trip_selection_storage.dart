import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shuttle_bus/core/ist.dart';
import 'package:shuttle_bus/src/core/services/shared_pref_service/sharedPrefKeys.dart';
import 'package:shuttle_bus/src/routing/deep_link_parser.dart';

/// Persisted route and IST date selection for restoring app state.
class SavedTripSelection extends Equatable {
  const SavedTripSelection({
    this.routeId,
    this.dateIst,
  });

  final String? routeId;
  final DateTime? dateIst;

  bool get isEmpty => routeId == null && dateIst == null;

  @override
  List<Object?> get props => [routeId, dateIst];
}

abstract interface class TripSelectionStorage {
  Future<SavedTripSelection> read();

  Future<void> save({
    required String routeId,
    required DateTime dateIst,
  });
}

class SharedPrefsTripSelectionStorage implements TripSelectionStorage {
  SharedPrefsTripSelectionStorage({
    Future<SharedPreferences> Function()? getPreferences,
  }) : _getPreferences = getPreferences ?? SharedPreferences.getInstance;

  final Future<SharedPreferences> Function() _getPreferences;

  @override
  Future<SavedTripSelection> read() async {
    final prefs = await _getPreferences();
    final routeId = prefs.getString(SharedPrefKey.selectedRouteId);
    final rawDate = prefs.getString(SharedPrefKey.selectedDateIst);
    final dateIst = parseIstDateParam(rawDate);

    return SavedTripSelection(
      routeId: (routeId != null && routeId.isNotEmpty) ? routeId : null,
      dateIst: dateIst,
    );
  }

  @override
  Future<void> save({
    required String routeId,
    required DateTime dateIst,
  }) async {
    final prefs = await _getPreferences();
    await Future.wait([
      prefs.setString(SharedPrefKey.selectedRouteId, routeId),
      prefs.setString(SharedPrefKey.selectedDateIst, formatIstDateKey(dateIst)),
    ]);
  }
}
