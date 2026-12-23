import 'package:shuttle_bus/main_bloc_provider.dart';
import 'package:shuttle_bus/src/core/services/shared_pref_service/pref_utils.dart';
import 'package:shuttle_bus/src/core/services/shared_pref_service/sharedPrefKeys.dart';
import 'package:shuttle_bus/src/core/utils/api_failure.dart';
import 'package:shuttle_bus/src/feature/Login/bloc/login_bloc.dart';
import 'package:shuttle_bus/src/feature/Login/model/login_check_model.dart';
import 'package:shuttle_bus/src/feature/Login/repo/login_repo.dart';
import 'package:shuttle_bus/src/feature/settings/alerts/bloc/settings_bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLoginRepo implements LoginRepo {
  Either<ApiFailure, String> loginResult = const Right('Success');
  Either<ApiFailure, String> refreshResult = const Right('Success');
  String? lastRefreshToken;

  @override
  Future<Either<ApiFailure, String>> login(LoginCheckModel model) async {
    return loginResult;
  }

  @override
  Future<Either<ApiFailure, String>> refreshToken(String refreshToken) async {
    lastRefreshToken = refreshToken;
    return refreshResult;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SettingsBloc', () {
    test('loads persisted settings including displayMessage and guards invalid indices',
        () async {
      SharedPreferences.setMockInitialValues({
        'themeMode': ThemeMode.dark.index,
        'themeColor': 9999,
        'themeSurfaceMode': -1,
        'language': 'es',
        'screenLock': false,
        'displayMessage': true,
        'allowNotification': true,
      });

      final bloc = SettingsBloc();
      await expectLater(
        bloc.stream,
        emits(
          SettingsState(
            themeMode: ThemeMode.dark,
            themeColor: SettingsState.initial().themeColor,
            themeSurfaceMode: SettingsState.initial().themeSurfaceMode,
            language: const Locale('es', 'US'),
            screenLock: false,
            displayMessage: true,
            allowNotification: true,
          ),
        ),
      );
      await bloc.close();
    });

    test('processes LoadSettings before subsequent ToggleThemeMode sequentially',
        () async {
      SharedPreferences.setMockInitialValues({
        'themeMode': ThemeMode.light.index,
      });

      final bloc = SettingsBloc();
      bloc.add(const ToggleThemeMode(ThemeMode.dark));

      await expectLater(
        bloc.stream,
        emitsInOrder([
          SettingsState.initial().copyWith(themeMode: ThemeMode.light),
          SettingsState.initial().copyWith(themeMode: ThemeMode.dark),
        ]),
      );

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('themeMode'), ThemeMode.dark.index);
      await bloc.close();
    });

    test('persists logout state changes without throwing', () async {
      SharedPreferences.setMockInitialValues({
        'screenLock': true,
        'displayMessage': false,
        'allowNotification': false,
      });

      final bloc = SettingsBloc();
      bloc.add(const LogoutEvent());

      await expectLater(
        bloc.stream,
        emitsThrough(
          SettingsState.initial().copyWith(
            screenLock: false,
            displayMessage: true,
            allowNotification: true,
          ),
        ),
      );
      await bloc.close();
    });
  });

  group('LoginBloc', () {
    test('LoginState supports Equatable value equality', () {
      final s1 = LoginState(
        currentState: LoginStates.loginFailure,
        message: String.fromCharCodes('Invalid credentials'.codeUnits),
      );
      final s2 = LoginState(
        currentState: LoginStates.loginFailure,
        message: String.fromCharCodes('Invalid credentials'.codeUnits),
      );
      expect(identical(s1, s2), isFalse);
      expect(s1, equals(s2));
    });

    test('emits loginFailure on error and clears message on subsequent success',
        () async {
      final repo = _FakeLoginRepo()
        ..loginResult =
            const Left(ApiFailure.serverError(message: 'Invalid credentials'));
      final bloc = LoginBloc(repo);

      bloc.add(StartLogin(LoginCheckModel(email: 'a@b.com', password: '123')));
      await expectLater(
        bloc.stream,
        emitsInOrder([
          const LoginState(currentState: LoginStates.loginLoading, message: ''),
          const LoginState(
            currentState: LoginStates.loginFailure,
            message: 'Invalid credentials',
          ),
        ]),
      );

      repo.loginResult = const Right('Success');
      bloc.add(StartLogin(LoginCheckModel(email: 'a@b.com', password: '123')));
      await expectLater(
        bloc.stream,
        emitsInOrder([
          const LoginState(currentState: LoginStates.loginLoading, message: ''),
          const LoginState(currentState: LoginStates.loginSuccess, message: ''),
        ]),
      );

      await bloc.close();
    });

    test('RefreshLogin reads kRefreshToken and fails gracefully when missing',
        () async {
      SharedPreferences.setMockInitialValues({});
      await PrefServices().init();
      final repo = _FakeLoginRepo();
      final bloc = LoginBloc(repo);

      bloc.add(const RefreshLogin());
      await expectLater(
        bloc.stream,
        emitsInOrder([
          const LoginState(currentState: LoginStates.loginLoading, message: ''),
          const LoginState(
            currentState: LoginStates.loginFailure,
            message: 'Refresh token not found',
          ),
        ]),
      );
      expect(repo.lastRefreshToken, isNull);

      await PrefServices.saveString(SharedPrefKey.kRefreshToken, 'refresh-123');
      bloc.add(const RefreshLogin());
      await expectLater(
        bloc.stream,
        emitsInOrder([
          const LoginState(currentState: LoginStates.loginLoading, message: ''),
          const LoginState(
            currentState: LoginStates.refreshSuccess,
            message: '',
          ),
        ]),
      );
      expect(repo.lastRefreshToken, 'refresh-123');

      await bloc.close();
    });
  });

  group('MainBlocProvider', () {
    testWidgets('provides SettingsBloc, LoginBloc, and LoginRepo to subtree',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        MaterialApp(
          home: MainBlocProvider(
            child: Builder(
              builder: (context) {
                final settingsBloc = context.read<SettingsBloc>();
                final loginBloc = context.read<LoginBloc>();
                final loginRepo = context.read<LoginRepo>();
                expect(settingsBloc, isA<SettingsBloc>());
                expect(loginBloc, isA<LoginBloc>());
                expect(loginRepo, isA<LoginRepo>());
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    });
  });
}
