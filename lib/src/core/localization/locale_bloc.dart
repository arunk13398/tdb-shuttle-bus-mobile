import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shuttle_bus/api/models.dart';
import 'package:shuttle_bus/l10n/app_localizations.dart';
import 'package:shuttle_bus/src/core/services/shared_pref_service/sharedPrefKeys.dart';

sealed class LocaleEvent extends Equatable {
  const LocaleEvent();

  @override
  List<Object?> get props => [];
}

final class LoadLocale extends LocaleEvent {
  const LoadLocale();
}

final class SetLocale extends LocaleEvent {
  const SetLocale(this.locale);

  final Locale locale;

  @override
  List<Object?> get props => [locale];
}

final class ToggleLocale extends LocaleEvent {
  const ToggleLocale();
}

class LocaleBloc extends Bloc<LocaleEvent, Locale> {
  LocaleBloc({
    Locale initialLocale = const Locale('en'),
    Future<SharedPreferences> Function()? getPreferences,
  })  : _getPreferences = getPreferences ?? SharedPreferences.getInstance,
        super(initialLocale) {
    on<LoadLocale>(_onLoadLocale);
    on<SetLocale>(_onSetLocale);
    on<ToggleLocale>(_onToggleLocale);
  }

  static const Set<String> supportedLanguageCodes = {'en', 'ml'};
  final Future<SharedPreferences> Function() _getPreferences;

  Future<void> _onLoadLocale(
    LoadLocale event,
    Emitter<Locale> emit,
  ) async {
    final prefs = await _getPreferences();
    final savedCode = prefs.getString(SharedPrefKey.preferredLocaleCode);
    if (savedCode != null && supportedLanguageCodes.contains(savedCode)) {
      emit(Locale(savedCode));
    }
  }

  Future<void> _onSetLocale(
    SetLocale event,
    Emitter<Locale> emit,
  ) async {
    final code = event.locale.languageCode;
    if (!supportedLanguageCodes.contains(code)) return;
    emit(Locale(code));
    final prefs = await _getPreferences();
    await prefs.setString(SharedPrefKey.preferredLocaleCode, code);
  }

  Future<void> _onToggleLocale(
    ToggleLocale event,
    Emitter<Locale> emit,
  ) async {
    final nextCode = state.languageCode == 'en' ? 'ml' : 'en';
    emit(Locale(nextCode));
    final prefs = await _getPreferences();
    await prefs.setString(SharedPrefKey.preferredLocaleCode, nextCode);
  }
}

/// Maps known pilgrim shuttle stop names to localized strings.
String localizedPlaceName(String raw, AppLocalizations l10n) {
  switch (raw.trim().toLowerCase()) {
    case 'nilakkal':
      return l10n.placeNilakkal;
    case 'pamba':
      return l10n.placePamba;
    case 'erumeli':
      return l10n.placeErumeli;
    default:
      return raw;
  }
}

/// Returns a localized route display string such as `Nilakkal → Pamba`.
String localizedRouteLabel(ShuttleRoute route, AppLocalizations l10n) {
  return '${localizedPlaceName(route.origin, l10n)} → '
      '${localizedPlaceName(route.destination, l10n)}';
}
