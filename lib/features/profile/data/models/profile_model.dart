import 'package:final_ucp/features/profile/domain/entities/profile_entity.dart';

class ProfileModel {
  final String id;
  final String name;
  final String email;
  final String? gender;
  final DateTime? dateOfBirth;

  const ProfileModel({
    required this.id,
    required this.name,
    required this.email,
    this.gender,
    this.dateOfBirth,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      gender: json['gender']?.toString(),
      dateOfBirth: _parseDate(json['date_of_birth'] ?? json['dateOfBirth']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      if (gender != null) 'gender': gender,
      if (dateOfBirth != null) 'date_of_birth': dateOfBirth!.toIso8601String(),
    };
  }

  ProfileEntity toEntity() {
    return ProfileEntity(
      id: id,
      name: name,
      email: email,
      gender: gender != null ? _parseGender(gender!) : null,
      dateOfBirth: dateOfBirth,
    );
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
