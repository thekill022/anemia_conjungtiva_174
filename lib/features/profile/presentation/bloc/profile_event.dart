import 'package:equatable/equatable.dart';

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
  final int age;
  final DateTime dateOfBirth;

  const UpdateProfileRequested({
    required this.name,
    required this.email,
    required this.age,
    required this.dateOfBirth,
  });

  @override
  List<Object?> get props => [name, email, age, dateOfBirth];
}
