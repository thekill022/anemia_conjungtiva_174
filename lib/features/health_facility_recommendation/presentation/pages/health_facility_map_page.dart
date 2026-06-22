import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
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
    late final _FacilityLocation location;
    try {
      location =
          lat != null && lon != null
              ? _FacilityLocation(lat: lat, lon: lon)
              : await _getCurrentLocation();
    } catch (e) {
      if (!mounted) return;
      context.read<HealthFacilityBloc>().add(
        HealthFacilitySearchFailed(_formatLocationError(e)),
      );
      return;
    }

    if (!mounted) return;

    context.read<HealthFacilityBloc>().add(
      FetchNearbyFacilitiesRequested(
        lat: location.lat,
        lon: location.lon,
        radius: _defaultRadius,
      ),
    );
  }

  Future<_FacilityLocation> _getCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Layanan lokasi tidak aktif');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Izin lokasi ditolak');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Izin lokasi ditolak permanen');
    }

    final lastKnownPosition = await Geolocator.getLastKnownPosition();
    if (lastKnownPosition != null) {
      return _FacilityLocation(
        lat: lastKnownPosition.latitude,
        lon: lastKnownPosition.longitude,
      );
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.low,
        timeLimit: Duration(seconds: 5),
      ),
    );

    return _FacilityLocation(lat: position.latitude, lon: position.longitude);
  }

  String _formatLocationError(Object error) {
    final message = error.toString().replaceFirst('Exception: ', '');
    if (message.isEmpty) {
      return 'Gagal mendapatkan lokasi pengguna';
    }
    return message;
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
              facilities.isEmpty
                  ? _EmptyFacilityView(
                    onRefresh: () => _fetchNearbyFacilities(),
                  )
                  : Column(
                    children: [
                      Expanded(
                        flex: 2,
                        child: FacilityMapView(
                          facilities: facilities,
                          center: LatLng(lat ?? -6.2, lon ?? 106.8),
                          selectedFacility: selectedFacility,
                          mapController: _mapController,
                          onMarkerTap: (facility) {
                            context.read<HealthFacilityBloc>().add(
                              FacilityMarkerTapped(facility),
                            );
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
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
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
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                itemCount: facilities.length,
                                itemBuilder: (context, index) {
                                  final facility = facilities[index];
                                  return SizedBox(
                                    width: 280,
                                    child: FacilityListItem(
                                      facility: facility,
                                      isSelected:
                                          selectedFacility?.id == facility.id,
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

class _EmptyFacilityView extends StatelessWidget {
  final VoidCallback onRefresh;

  const _EmptyFacilityView({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.local_hospital_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            const Text(
              'Data fasilitas belum ada',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              'Tidak ditemukan fasilitas kesehatan di sekitar lokasi Anda. '
              'Coba muat ulang atau gunakan radius yang lebih luas nanti.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.refresh),
              label: const Text('Muat Ulang'),
              onPressed: onRefresh,
            ),
          ],
        ),
      ),
    );
  }
}

class _FacilityLocation {
  final double lat;
  final double lon;

  const _FacilityLocation({required this.lat, required this.lon});
}
