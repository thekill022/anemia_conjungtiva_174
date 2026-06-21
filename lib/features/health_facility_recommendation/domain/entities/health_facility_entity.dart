import 'package:equatable/equatable.dart';

class HealthFacility extends Equatable {
  final String id;
  final String name;
  final String category;
  final double lat;
  final double lon;
  final String? address;
  final String? phone;
  final String? website;
  final String? openingHours;
  final int? distance;

  const HealthFacility({
    required this.id,
    required this.name,
    required this.category,
    required this.lat,
    required this.lon,
    this.address,
    this.phone,
    this.website,
    this.openingHours,
    this.distance,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        category,
        lat,
        lon,
        address,
        phone,
        website,
        openingHours,
        distance,
      ];
}
