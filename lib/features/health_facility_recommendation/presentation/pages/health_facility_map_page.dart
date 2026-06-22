import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:final_ucp/features/health_facility_recommendation/domain/entities/health_facility_entity.dart';
import 'package:final_ucp/features/health_facility_recommendation/presentation/bloc/health_facility_bloc.dart';
import 'package:final_ucp/features/health_facility_recommendation/presentation/pages/facility_list_page.dart';
import 'package:final_ucp/features/health_facility_recommendation/presentation/widgets/facility_list_item.dart';
import 'package:final_ucp/features/health_facility_recommendation/presentation/widgets/facility_map_view.dart';

class HealthFacilityMapPage extends StatefulWidget {
  const HealthFacilityMapPage({super.key});

  @override
  State<HealthFacilityMapPage> createState() => _HealthFacilityMapPageState();
}

class _HealthFacilityMapPageState extends State<HealthFacilityMapPage>
    with WidgetsBindingObserver {
  final MapController _mapController = MapController();
  final int _defaultRadius = 1000; // 1km default
  bool _isRetrying = false;
  String? _lastErrorCode;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _fetchNearbyFacilities();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Auto-reload saat user kembali dari pengaturan lokasi/izin
    if (state == AppLifecycleState.resumed &&
        _lastErrorCode != null &&
        mounted) {
      _lastErrorCode = null;
      _fetchNearbyFacilities();
    }
  }

  Future<void> _fetchNearbyFacilities({double? lat, double? lon}) async {
    if (!mounted) return;

    setState(() {
      _isRetrying = true;
      _lastErrorCode = null;
    });

    late final _FacilityLocation location;
    try {
      location =
          lat != null && lon != null
              ? _FacilityLocation(lat: lat, lon: lon)
              : await _getCurrentLocation();
    } catch (e) {
      if (!mounted) return;
      final rawMessage = e.toString().replaceFirst('Exception: ', '');
      if (rawMessage.startsWith('__LOCATION')) {
        _lastErrorCode = rawMessage;
      }
      setState(() => _isRetrying = false);
      context.read<HealthFacilityBloc>().add(
        HealthFacilitySearchFailed(_formatLocationError(e)),
      );
      return;
    }

    if (!mounted) return;
    setState(() => _isRetrying = false);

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
      throw Exception('__LOCATION_SERVICE_DISABLED__');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('__LOCATION_PERMISSION_DENIED__');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('__LOCATION_PERMISSION_DENIED_FOREVER__');
    }

    // Prioritaskan lokasi terakhir agar tidak perlu menunggu GPS lock
    try {
      final lastKnownPosition = await Geolocator.getLastKnownPosition().timeout(
        const Duration(seconds: 2),
      );
      if (lastKnownPosition != null) {
        return _FacilityLocation(
          lat: lastKnownPosition.latitude,
          lon: lastKnownPosition.longitude,
        );
      }
    } catch (_) {
      // Abaikan error, lanjut ke getCurrentPosition
    }

    // Coba ambil posisi realtime dengan timeout lebih longgar
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.lowest,
          timeLimit: Duration(seconds: 10),
        ),
      );

      return _FacilityLocation(lat: position.latitude, lon: position.longitude);
    } on TimeoutException {
      throw Exception(
        'Gagal mendapatkan lokasi tepat waktu. Pastikan GPS/location perangkat aktif atau gunakan pencarian manual.',
      );
    }
  }

  String _formatLocationError(Object error) {
    final message = error.toString().replaceFirst('Exception: ', '');
    switch (message) {
      case '__LOCATION_SERVICE_DISABLED__':
        return 'Layanan lokasi tidak aktif. Silakan aktifkan GPS/location perangkat.';
      case '__LOCATION_PERMISSION_DENIED__':
        return 'Izin lokasi ditolak. Aplikasi memerlukan izin lokasi untuk mencari fasilitas terdekat.';
      case '__LOCATION_PERMISSION_DENIED_FOREVER__':
        return 'Izin lokasi ditolak permanen. Silakan aktifkan di pengaturan aplikasi.';
    }
    if (message.isEmpty) {
      return 'Gagal mendapatkan lokasi pengguna';
    }
    return message;
  }

  Future<void> _openLocationSettings() async {
    _lastErrorCode = '__LOCATION_SERVICE_DISABLED__';
    await Geolocator.openLocationSettings();
  }

  Future<void> _openAppSettings() async {
    _lastErrorCode = '__LOCATION_PERMISSION_DENIED_FOREVER__';
    await Geolocator.openAppSettings();
  }

  Future<void> _openExternalMap() async {
    final state = context.read<HealthFacilityBloc>().state;

    double lat = -6.2;
    double lon = 106.8;
    HealthFacility? target;

    if (state is HealthFacilityLoaded) {
      lat = state.currentLat ?? lat;
      lon = state.currentLon ?? lon;
      target = state.selectedFacility ??
          (state.facilities.isNotEmpty ? state.facilities.first : null);
    }

    // Jika ada fasilitas terpilih/fasilitas pertama, arahkan langsung ke fasilitas tersebut
    if (target != null) {
      final uri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=${target.lat},${target.lon}&destination_place_id=${Uri.encodeComponent(target.name)}',
      );
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return;
      }
    }

    // Fallback: cari fasilitas kesehatan di sekitar lokasi pengguna
    final searchQuery = Uri.encodeComponent(
      'puskesmas klinik rumah sakit near $lat,$lon',
    );
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$searchQuery',
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka aplikasi peta')),
      );
    }
  }

  Future<void> _showManualSearchDialog() async {
    const cities = <String, _FacilityLocation>{
      'Jakarta': _FacilityLocation(lat: -6.2088, lon: 106.8456),
      'Bandung': _FacilityLocation(lat: -6.9175, lon: 107.6191),
      'Surabaya': _FacilityLocation(lat: -7.2575, lon: 112.7521),
      'Yogyakarta': _FacilityLocation(lat: -7.7956, lon: 110.3695),
      'Semarang': _FacilityLocation(lat: -6.9932, lon: 110.4203),
      'Medan': _FacilityLocation(lat: 3.5952, lon: 98.6722),
      'Makassar': _FacilityLocation(lat: -5.1477, lon: 119.4327),
      'Palembang': _FacilityLocation(lat: -2.9761, lon: 104.7754),
      'Denpasar': _FacilityLocation(lat: -8.6705, lon: 115.2126),
      'Malang': _FacilityLocation(lat: -7.9666, lon: 112.6326),
    };

    final latController = TextEditingController();
    final lonController = TextEditingController();
    String? selectedCity;

    final result = await showDialog<_FacilityLocation?>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Pencarian Manual'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pilih kota:',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: selectedCity,
                      isExpanded: true,
                      hint: const Text('Pilih kota'),
                      items:
                          cities.entries.map((entry) {
                            return DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(
                                entry.key,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          selectedCity = value;
                          if (value != null) {
                            final loc = cities[value]!;
                            latController.text = loc.lat.toString();
                            lonController.text = loc.lon.toString();
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Atau masukkan koordinat:',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: latController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Latitude',
                        hintText: 'contoh: -6.2088',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: lonController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Longitude',
                        hintText: 'contoh: 106.8456',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final lat = double.tryParse(latController.text.trim());
                    final lon = double.tryParse(lonController.text.trim());
                    if (lat != null && lon != null) {
                      Navigator.of(
                        context,
                      ).pop(_FacilityLocation(lat: lat, lon: lon));
                    }
                  },
                  child: const Text('Cari'),
                ),
              ],
            );
          },
        );
      },
    );

    latController.dispose();
    lonController.dispose();

    if (result != null) {
      await _fetchNearbyFacilities(lat: result.lat, lon: result.lon);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fasilitas Kesehatan Terdekat'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isRetrying ? null : () => _fetchNearbyFacilities(),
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
                    if (_lastErrorCode == '__LOCATION_SERVICE_DISABLED__')
                      ElevatedButton.icon(
                        icon: const Icon(Icons.location_on),
                        label: const Text('Aktifkan Lokasi'),
                        onPressed:
                            _isRetrying ? null : () => _openLocationSettings(),
                      )
                    else if (_lastErrorCode ==
                        '__LOCATION_PERMISSION_DENIED_FOREVER__')
                      ElevatedButton.icon(
                        icon: const Icon(Icons.settings),
                        label: const Text('Buka Pengaturan Aplikasi'),
                        onPressed:
                            _isRetrying ? null : () => _openAppSettings(),
                      )
                    else
                      ElevatedButton.icon(
                        icon:
                            _isRetrying
                                ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                                : const Icon(Icons.refresh),
                        label: Text(_isRetrying ? 'Memuat...' : 'Coba Lagi'),
                        onPressed:
                            _isRetrying
                                ? null
                                : () => _fetchNearbyFacilities(),
                      ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.edit_location_alt),
                      label: const Text('Cari Lokasi Manual'),
                      onPressed:
                          _isRetrying ? null : () => _showManualSearchDialog(),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      child: const Text('Buka Peta Eksternal'),
                      onPressed: () => _openExternalMap(),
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
                    onManualSearch: () => _showManualSearchDialog(),
                    onOpenExternalMap: () => _openExternalMap(),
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
                                  Expanded(
                                    child: Text(
                                      '${facilities.length} Fasilitas Ditemukan',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder:
                                              (_) => FacilityListPage(
                                                facilities: facilities,
                                                currentLat: lat,
                                                currentLon: lon,
                                              ),
                                        ),
                                      );
                                    },
                                    child: const Text('Lihat Semua'),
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
  final VoidCallback onManualSearch;
  final VoidCallback onOpenExternalMap;

  const _EmptyFacilityView({
    required this.onRefresh,
    required this.onManualSearch,
    required this.onOpenExternalMap,
  });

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
              'Coba muat ulang, cari manual, atau buka peta eksternal.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.refresh),
              label: const Text('Muat Ulang'),
              onPressed: onRefresh,
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.edit_location_alt),
              label: const Text('Cari Manual'),
              onPressed: onManualSearch,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: onOpenExternalMap,
              child: const Text('Buka Peta Eksternal'),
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
