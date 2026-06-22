import 'package:flutter/material.dart';
import 'package:final_ucp/features/health_facility_recommendation/domain/entities/health_facility_entity.dart';
import 'package:url_launcher/url_launcher.dart';

class FacilityListItem extends StatelessWidget {
  final HealthFacility facility;
  final bool isSelected;
  final VoidCallback? onTap;

  const FacilityListItem({
    super.key,
    required this.facility,
    this.isSelected = false,
    this.onTap,
  });

  IconData _getIconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'hospital':
        return Icons.local_hospital;
      case 'clinic':
        return Icons.medical_services;
      case 'doctors':
        return Icons.person;
      case 'pharmacy':
        return Icons.local_pharmacy;
      case 'healthcare':
      case 'laboratory':
        return Icons.science;
      default:
        return Icons.place;
    }
  }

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

  String _formatDistance(int? distance) {
    if (distance == null) return '';
    if (distance < 1000) {
      return '$distance m';
    }
    return '${(distance / 1000).toStringAsFixed(1)} km';
  }

  String _capitalizeCategory(String category) {
    if (category.isEmpty) return category;
    return category[0].toUpperCase() + category.substring(1);
  }

  Future<void> _openInMaps() async {
    final url =
        'https://www.google.com/maps/dir/?api=1&destination=${facility.lat},${facility.lon}';
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: isSelected ? 4 : 1,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isSelected
            ? BorderSide(color: Theme.of(context).primaryColor, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _getColorForCategory(facility.category).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getIconForCategory(facility.category),
                  color: _getColorForCategory(facility.category),
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      facility.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _capitalizeCategory(facility.category),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (facility.distance != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.location_on, size: 14, color: Colors.grey[500]),
                          const SizedBox(width: 4),
                          Text(
                            _formatDistance(facility.distance),
                            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.directions, color: Colors.blue),
                onPressed: _openInMaps,
                tooltip: 'Buka Rute',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
