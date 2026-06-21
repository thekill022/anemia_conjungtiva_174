import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:final_ucp/features/health_facility_recommendation/presentation/bloc/health_facility_bloc.dart';
import 'package:final_ucp/features/health_facility_recommendation/presentation/widgets/facility_list_item.dart';
import 'package:final_ucp/features/health_facility_recommendation/presentation/widgets/facility_map_view.dart';

class HealthFacilityMapPage extends StatefulWidget {
  const HealthFacilityMapPage({super.key});

  @override
  State<HealthFacilityMapPage> createState() => _HealthFacilityMapPageState();
}

class _HealthFacilityMapPageState extends State<HealthFacilityMapPage> {
  final MapController _mapController = MapController();
  final int _defaultRadius = 2000; // 2km default

  @override
  void initState() {
    super.initState();
    _fetchNearbyFacilities();
  }

  Future<void> _fetchNearbyFacilities({double? lat, double? lon}) async {
    context.read<HealthFacilityBloc>().add(
          FetchNearbyFacilitiesRequested(
            lat: lat,
            lon: lon,
            radius: _defaultRadius,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fasilitas Kesehatan Terdekat'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _fetchNearbyFacilities(),
            tooltip: 'Muat Ulang',
          ),
        ],
      ),
      body: BlocBuilder<HealthFacilityBloc, HealthFacilityState>(
        builder: (context, state) {
          return switch (state) {
            HealthFacilityInitial() || HealthFacilityLoading() => const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Mencari fasilitas kesehatan terdekat...'),
                  ],
                ),
              ),
            HealthFacilityError(message: final message) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                      const SizedBox(height: 16),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.refresh),
                        label: const Text('Coba Lagi'),
                        onPressed: () => _fetchNearbyFacilities(),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        child: const Text('Buka Peta Eksternal'),
                        onPressed: () {
                          // Fallback ke peta eksternal
                        },
                      ),
                    ],
                  ),
                ),
              ),
            HealthFacilityLoaded(
              facilities: final facilities,
              selectedFacility: final selectedFacility,
              currentLat: final lat,
              currentLon: final lon,
            ) =>
                Column(
                  children: [
                    Expanded(
                      flex: 2,
                      child: FacilityMapView(
                        facilities: facilities,
                        center: LatLng(lat ?? -6.2, lon ?? 106.8),
                        selectedFacility: selectedFacility,
                        mapController: _mapController,
                        onMarkerTap: (facility) {
                          context
                              .read<HealthFacilityBloc>()
                              .add(FacilityMarkerTapped(facility));
                        },
                      ),
                    ),
                    Container(
                      height: 180,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${facilities.length} Fasilitas Ditemukan',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                TextButton(
                                  child: const Text('Lihat Semua'),
                                  onPressed: () {
                                    // Navigasi ke halaman list penuh
                                  },
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              itemCount: facilities.length,
                              itemBuilder: (context, index) {
                                final facility = facilities[index];
                                return SizedBox(
                                  width: 280,
                                  child: FacilityListItem(
                                    facility: facility,
                                    isSelected: selectedFacility?.id == facility.id,
                                    onTap: () {
                                      context.read<HealthFacilityBloc>().add(
                                            FacilityMarkerTapped(facility),
                                          );
                                      _mapController.move(
                                        LatLng(facility.lat, facility.lon),
                                        16,
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
          };
        },
      ),
    );
  }
}
