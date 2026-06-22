import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_ucp/core/usecases/usecase.dart';
import 'package:final_ucp/features/profile/domain/usecases/get_profile.dart';
import 'package:final_ucp/features/profile/domain/usecases/update_profile.dart';
import 'package:final_ucp/features/profile/presentation/bloc/profile_event.dart';
import 'package:final_ucp/features/profile/presentation/bloc/profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final GetProfile getProfile;
  final UpdateProfile updateProfile;

  ProfileBloc({required this.getProfile, required this.updateProfile})
    : super(ProfileInitial()) {
    on<FetchProfileRequested>(_onFetchProfile);
    on<UpdateProfileRequested>(_onUpdateProfile);
  }

  Future<void> _onFetchProfile(
    FetchProfileRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());

    final result = await getProfile(const NoParams());

    result.fold(
      (failure) => emit(ProfileError(failure.message)),
      (profile) => emit(ProfileLoaded(profile: profile)),
    );
  }

  Future<void> _onUpdateProfile(
    UpdateProfileRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());

    final result = await updateProfile(
      UpdateProfileParams(
        name: event.name,
        email: event.email,
        gender: event.gender,
        dateOfBirth: event.dateOfBirth,
      ),
    );

    result.fold(
      (failure) => emit(ProfileError(failure.message)),
      (profile) => emit(ProfileUpdated(profile: profile)),
    );
  }
}
