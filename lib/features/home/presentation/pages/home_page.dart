import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_ucp/features/anemia_screening/presentation/bloc/screening_bloc.dart';
import 'package:final_ucp/features/anemia_screening/presentation/bloc/screening_event.dart';
import 'package:final_ucp/features/anemia_screening/presentation/pages/camera_capture_page.dart';
import 'package:final_ucp/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:final_ucp/features/profile/presentation/pages/profile_page.dart';
import 'package:final_ucp/features/screening_history/presentation/pages/history_page.dart';
import 'package:final_ucp/features/auth/presentation/bloc/auth_event.dart';
import 'package:final_ucp/features/auth/presentation/bloc/auth_state.dart';
import 'package:final_ucp/features/health_facility_recommendation/presentation/pages/health_facility_map_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Screening Anemia'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthBloc>().add(const LogoutRequested());
            },
            tooltip: 'Logout',
          ),
        ],
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is Unauthenticated) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const SizedBox.shrink()),
              (_) => false,
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BlocBuilder<AuthBloc, AuthState>(
                builder: (context, state) {
                  if (state is Authenticated) {
                    return Text(
                      'Halo, ${state.user.name}',
                      style: Theme.of(context).textTheme.headlineSmall,
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
              const SizedBox(height: 8),
              const Text(
                'Lakukan skrining risiko anemia secara mandiri. '
                'Hasil ini bukan diagnosis medis dan perlu konfirmasi '
                'pemeriksaan hemoglobin di fasilitas kesehatan.',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.camera_alt, color: Colors.blue),
                  title: const Text('Mulai Skrining'),
                  subtitle: const Text('Foto konjungtiva & kuesioner gizi'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    context.read<ScreeningBloc>().add(const ScreeningStarted());
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CameraCapturePage(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.history, color: Colors.green),
                  title: const Text('Riwayat Skrining'),
                  subtitle: const Text('Lihat hasil pemeriksaan sebelumnya'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const HistoryPage()),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.local_hospital, color: Colors.red),
                  title: const Text('Fasilitas Kesehatan Terdekat'),
                  subtitle: const Text('Cari puskesmas, klinik, atau rumah sakit'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const HealthFacilityMapPage(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.person, color: Colors.blue),
                  title: const Text('Profil'),
                  subtitle: const Text('Lihat dan edit profil Anda'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ProfilePage()),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
