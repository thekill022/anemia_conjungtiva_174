import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:final_ucp/core/errors/failures.dart';
import 'package:final_ucp/core/usecases/usecase.dart';
import 'package:final_ucp/features/profile/domain/entities/profile_entity.dart';
import 'package:final_ucp/features/profile/domain/usecases/get_profile.dart';
import 'package:final_ucp/features/profile/domain/usecases/update_profile.dart';
import 'package:final_ucp/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:final_ucp/features/profile/presentation/bloc/profile_event.dart';
import 'package:final_ucp/features/profile/presentation/bloc/profile_state.dart';
import 'package:mocktail/mocktail.dart';

class MockGetProfile extends Mock implements GetProfile {}

class MockUpdateProfile extends Mock implements UpdateProfile {}

void main() {
  late ProfileBloc bloc;
  late MockGetProfile mockGetProfile;
  late MockUpdateProfile mockUpdateProfile;

  const tProfile = ProfileEntity(
    id: '1',
    name: 'Test User',
    email: 'test@example.com',
  );

  setUp(() {
    mockGetProfile = MockGetProfile();
    mockUpdateProfile = MockUpdateProfile();

    bloc = ProfileBloc(
      getProfile: mockGetProfile,
      updateProfile: mockUpdateProfile,
    );
  });

  tearDown(() => bloc.close());

  group('FetchProfileRequested', () {
    blocTest<ProfileBloc, ProfileState>(
      'emits [ProfileLoading, ProfileLoaded] when fetch succeeds',
      setUp: () {
        when(
          () => mockGetProfile(const NoParams()),
        ).thenAnswer((_) async => const Right(tProfile));
      },
      build: () => bloc,
      act: (bloc) => bloc.add(const FetchProfileRequested()),
      expect: () => [ProfileLoading(), const ProfileLoaded(profile: tProfile)],
    );

    blocTest<ProfileBloc, ProfileState>(
      'emits [ProfileLoading, ProfileError] when fetch fails',
      setUp: () {
        when(
          () => mockGetProfile(const NoParams()),
        ).thenAnswer((_) async => const Left(NetworkFailure('Network error')));
      },
      build: () => bloc,
      act: (bloc) => bloc.add(const FetchProfileRequested()),
      expect: () => [ProfileLoading(), const ProfileError('Network error')],
    );
  });

  group('UpdateProfileRequested', () {
    const tName = 'Updated Name';
    const tEmail = 'updated@example.com';
    const tGender = Gender.female;
    final tDateOfBirth = DateTime(2005, 1, 1);
    final tUpdatedProfile = ProfileEntity(
      id: '1',
      name: tName,
      email: tEmail,
      gender: tGender,
      dateOfBirth: tDateOfBirth,
    );

    blocTest<ProfileBloc, ProfileState>(
      'emits [ProfileLoading, ProfileUpdated] when update succeeds',
      setUp: () {
        when(
          () => mockUpdateProfile(
            UpdateProfileParams(
              name: tName,
              email: tEmail,
              gender: tGender,
              dateOfBirth: tDateOfBirth,
            ),
          ),
        ).thenAnswer((_) async => Right(tUpdatedProfile));
      },
      build: () => bloc,
      act:
          (bloc) => bloc.add(
            UpdateProfileRequested(
              name: tName,
              email: tEmail,
              gender: tGender,
              dateOfBirth: tDateOfBirth,
            ),
          ),
      expect:
          () => [ProfileLoading(), ProfileUpdated(profile: tUpdatedProfile)],
    );
  });
}
