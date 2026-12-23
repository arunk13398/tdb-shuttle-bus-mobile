part of 'settings_bloc.dart';

sealed class SettingsEvent extends Equatable {
  const SettingsEvent();
}

final class LoadSettings extends SettingsEvent {
  const LoadSettings();

  @override
  List<Object?> get props => [];
}

final class ToggleThemeMode extends SettingsEvent {
  final ThemeMode themeMode;
  const ToggleThemeMode(this.themeMode);
  @override
  List<Object?> get props => [themeMode];
}

final class ToggleThemeColor extends SettingsEvent {
  final FlexScheme themeColor;
  const ToggleThemeColor(this.themeColor);
  @override
  List<Object?> get props => [themeColor];
}

final class ToggleThemeSurfaceMode extends SettingsEvent {
  final FlexSurfaceMode themeSurfaceMode;
  const ToggleThemeSurfaceMode(this.themeSurfaceMode);
  @override
  List<Object?> get props => [themeSurfaceMode];
}

final class ToggleLanguage extends SettingsEvent {
  final Locale language;
  const ToggleLanguage(this.language);
  @override
  List<Object?> get props => [language];
}

final class ToggleScreenLock extends SettingsEvent {
  final bool screenLock;
  const ToggleScreenLock(this.screenLock);
  @override
  List<Object?> get props => [screenLock];
}

final class ToggleDisplayMessage extends SettingsEvent {
  final bool displayMessage;
  const ToggleDisplayMessage(this.displayMessage);
  @override
  List<Object?> get props => [displayMessage];
}

final class ToggleAllowNotification extends SettingsEvent {
  final bool allowNotification;
  const ToggleAllowNotification(this.allowNotification);
  @override
  List<Object?> get props => [allowNotification];
}

final class LogoutEvent extends SettingsEvent {
  const LogoutEvent();

  @override
  List<Object?> get props => [];
}