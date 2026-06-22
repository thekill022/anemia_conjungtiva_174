import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_ucp/core/usecases/usecase.dart';
import 'package:final_ucp/features/auth/domain/usecases/get_current_user.dart';
import 'package:final_ucp/features/auth/domain/usecases/login.dart';
import 'package:final_ucp/features/auth/domain/usecases/logout.dart';
import 'package:final_ucp/features/auth/domain/usecases/register.dart';
import 'package:final_ucp/features/auth/presentation/bloc/auth_event.dart';
import 'package:final_ucp/features/auth/presentation/bloc/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final Login login;
  final Register register;
  final Logout logout;
  final GetCurrentUser getCurrentUser;

  AuthBloc({
    required this.login,
    required this.register,
    required this.logout,
    required this.getCurrentUser,
  }) : super(const AuthInitial()) {
    on<AppStarted>(_onAppStarted);
    on<LoginRequested>(_onLoginRequested);
    on<RegisterRequested>(_onRegisterRequested);
    on<LogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onAppStarted(AppStarted event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());

    final result = await getCurrentUser(const NoParams());

    result.fold((failure) => emit(Unauthenticated(message: failure.message)), (
      user,
    ) {
      if (user != null) {
        emit(Authenticated(user));
      } else {
        emit(const Unauthenticated());
      }
    });
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await login(
      LoginParams(email: event.email, password: event.password),
    );

    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> _onRegisterRequested(
    RegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await register(
      RegisterParams(
        name: event.name,
        email: event.email,
        password: event.password,
        gender: event.gender,
        dateOfBirth: event.dateOfBirth,
      ),
    );

    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (_) => emit(const RegistrationSuccess()),
    );
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await logout(const NoParams());

    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (_) => emit(const Unauthenticated()),
    );
  }
}
