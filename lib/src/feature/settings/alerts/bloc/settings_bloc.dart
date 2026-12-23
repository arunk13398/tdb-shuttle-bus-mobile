import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'settings_event.dart';
part 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final Future<SharedPreferences> Function() _getPreferences;

  SettingsBloc({Future<SharedPreferences> Function()? getPreferences})
      : _getPreferences = getPreferences ?? SharedPreferences.getInstance,
        super(SettingsState.initial()) {
    on<SettingsEvent>(
      _onSettingsEvent,
      // Process events sequentially so initial LoadSettings and async saves
      // never race or overwrite newer toggles.
      transformer: (events, mapper) => events.asyncExpand(mapper),
    );
    add(const LoadSettings());
  }

  Future<void> _onSettingsEvent(
      SettingsEvent event, Emitter<SettingsState> emit) async {
    switch (event) {
      case LoadSettings():
        await _onLoadSettings(emit);
      case ToggleThemeMode():
        await _emitAndSave(
            emit, state.copyWith(themeMode: event.themeMode));
      case ToggleThemeColor():
        await _emitAndSave(
            emit, state.copyWith(themeColor: event.themeColor));
      case ToggleThemeSurfaceMode():
        await _emitAndSave(
            emit, state.copyWith(themeSurfaceMode: event.themeSurfaceMode));
      case ToggleLanguage():
        await _emitAndSave(emit, state.copyWith(language: event.language));
      case ToggleScreenLock():
        await _emitAndSave(
            emit, state.copyWith(screenLock: event.screenLock));
      case ToggleDisplayMessage():
        await _emitAndSave(
            emit, state.copyWith(displayMessage: event.displayMessage));
      case ToggleAllowNotification():
        await _emitAndSave(
            emit, state.copyWith(allowNotification: event.allowNotification));
      case LogoutEvent():
        await _emitAndSave(
          emit,
          state.copyWith(
            screenLock: false,
            displayMessage: true,
            allowNotification: true,
          ),
        );
    }
  }

  Future<void> _emitAndSave(
      Emitter<SettingsState> emit, SettingsState nextState) async {
    emit(nextState);
    await _saveSettings(nextState);
  }

  Future<void> _onLoadSettings(Emitter<SettingsState> emit) async {
    final SharedPreferences prefs = await _getPreferences();
    final defaults = SettingsState.initial();

    final int? themeModeIndex = prefs.getInt('themeMode');
    final ThemeMode themeMode = themeModeIndex != null &&
            themeModeIndex >= 0 &&
            themeModeIndex < ThemeMode.values.length
        ? ThemeMode.values[themeModeIndex]
        : defaults.themeMode;

    final int? themeColorIndex = prefs.getInt('themeColor');
    final FlexScheme themeColor = themeColorIndex != null &&
            themeColorIndex >= 0 &&
            themeColorIndex < FlexScheme.values.length
        ? FlexScheme.values[themeColorIndex]
        : defaults.themeColor;

    final int? themeSurfaceModeIndex = prefs.getInt('themeSurfaceMode');
    final FlexSurfaceMode themeSurfaceMode = themeSurfaceModeIndex != null &&
            themeSurfaceModeIndex >= 0 &&
            themeSurfaceModeIndex < FlexSurfaceMode.values.length
        ? FlexSurfaceMode.values[themeSurfaceModeIndex]
        : defaults.themeSurfaceMode;

    final Locale language = prefs.containsKey('language')
        ? ((prefs.getString('language') ?? 'en') == 'en'
            ? const Locale('en', 'US')
            : const Locale('es', 'US'))
        : defaults.language;

    final bool screenLock = prefs.getBool('screenLock') ?? defaults.screenLock;
    final bool displayMessage =
        prefs.getBool('displayMessage') ?? defaults.displayMessage;
    final bool allowNotification =
        prefs.getBool('allowNotification') ?? defaults.allowNotification;

    emit(SettingsState(
      themeMode: themeMode,
      themeColor: themeColor,
      themeSurfaceMode: themeSurfaceMode,
      language: language,
      screenLock: screenLock,
      displayMessage: displayMessage,
      allowNotification: allowNotification,
    ));
  }

  Future<void> _saveSettings(SettingsState nextState) async {
    final SharedPreferences prefs = await _getPreferences();

    await prefs.setInt('themeMode', nextState.themeMode.index);
    await prefs.setInt('themeColor', nextState.themeColor.index);
    await prefs.setInt('themeSurfaceMode', nextState.themeSurfaceMode.index);
    await prefs.setString('language', nextState.language.languageCode);
    await prefs.setBool('screenLock', nextState.screenLock);
    await prefs.setBool('displayMessage', nextState.displayMessage);
    await prefs.setBool('allowNotification', nextState.allowNotification);
  }
}
