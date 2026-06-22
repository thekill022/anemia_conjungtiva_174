import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_ucp/features/anemia_screening/domain/entities/screening_result_entity.dart';
import 'package:final_ucp/features/screening_history/domain/usecases/delete_screening_history.dart';
import 'package:final_ucp/features/screening_history/domain/usecases/get_screening_history.dart';
import 'package:final_ucp/features/screening_history/domain/usecases/get_screening_history_detail.dart';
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
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    context.read<ScreeningHistoryBloc>().add(
      const FetchScreeningHistoryRequested(),
    );
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<ScreeningHistoryBloc>().add(
        const LoadMoreScreeningHistoryRequested(),
      );
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    return currentScroll >= maxScroll * 0.9;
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
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F7F9),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text('Riwayat Skrining'),
      ),
      body: BlocBuilder<ScreeningHistoryBloc, ScreeningHistoryState>(
        builder: (context, state) {
          return switch (state) {
            ScreeningHistoryInitial() || ScreeningHistoryLoading() =>
              const Center(child: CircularProgressIndicator()),
            ScreeningHistoryError(message: final message) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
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
                      onPressed: () {
                        context.read<ScreeningHistoryBloc>().add(
                          const FetchScreeningHistoryRequested(),
                        );
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            ),
            ScreeningHistoryLoaded(
              history: final history,
              hasReachedMax: final hasReachedMax,
            ) =>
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
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: history.length + (hasReachedMax ? 0 : 1),
                    itemBuilder: (context, index) {
                      if (index >= history.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        );
                      }

                      final item = history[index];
                      return Dismissible(
                        key: Key(item.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          color: Colors.red,
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        confirmDismiss: (direction) async {
                          return await showDialog(
                            context: context,
                            builder:
                                (context) => AlertDialog(
                                  title: const Text('Hapus Riwayat'),
                                  content: const Text(
                                    'Yakin ingin menghapus riwayat skrining ini?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed:
                                          () => Navigator.pop(context, false),
                                      child: const Text('Batal'),
                                    ),
                                    TextButton(
                                      onPressed:
                                          () => Navigator.pop(context, true),
                                      child: const Text('Hapus'),
                                    ),
                                  ],
                                ),
                          );
                        },
                        onDismissed: (direction) {
                          context.read<ScreeningHistoryBloc>().add(
                            DeleteScreeningHistoryRequested(id: item.id),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Riwayat berhasil dihapus'),
                            ),
                          );
                        },
                        child: Card(
                          color: _riskColor(
                            item.riskLevel,
                          ).withValues(alpha: 0.1),
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: _riskColor(item.riskLevel),
                              width: 1.5,
                            ),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            leading: Icon(
                              item.riskLevel == RiskLevel.low
                                  ? Icons.check_circle
                                  : Icons.warning,
                              color: _riskColor(item.riskLevel),
                              size: 40,
                            ),
                            title: Text(
                              _riskLabel(item.riskLevel),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: _riskColor(item.riskLevel),
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  'Skor: ${(item.finalScore * 100).toStringAsFixed(1)}%',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  DateFormat(
                                    'dd MMM yyyy, HH:mm',
                                  ).format(item.createdAt),
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                              ],
                            ),
                            trailing: const Icon(Icons.arrow_forward_ios),
                            onTap: () async {
                              final deleted = await Navigator.of(
                                context,
                              ).push<bool>(
                                MaterialPageRoute(
                                  builder:
                                      (_) => BlocProvider(
                                        create:
                                            (_) => ScreeningHistoryBloc(
                                              getScreeningHistory:
                                                  context
                                                      .read<
                                                        GetScreeningHistory
                                                      >(),
                                              getScreeningHistoryDetail:
                                                  context
                                                      .read<
                                                        GetScreeningHistoryDetail
                                                      >(),
                                              deleteScreeningHistory:
                                                  context
                                                      .read<
                                                        DeleteScreeningHistory
                                                      >(),
                                            ),
                                        child: HistoryDetailPage(
                                          screeningId: item.id,
                                        ),
                                      ),
                                ),
                              );

                              if (!context.mounted) return;
                              if (deleted == true) {
                                context.read<ScreeningHistoryBloc>().add(
                                  const FetchScreeningHistoryRequested(),
                                );
                              }
                            },
                          ),
                        ),
                      );
                    },
                  ),
            ScreeningHistoryDetailLoaded() ||
            ScreeningHistoryDeleteSuccess() => const SizedBox.shrink(),
          };
        },
      ),
    );
  }
}
