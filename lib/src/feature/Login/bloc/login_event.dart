part of 'login_bloc.dart';

sealed class LoginEvent extends Equatable {
  const LoginEvent();
}

final class StartLogin extends LoginEvent {
  final LoginCheckModel model;
  const StartLogin(this.model);

  @override
  List<Object?> get props => [model];
}

final class RefreshLogin extends LoginEvent {
  const RefreshLogin();

  @override
  List<Object?> get props => [];
}