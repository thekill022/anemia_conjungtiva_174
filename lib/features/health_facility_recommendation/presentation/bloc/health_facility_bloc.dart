import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_ucp/features/health_facility_recommendation/domain/entities/health_facility_entity.dart';
import 'package:final_ucp/features/health_facility_recommendation/domain/usecases/get_nearby_health_facilities.dart';

part 'health_facility_event.dart';
part 'health_facility_state.dart';

class HealthFacilityBloc
    extends Bloc<HealthFacilityEvent, HealthFacilityState> {
  final GetNearbyHealthFacilities getNearbyHealthFacilities;

  HealthFacilityBloc({required this.getNearbyHealthFacilities})
    : super(HealthFacilityInitial()) {
    on<FetchNearbyFacilitiesRequested>(_onFetchNearbyFacilities);
    on<FacilityMarkerTapped>(_onFacilityMarkerTapped);
    on<HealthFacilitySearchFailed>(_onHealthFacilitySearchFailed);
  }

  Future<void> _onFetchNearbyFacilities(
    FetchNearbyFacilitiesRequested event,
    Emitter<HealthFacilityState> emit,
  ) async {
    emit(HealthFacilityLoading());

    final result = await getNearbyHealthFacilities(
      GetNearbyHealthFacilitiesParams(
        lat: event.lat,
        lon: event.lon,
        radius: event.radius,
        categories: event.categories,
      ),
    );

    result.fold(
      (failure) => emit(HealthFacilityError(failure.message)),
      (facilities) => emit(
        HealthFacilityLoaded(
          facilities: facilities,
          currentLat: event.lat,
          currentLon: event.lon,
        ),
      ),
    );
  }

  void _onFacilityMarkerTapped(
    FacilityMarkerTapped event,
    Emitter<HealthFacilityState> emit,
  ) {
    if (state is HealthFacilityLoaded) {
      emit(
        (state as HealthFacilityLoaded).copyWith(
          selectedFacility: event.facility,
        ),
      );
    }
  }

  void _onHealthFacilitySearchFailed(
    HealthFacilitySearchFailed event,
    Emitter<HealthFacilityState> emit,
  ) {
    emit(HealthFacilityError(event.message));
  }
}
