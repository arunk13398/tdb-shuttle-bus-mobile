import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../core/services/shared_pref_service/pref_utils.dart';
import '../../../core/services/shared_pref_service/sharedPrefKeys.dart';
import '../model/login_check_model.dart';
import '../repo/login_repo.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final LoginRepo repo;
  final String? Function() _getRefreshToken;

  LoginBloc(this.repo, {String? Function()? getRefreshToken})
      : _getRefreshToken = getRefreshToken ??
            (() => PrefServices.getString(SharedPrefKey.kRefreshToken)),
        super(LoginState.initial()) {
    on<StartLogin>(_onStartLogin);
    on<RefreshLogin>(_onRefreshLogin);
  }

  Future<void> _onStartLogin(
      StartLogin event, Emitter<LoginState> emit) async {
    emit(state.copyWith(currentState: LoginStates.loginLoading, message: ''));
    final response = await repo.login(event.model);
    response.fold(
      (exception) {
        emit(state.copyWith(
          currentState: LoginStates.loginFailure,
          message: exception.message,
        ));
      },
      (model) {
        emit(state.copyWith(
          currentState: LoginStates.loginSuccess,
          message: '',
        ));
      },
    );
  }

  Future<void> _onRefreshLogin(
      RefreshLogin event, Emitter<LoginState> emit) async {
    emit(state.copyWith(currentState: LoginStates.loginLoading, message: ''));
    final String? refreshToken = _getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      emit(state.copyWith(
        currentState: LoginStates.loginFailure,
        message: 'Refresh token not found',
      ));
      return;
    }

    final response = await repo.refreshToken(refreshToken);
    response.fold(
      (exception) {
        emit(state.copyWith(
          currentState: LoginStates.loginFailure,
          message: exception.message,
        ));
      },
      (model) {
        emit(state.copyWith(
          currentState: LoginStates.refreshSuccess,
          message: '',
        ));
      },
    );
  }
}
