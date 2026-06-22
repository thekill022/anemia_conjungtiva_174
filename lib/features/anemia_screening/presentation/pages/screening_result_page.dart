import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_ucp/features/anemia_screening/domain/entities/screening_result_entity.dart';
import 'package:final_ucp/features/anemia_screening/presentation/bloc/screening_bloc.dart';
import 'package:final_ucp/features/anemia_screening/presentation/bloc/screening_event.dart';
import 'package:final_ucp/features/anemia_screening/presentation/bloc/screening_state.dart';
import 'package:final_ucp/features/health_facility_recommendation/presentation/pages/health_facility_map_page.dart';

class ScreeningResultPage extends StatefulWidget {
  const ScreeningResultPage({super.key});

  @override
  State<ScreeningResultPage> createState() => _ScreeningResultPageState();
}

class _ScreeningResultPageState extends State<ScreeningResultPage> {
  String? _lastErrorMessage;

  Color _riskColor(RiskLevel level) {
    switch (level) {
      case RiskLevel.low:
        return Colors.green;
      case RiskLevel.medium:
        return Colors.orange;
      case RiskLevel.high:
        return Colors.red;
    }
  }

  String _riskLabel(RiskLevel level) {
    switch (level) {
      case RiskLevel.low:
        return 'Risiko Rendah';
      case RiskLevel.medium:
        return 'Risiko Sedang';
      case RiskLevel.high:
        return 'Risiko Tinggi';
    }
  }

  String _riskDescription(RiskLevel level) {
    switch (level) {
      case RiskLevel.low:
        return 'Hasil skrining menunjukkan risiko anemia rendah. '
            'Tetap jaga pola makan bergizi seimbang.';
      case RiskLevel.medium:
        return 'Hasil skrining menunjukkan risiko anemia sedang. '
            'Disarankan untuk memeriksakan diri ke fasilitas kesehatan.';
      case RiskLevel.high:
        return 'Hasil skrining menunjukkan risiko anemia tinggi. '
            'Segera kunjungi fasilitas kesehatan untuk pemeriksaan hemoglobin.';
    }
  }

  void _onFindHealthFacility() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const HealthFacilityMapPage()),
    );
  }

  void _onSubmitResult(ScreeningResultEntity result) {
    context.read<ScreeningBloc>().add(const ScreeningResultSubmitted());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hasil Skrining'),
        automaticallyImplyLeading: false,
      ),
      body: BlocConsumer<ScreeningBloc, ScreeningState>(
        listener: (context, state) {
          if (state.status == ScreeningStatus.error) {
            final message = state.errorMessage ?? 'Terjadi kesalahan';
            // Avoid showing the exact same error message twice in a row.
            if (message == _lastErrorMessage) return;
            _lastErrorMessage = message;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(message)));
          } else if (state.status == ScreeningStatus.submitted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Hasil skrining berhasil disimpan')),
            );
            // Navigasi langsung ke home setelah simpan berhasil
            Navigator.of(context).popUntil((route) => route.isFirst);
          }
        },
        builder: (context, state) {
          if (state.status == ScreeningStatus.loading ||
              state.status == ScreeningStatus.imageCaptured ||
              state.status == ScreeningStatus.questionnaireAnswered) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Menghitung hasil skrining...'),
                ],
              ),
            );
          }

          final result = state.result;
          if (result == null) {
            return const Center(
              child: Text('Tidak ada hasil skrining'),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  color: _riskColor(result.riskLevel),
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(
                          result.riskLevel == RiskLevel.low
                              ? Icons.check_circle
                              : Icons.warning,
                          size: 64,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _riskLabel(result.riskLevel),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Skor Akhir: ${(result.finalScore * 100).toStringAsFixed(1)}%',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _riskDescription(result.riskLevel),
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Detail Skor',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        _buildScoreRow(
                          'Skor Citra Konjungtiva',
                          result.eyeScore,
                        ),
                        const SizedBox(height: 8),
                        _buildScoreRow(
                          'Skor Kuesioner Gizi',
                          result.questionnaireScore,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Disclaimer: Hasil ini adalah skrining awal, bukan '
                          'diagnosis medis. Pemeriksaan hemoglobin di fasilitas '
                          'kesehatan tetap diperlukan untuk konfirmasi.',
                          style: TextStyle(fontSize: 12, color: Colors.blue),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                if (result.riskLevel != RiskLevel.low)
                  ElevatedButton.icon(
                    onPressed: _onFindHealthFacility,
                    icon: const Icon(Icons.local_hospital),
                    label: const Text('Cari Fasilitas Kesehatan'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => _onSubmitResult(result),
                  child: const Text('Simpan Hasil'),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  child: const Text('Kembali ke Beranda'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildScoreRow(String label, double score) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text(
          '${(score * 100).toStringAsFixed(1)}%',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
