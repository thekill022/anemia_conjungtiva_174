import 'package:final_ucp/features/health_facility_recommendation/domain/entities/health_facility_entity.dart';

class HealthFacilityModel {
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

  const HealthFacilityModel({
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

  factory HealthFacilityModel.fromJson(Map<String, dynamic> json) {
    return HealthFacilityModel(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String? ?? 'unknown',
      lat: (json['lat'] as num).toDouble(),
      lon: (json['lon'] as num).toDouble(),
      address: json['address'] as String?,
      phone: json['phone'] as String?,
      website: json['website'] as String?,
      openingHours: json['openingHours'] as String?,
      distance: json['distance'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'lat': lat,
      'lon': lon,
      'address': address,
      'phone': phone,
      'website': website,
      'openingHours': openingHours,
      'distance': distance,
    };
  }

  HealthFacility toEntity() {
    return HealthFacility(
      id: id,
      name: name,
      category: category,
      lat: lat,
      lon: lon,
      address: address,
      phone: phone,
      website: website,
      openingHours: openingHours,
      distance: distance,
    );
  }
}
