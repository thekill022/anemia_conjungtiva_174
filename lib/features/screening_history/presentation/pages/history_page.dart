import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_ucp/features/anemia_screening/domain/entities/screening_result_entity.dart';
import 'package:final_ucp/features/screening_history/presentation/bloc/screening_history_bloc.dart';
import 'package:final_ucp/features/screening_history/presentation/bloc/screening_history_event.dart';
import 'package:final_ucp/features/screening_history/presentation/bloc/screening_history_state.dart';
import 'package:final_ucp/features/screening_history/presentation/pages/history_detail_page.dart';
import 'package:intl/intl.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  @override
  void initState() {
    super.initState();
    context.read<ScreeningHistoryBloc>().add(
      const FetchScreeningHistoryRequested(),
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
        return 'Rendah';
      case RiskLevel.medium:
        return 'Sedang';
      case RiskLevel.high:
        return 'Tinggi';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Skrining')),
      body: BlocBuilder<ScreeningHistoryBloc, ScreeningHistoryState>(
        builder: (context, state) {
          return switch (state) {
            ScreeningHistoryInitial() || ScreeningHistoryLoading() =>
              const Center(child: CircularProgressIndicator()),
            ScreeningHistoryError(message: final message) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(message),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<ScreeningHistoryBloc>().add(
                        const FetchScreeningHistoryRequested(),
                      );
                    },
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
            ScreeningHistoryLoaded(history: final history) =>
              history.isEmpty
                  ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.history_toggle_off,
                          size: 56,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Data belum ada',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 4),
                        Text('Riwayat skrining akan tampil di sini.'),
                      ],
                    ),
                  )
                  : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: history.length,
                    itemBuilder: (context, index) {
                      final item = history[index];
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: _riskColor(item.riskLevel),
                            child: Icon(
                              item.riskLevel == RiskLevel.low
                                  ? Icons.check
                                  : Icons.warning,
                              color: Colors.white,
                            ),
                          ),
                          title: Text(_riskLabel(item.riskLevel)),
                          subtitle: Text(
                            DateFormat(
                              'dd MMM yyyy, HH:mm',
                            ).format(item.createdAt),
                          ),
                          trailing: Text(
                            '${(item.finalScore * 100).toStringAsFixed(1)}%',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder:
                                    (_) =>
                                        HistoryDetailPage(screeningId: item.id),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
            ScreeningHistoryDetailLoaded() => const SizedBox.shrink(),
          };
        },
      ),
    );
  }
}
