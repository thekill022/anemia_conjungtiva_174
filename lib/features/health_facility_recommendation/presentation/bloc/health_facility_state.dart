part of 'health_facility_bloc.dart';

sealed class HealthFacilityState extends Equatable {
  const HealthFacilityState();

  @override
  List<Object> get props => [];
}

final class HealthFacilityInitial extends HealthFacilityState {}

final class HealthFacilityLoading extends HealthFacilityState {}

final class HealthFacilityLoaded extends HealthFacilityState {
  final List<HealthFacility> facilities;
  final HealthFacility? selectedFacility;
  final double? currentLat;
  final double? currentLon;

  const HealthFacilityLoaded({
    required this.facilities,
    this.selectedFacility,
    this.currentLat,
    this.currentLon,
  });

  HealthFacilityLoaded copyWith({
    List<HealthFacility>? facilities,
    HealthFacility? selectedFacility,
    double? currentLat,
    double? currentLon,
  }) {
    return HealthFacilityLoaded(
      facilities: facilities ?? this.facilities,
      selectedFacility: selectedFacility ?? this.selectedFacility,
      currentLat: currentLat ?? this.currentLat,
      currentLon: currentLon ?? this.currentLon,
    );
  }

  @override
  List<Object> get props => [
        facilities,
        selectedFacility ?? '',
        currentLat ?? 0.0,
        currentLon ?? 0.0,
      ];
}

final class HealthFacilityError extends HealthFacilityState {
  final String message;

  const HealthFacilityError(this.message);

  @override
  List<Object> get props => [message];
}
