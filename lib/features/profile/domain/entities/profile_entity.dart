import 'package:equatable/equatable.dart';

enum Gender { male, female }

class ProfileEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final Gender? gender;
  final DateTime? dateOfBirth;

  const ProfileEntity({
    required this.id,
    required this.name,
    required this.email,
    this.gender,
    this.dateOfBirth,
  });

  ProfileEntity copyWith({
    String? id,
    String? name,
    String? email,
    Gender? gender,
    DateTime? dateOfBirth,
  }) {
    return ProfileEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
    );
  }

  @override
  List<Object?> get props => [id, name, email, gender, dateOfBirth];
}
