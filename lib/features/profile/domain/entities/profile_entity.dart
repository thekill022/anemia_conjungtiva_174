import 'package:equatable/equatable.dart';

class ProfileEntity extends Equatable {
  final String id;
  final String name;
  final String email;

  const ProfileEntity({
    required this.id,
    required this.name,
    required this.email,
  });

  ProfileEntity copyWith({
    String? id,
    String? name,
    String? email,
  }) {
    return ProfileEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
    );
  }

  @override
  List<Object?> get props => [id, name, email];
}
