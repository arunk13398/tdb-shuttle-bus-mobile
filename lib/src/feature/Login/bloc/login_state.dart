part of 'login_bloc.dart';

class LoginState extends Equatable {
  final LoginStates currentState;
  final String message;

  const LoginState({
    this.currentState = LoginStates.loginInitial,
    this.message = '',
  });

  factory LoginState.initial() {
    return const LoginState(
      currentState: LoginStates.loginInitial,
      message: '',
    );
  }

  LoginState copyWith({
    LoginStates? currentState,
    String? message,
  }) {
    return LoginState(
      currentState: currentState ?? this.currentState,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [
        currentState,
        message,
      ];
}

enum LoginStates {
  loginInitial,
  loginLoading,
  loginFailure,
  loginSuccess,
  refreshSuccess,
}
