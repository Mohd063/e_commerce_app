  part of 'auth_bloc.dart';

  abstract class AuthEvent extends Equatable {
    @override
    List<Object?> get props => [];
  }

  class LoginEvent extends AuthEvent {
    final String username;
    final String password;

    LoginEvent({required this.username, required this.password});

    @override
    List<Object?> get props => [username, password];
  }

  class RegisterEvent extends AuthEvent {
    final String name;
    final String username;
    final String email;
    final String password;

    RegisterEvent({
      required this.name,
      required this.username,
      required this.email,
      required this.password,
    });

    @override
    List<Object?> get props => [name, username, email, password];
  }

  class LogoutEvent extends AuthEvent {}

  class CheckAuthStatusEvent extends AuthEvent {}
