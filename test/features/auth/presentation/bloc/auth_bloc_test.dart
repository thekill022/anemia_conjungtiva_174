import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:final_ucp/core/errors/failures.dart';
import 'package:final_ucp/core/usecases/usecase.dart';
import 'package:final_ucp/features/auth/domain/entities/user_entity.dart';
import 'package:final_ucp/features/auth/domain/usecases/get_current_user.dart';
import 'package:final_ucp/features/auth/domain/usecases/login.dart';
import 'package:final_ucp/features/auth/domain/usecases/logout.dart';
import 'package:final_ucp/features/auth/domain/usecases/register.dart';
import 'package:final_ucp/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:final_ucp/features/auth/presentation/bloc/auth_event.dart';
import 'package:final_ucp/features/auth/presentation/bloc/auth_state.dart';
import 'package:mocktail/mocktail.dart';

class MockLogin extends Mock implements Login {}

class MockRegister extends Mock implements Register {}

class MockLogout extends Mock implements Logout {}

class MockGetCurrentUser extends Mock implements GetCurrentUser {}

void main() {
  late AuthBloc bloc;
  late MockLogin mockLogin;
  late MockRegister mockRegister;
  late MockLogout mockLogout;
  late MockGetCurrentUser mockGetCurrentUser;

  const tUser = UserEntity(
    id: '1',
    name: 'Test User',
    email: 'test@example.com',
  );

  setUp(() {
    mockLogin = MockLogin();
    mockRegister = MockRegister();
    mockLogout = MockLogout();
    mockGetCurrentUser = MockGetCurrentUser();

    bloc = AuthBloc(
      login: mockLogin,
      register: mockRegister,
      logout: mockLogout,
      getCurrentUser: mockGetCurrentUser,
    );
  });

  tearDown(() => bloc.close());

  group('AppStarted', () {
    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, Authenticated] when user is already logged in',
      setUp: () {
        when(
          () => mockGetCurrentUser(const NoParams()),
        ).thenAnswer((_) async => const Right(tUser));
      },
      build: () => bloc,
      act: (bloc) => bloc.add(const AppStarted()),
      expect: () => [const AuthLoading(), const Authenticated(tUser)],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, Unauthenticated] when no saved session',
      setUp: () {
        when(
          () => mockGetCurrentUser(const NoParams()),
        ).thenAnswer((_) async => const Right(null));
      },
      build: () => bloc,
      act: (bloc) => bloc.add(const AppStarted()),
      expect: () => [const AuthLoading(), const Unauthenticated()],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, Unauthenticated] when checking session fails',
      setUp: () {
        when(
          () => mockGetCurrentUser(const NoParams()),
        ).thenAnswer((_) async => const Left(NetworkFailure('Network error')));
      },
      build: () => bloc,
      act: (bloc) => bloc.add(const AppStarted()),
      expect:
          () => [
            const AuthLoading(),
            const Unauthenticated(message: 'Network error'),
          ],
    );
  });

  group('LoginRequested', () {
    const tEmail = 'test@example.com';
    const tPassword = 'password123';

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, Authenticated] when login succeeds',
      setUp: () {
        when(
          () =>
              mockLogin(const LoginParams(email: tEmail, password: tPassword)),
        ).thenAnswer((_) async => const Right(tUser));
      },
      build: () => bloc,
      act:
          (bloc) => bloc.add(
            const LoginRequested(email: tEmail, password: tPassword),
          ),
      expect: () => [const AuthLoading(), const Authenticated(tUser)],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthFailure] when login fails',
      setUp: () {
        when(
          () =>
              mockLogin(const LoginParams(email: tEmail, password: tPassword)),
        ).thenAnswer(
          (_) async => const Left(ServerFailure('Invalid credentials', 401)),
        );
      },
      build: () => bloc,
      act:
          (bloc) => bloc.add(
            const LoginRequested(email: tEmail, password: tPassword),
          ),
      expect:
          () => [const AuthLoading(), const AuthFailure('Invalid credentials')],
    );
  });

  group('RegisterRequested', () {
    const tName = 'Test User';
    const tEmail = 'test@example.com';
    const tPassword = 'password123';
    const tGender = Gender.male;
    final tDateOfBirth = DateTime(2006, 1, 1);

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, RegistrationSuccess] when register succeeds',
      setUp: () {
        when(
          () => mockRegister(
            RegisterParams(
              name: tName,
              email: tEmail,
              password: tPassword,
              gender: tGender,
              dateOfBirth: tDateOfBirth,
            ),
          ),
        ).thenAnswer((_) async => const Right(tUser));
      },
      build: () => bloc,
      act:
          (bloc) => bloc.add(
            RegisterRequested(
              name: tName,
              email: tEmail,
              password: tPassword,
              gender: tGender,
              dateOfBirth: tDateOfBirth,
            ),
          ),
      expect: () => [const AuthLoading(), const RegistrationSuccess()],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthFailure] when register fails',
      setUp: () {
        when(
          () => mockRegister(
            RegisterParams(
              name: tName,
              email: tEmail,
              password: tPassword,
              gender: tGender,
              dateOfBirth: tDateOfBirth,
            ),
          ),
        ).thenAnswer(
          (_) async => const Left(ServerFailure('Email already exists', 409)),
        );
      },
      build: () => bloc,
      act:
          (bloc) => bloc.add(
            RegisterRequested(
              name: tName,
              email: tEmail,
              password: tPassword,
              gender: tGender,
              dateOfBirth: tDateOfBirth,
            ),
          ),
      expect:
          () => [
            const AuthLoading(),
            const AuthFailure('Email already exists'),
          ],
    );
  });

  group('LogoutRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, Unauthenticated] when logout succeeds',
      setUp: () {
        when(
          () => mockLogout(const NoParams()),
        ).thenAnswer((_) async => const Right(null));
      },
      build: () => bloc,
      act: (bloc) => bloc.add(const LogoutRequested()),
      expect: () => [const AuthLoading(), const Unauthenticated()],
    );
  });
}
