import 'package:equatable/equatable.dart';

enum Gender { male, female }

class ProfileEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final Gender? gender;
  final int? age;
  final DateTime? dateOfBirth;

  const ProfileEntity({
    required this.id,
    required this.name,
    required this.email,
    this.gender,
    this.age,
    this.dateOfBirth,
  });

  ProfileEntity copyWith({
    String? id,
    String? name,
    String? email,
    Gender? gender,
    int? age,
    DateTime? dateOfBirth,
  }) {
    return ProfileEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
    );
  }

  @override
  List<Object?> get props => [id, name, email, gender, age, dateOfBirth];
}
