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

  const UpdateProfileRequested({
    required this.name,
    required this.email,
  });

  @override
  List<Object?> get props => [name, email];
}
