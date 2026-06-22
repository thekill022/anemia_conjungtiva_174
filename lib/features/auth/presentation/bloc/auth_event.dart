import 'package:equatable/equatable.dart';
import 'package:final_ucp/features/auth/domain/entities/user_entity.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

final class AppStarted extends AuthEvent {
  const AppStarted();
}

final class LoginRequested extends AuthEvent {
  final String email;
  final String password;

  const LoginRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

final class RegisterRequested extends AuthEvent {
  final String name;
  final String email;
  final String password;
  final Gender gender;
  final DateTime dateOfBirth;

  const RegisterRequested({
    required this.name,
    required this.email,
    required this.password,
    required this.gender,
    required this.dateOfBirth,
  });

  @override
  List<Object?> get props => [name, email, password, gender, dateOfBirth];
}

final class LogoutRequested extends AuthEvent {
  const LogoutRequested();
}
