part of 'health_facility_bloc.dart';

sealed class HealthFacilityEvent extends Equatable {
  const HealthFacilityEvent();

  @override
  List<Object> get props => [];
}

final class FetchNearbyFacilitiesRequested extends HealthFacilityEvent {
  final double? lat;
  final double? lon;
  final int radius;
  final List<String>? categories;

  const FetchNearbyFacilitiesRequested({
    this.lat,
    this.lon,
    required this.radius,
    this.categories,
  });

  @override
  List<Object> get props => [
    lat ?? 0.0,
    lon ?? 0.0,
    radius,
    categories ?? const [],
  ];
}

final class FacilityMarkerTapped extends HealthFacilityEvent {
  final HealthFacility facility;

  const FacilityMarkerTapped(this.facility);

  @override
  List<Object> get props => [facility];
}

final class HealthFacilitySearchFailed extends HealthFacilityEvent {
  final String message;

  const HealthFacilitySearchFailed(this.message);

  @override
  List<Object> get props => [message];
}
