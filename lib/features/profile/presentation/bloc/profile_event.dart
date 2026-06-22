import 'package:equatable/equatable.dart';
import 'package:final_ucp/features/profile/domain/entities/profile_entity.dart';

sealed class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

final class FetchProfileRequested extends ProfileEvent {
  const FetchProfileRequested();
}

final class UpdateProfileRequested extends ProfileEvent {
  final String name;
  final String email;
  final Gender gender;
  final DateTime dateOfBirth;

  const UpdateProfileRequested({
    required this.name,
    required this.email,
    required this.gender,
    required this.dateOfBirth,
  });

  @override
  List<Object?> get props => [name, email, gender, dateOfBirth];
}
