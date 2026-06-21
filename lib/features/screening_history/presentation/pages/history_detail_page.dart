import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_ucp/features/anemia_screening/domain/entities/screening_result_entity.dart';
import 'package:final_ucp/features/screening_history/presentation/bloc/screening_history_bloc.dart';
import 'package:final_ucp/features/screening_history/presentation/bloc/screening_history_event.dart';
import 'package:final_ucp/features/screening_history/presentation/bloc/screening_history_state.dart';
import 'package:intl/intl.dart';

class HistoryDetailPage extends StatefulWidget {
  final String screeningId;

  const HistoryDetailPage({
    super.key,
    required this.screeningId,
  });

  @override
  State<HistoryDetailPage> createState() => _HistoryDetailPageState();
}

class _HistoryDetailPageState extends State<HistoryDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<ScreeningHistoryBloc>().add(
          FetchScreeningHistoryDetailRequested(id: widget.screeningId),
        );
  }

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Riwayat'),
      ),
      body: BlocBuilder<ScreeningHistoryBloc, ScreeningHistoryState>(
        builder: (context, state) {
          if (state is ScreeningHistoryLoading ||
              state is ScreeningHistoryInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ScreeningHistoryError) {
            return Center(child: Text(state.message));
          }

          if (state is! ScreeningHistoryDetailLoaded) {
            return const Center(child: Text('Data tidak ditemukan'));
          }

          final detail = state.detail;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  color: _riskColor(detail.riskLevel).withValues(alpha: 0.1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: _riskColor(detail.riskLevel),
                      width: 2,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Text(
                          _riskLabel(detail.riskLevel),
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: _riskColor(detail.riskLevel),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Skor Akhir: ${(detail.finalScore * 100).toStringAsFixed(1)}%',
                          style: const TextStyle(fontSize: 16),
                        ),
                        if (detail.createdAt != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            DateFormat('dd MMMM yyyy, HH:mm')
                                .format(detail.createdAt!),
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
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
                        _buildScoreRow('Skor Citra', detail.imageScore),
                        const SizedBox(height: 8),
                        _buildScoreRow(
                          'Skor Kuesioner',
                          detail.questionnaireScore,
                        ),
                      ],
                    ),
                  ),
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
