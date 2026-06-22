import 'package:final_ucp/features/profile/domain/entities/profile_entity.dart';

class ProfileModel {
  final String id;
  final String name;
  final String email;
  final String? gender;
  final int? age;
  final DateTime? dateOfBirth;

  const ProfileModel({
    required this.id,
    required this.name,
    required this.email,
    this.gender,
    this.age,
    this.dateOfBirth,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      gender: json['gender']?.toString(),
      age: _parseAge(json['age']),
      dateOfBirth: _parseDate(json['date_of_birth'] ?? json['dateOfBirth']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      if (gender != null) 'gender': gender,
      if (age != null) 'age': age,
      if (dateOfBirth != null) 'date_of_birth': dateOfBirth!.toIso8601String(),
    };
  }

  ProfileEntity toEntity() {
    return ProfileEntity(
      id: id,
      name: name,
      email: email,
      gender: gender != null ? _parseGender(gender!) : null,
      age: age,
      dateOfBirth: dateOfBirth,
    );
  }

  static int? _parseAge(Object? value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  static DateTime? _parseDate(Object? value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  static Gender _parseGender(String value) {
    switch (value.toLowerCase()) {
      case 'female':
        return Gender.female;
      case 'male':
      default:
        return Gender.male;
    }
  }
}
