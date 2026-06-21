import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_ucp/core/usecases/usecase.dart';
import 'package:final_ucp/features/screening_history/domain/usecases/get_screening_history.dart';
import 'package:final_ucp/features/screening_history/domain/usecases/get_screening_history_detail.dart';
import 'package:final_ucp/features/screening_history/presentation/bloc/screening_history_event.dart';
import 'package:final_ucp/features/screening_history/presentation/bloc/screening_history_state.dart';

class ScreeningHistoryBloc
    extends Bloc<ScreeningHistoryEvent, ScreeningHistoryState> {
  final GetScreeningHistory getScreeningHistory;
  final GetScreeningHistoryDetail getScreeningHistoryDetail;

  ScreeningHistoryBloc({
    required this.getScreeningHistory,
    required this.getScreeningHistoryDetail,
  }) : super(ScreeningHistoryInitial()) {
    on<FetchScreeningHistoryRequested>(_onFetchHistory);
    on<FetchScreeningHistoryDetailRequested>(_onFetchDetail);
  }

  Future<void> _onFetchHistory(
    FetchScreeningHistoryRequested event,
    Emitter<ScreeningHistoryState> emit,
  ) async {
    emit(ScreeningHistoryLoading());

    final result = await getScreeningHistory(const NoParams());

    result.fold(
      (failure) => emit(ScreeningHistoryError(failure.message)),
      (history) => emit(ScreeningHistoryLoaded(history: history)),
    );
  }

  Future<void> _onFetchDetail(
    FetchScreeningHistoryDetailRequested event,
    Emitter<ScreeningHistoryState> emit,
  ) async {
    emit(ScreeningHistoryLoading());

    final result = await getScreeningHistoryDetail(
      GetScreeningHistoryDetailParams(id: event.id),
    );

    result.fold(
      (failure) => emit(ScreeningHistoryError(failure.message)),
      (detail) => emit(ScreeningHistoryDetailLoaded(detail: detail)),
    );
  }
}
