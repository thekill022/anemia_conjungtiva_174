import 'package:equatable/equatable.dart';

enum Gender { male, female }

class UserEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final Gender? gender;
  final int? age;
  final DateTime? dateOfBirth;

  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    this.gender,
    this.age,
    this.dateOfBirth,
  });

  @override
  List<Object?> get props => [id, name, email, gender, age, dateOfBirth];
}
