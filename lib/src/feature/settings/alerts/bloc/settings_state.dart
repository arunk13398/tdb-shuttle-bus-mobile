part of 'settings_bloc.dart';

// sealed class SettingsState extends Equatable {
//   const SettingsState();
// }
//
// final class SettingsInitial extends SettingsState {
//   @override
//   List<Object> get props => [];
// }


@immutable
class SettingsState extends Equatable {
  final ThemeMode themeMode;
  final FlexScheme themeColor;
  final FlexSurfaceMode themeSurfaceMode;
  final Locale language;
  final bool screenLock;
  final bool allowNotification;
  final bool displayMessage;

  const SettingsState({
    required this.themeMode,
    required this.themeColor,
    required this.themeSurfaceMode,
    required this.language,
    required this.screenLock,
    required this.allowNotification,
    required this.displayMessage,
  });
  factory SettingsState.initial() {
    return const SettingsState(
      themeMode: ThemeMode.light,
      themeColor: FlexScheme.cyanM3,
      themeSurfaceMode: FlexSurfaceMode.level,
      language: Locale('en', 'US'),
      screenLock: false,
      displayMessage: false,
      allowNotification: false,
    );
  }
  SettingsState copyWith({
    ThemeMode? themeMode,
    FlexScheme? themeColor,
    FlexSurfaceMode? themeSurfaceMode,
    Locale? language,
    bool? screenLock,
    bool? allowNotification,
    bool? displayMessage,
  }) {
    return SettingsState(
        themeMode: themeMode ?? this.themeMode,
        themeColor: themeColor ?? this.themeColor,
        themeSurfaceMode: themeSurfaceMode ?? this.themeSurfaceMode,
        language: language ?? this.language,
        screenLock: screenLock ?? this.screenLock,
        allowNotification: allowNotification ?? this.allowNotification,
        displayMessage: displayMessage ?? this.displayMessage);
  }

  @override
  List<Object> get props => [
    themeMode,
    themeColor,
    themeSurfaceMode,
    language,
    screenLock,
    allowNotification,
    displayMessage
  ];
}
