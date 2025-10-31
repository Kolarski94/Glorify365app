part of 'authentication_bloc.dart';

sealed class AuthenticationEvent extends Equatable {
  const AuthenticationEvent();

  @override
  List<Object> get props => [];
}

class AuthenticationUserChanged extends AuthenticationEvent {
  final MyUser? user;

  const AuthenticationUserChanged(this.user);
}

class UpdateUserData extends AuthenticationEvent {
  final MyUser user;

  const UpdateUserData(this.user);

  @override
  List<Object> get props => [user];
}
