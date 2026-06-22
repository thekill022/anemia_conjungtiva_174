import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:final_ucp/core/constants/api_config.dart';
import 'package:final_ucp/features/health_facility_recommendation/domain/entities/health_facility_entity.dart';

class FacilityMapView extends StatelessWidget {
  final List<HealthFacility> facilities;
  final LatLng center;
  final HealthFacility? selectedFacility;
  final Function(HealthFacility)? onMarkerTap;
  final MapController? mapController;

  const FacilityMapView({
    super.key,
    required this.facilities,
    required this.center,
    this.selectedFacility,
    this.onMarkerTap,
    this.mapController,
  });

  Color _getColorForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'hospital':
        return Colors.red;
      case 'clinic':
        return Colors.blue;
      case 'doctors':
        return Colors.green;
      case 'pharmacy':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: mapController,
      options: MapOptions(
        initialCenter: center,
        initialZoom: 15.0,
        minZoom: 10,
        maxZoom: 18,
      ),
      children: [
        // Tile diambil melalui backend proxy sesuai AGENTS.md
        // Endpoint: GET /api/v1/health-facilities/tiles/{z}/{x}/{y}.png
        TileLayer(
          urlTemplate: '${ApiConfig.baseUrl}/health-facilities/tiles/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.final_ucp',
          evictErrorTileStrategy: EvictErrorTileStrategy.dispose,
          errorTileCallback: (tile, error, stackTrace) {
            debugPrint('Gagal memuat tile peta: $error');
          },
        ),
        MarkerLayer(
          markers: [
            // User location marker
            Marker(
              point: center,
              width: 40,
              height: 40,
              child: const Icon(
                Icons.person_pin_circle,
                color: Colors.blue,
                size: 40,
              ),
            ),
            // Facility markers
            ...facilities.map(
              (facility) => Marker(
                point: LatLng(facility.lat, facility.lon),
                width: selectedFacility?.id == facility.id ? 50 : 40,
                height: selectedFacility?.id == facility.id ? 50 : 40,
                child: GestureDetector(
                  onTap: () => onMarkerTap?.call(facility),
                  child: Icon(
                    _getMarkerIcon(facility.category),
                    color: _getColorForCategory(facility.category),
                    size: selectedFacility?.id == facility.id ? 50 : 40,
                    shadows: selectedFacility?.id == facility.id
                        ? [
                            const Shadow(
                              blurRadius: 8,
                              color: Colors.black38,
                              offset: Offset(0, 2),
                            )
                          ]
                        : null,
                  ),
                ),
              ),
            ),
          ],
        ),
        if (selectedFacility != null)
          MarkerLayer(
            markers: [
              Marker(
                point: LatLng(selectedFacility!.lat, selectedFacility!.lon),
                width: 200,
                alignment: Alignment.bottomCenter,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 50),
                  child: Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            selectedFacility!.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                          if (selectedFacility!.distance != null)
                            Text(
                              '${(selectedFacility!.distance! / 1000).toStringAsFixed(1)} km',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[600],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  IconData _getMarkerIcon(String category) {
    switch (category.toLowerCase()) {
      case 'hospital':
        return Icons.local_hospital;
      case 'clinic':
        return Icons.medical_services;
      case 'pharmacy':
        return Icons.local_pharmacy;
      default:
        return Icons.place;
    }
  }
}
