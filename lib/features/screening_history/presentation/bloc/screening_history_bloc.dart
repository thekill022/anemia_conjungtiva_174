import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_ucp/features/screening_history/domain/usecases/get_screening_history.dart';
import 'package:final_ucp/features/screening_history/domain/usecases/get_screening_history_detail.dart';
import 'package:final_ucp/features/screening_history/domain/usecases/delete_screening_history.dart';
import 'package:final_ucp/features/screening_history/presentation/bloc/screening_history_event.dart';
import 'package:final_ucp/features/screening_history/presentation/bloc/screening_history_state.dart';

class ScreeningHistoryBloc
    extends Bloc<ScreeningHistoryEvent, ScreeningHistoryState> {
  final GetScreeningHistory getScreeningHistory;
  final GetScreeningHistoryDetail getScreeningHistoryDetail;
  final DeleteScreeningHistory deleteScreeningHistory;

  static const int _limit = 10;

  ScreeningHistoryBloc({
    required this.getScreeningHistory,
    required this.getScreeningHistoryDetail,
    required this.deleteScreeningHistory,
  }) : super(ScreeningHistoryInitial()) {
    on<FetchScreeningHistoryRequested>(_onFetchHistory);
    on<LoadMoreScreeningHistoryRequested>(_onLoadMoreHistory);
    on<FetchScreeningHistoryDetailRequested>(_onFetchDetail);
    on<DeleteScreeningHistoryRequested>(_onDeleteHistory);
  }

  Future<void> _onFetchHistory(
    FetchScreeningHistoryRequested event,
    Emitter<ScreeningHistoryState> emit,
  ) async {
    emit(ScreeningHistoryLoading());

    final result = await getScreeningHistory(
      const GetScreeningHistoryParams(page: 1, limit: _limit),
    );

    result.fold(
      (failure) => emit(ScreeningHistoryError(failure.message)),
      (history) => emit(
        ScreeningHistoryLoaded(
          history: history,
          currentPage: 1,
          hasReachedMax: history.length < _limit,
        ),
      ),
    );
  }

  Future<void> _onLoadMoreHistory(
    LoadMoreScreeningHistoryRequested event,
    Emitter<ScreeningHistoryState> emit,
  ) async {
    final currentState = state;
    if (currentState is! ScreeningHistoryLoaded || currentState.hasReachedMax) {
      return;
    }

    final nextPage = currentState.currentPage + 1;

    final result = await getScreeningHistory(
      GetScreeningHistoryParams(page: nextPage, limit: _limit),
    );

    result.fold((failure) => emit(ScreeningHistoryError(failure.message)), (
      history,
    ) {
      if (history.isEmpty) {
        emit(currentState.copyWith(hasReachedMax: true));
      } else {
        emit(
          currentState.copyWith(
            history: [...currentState.history, ...history],
            currentPage: nextPage,
            hasReachedMax: history.length < _limit,
          ),
        );
      }
    });
  }

  Future<void> _onFetchDetail(
    FetchScreeningHistoryDetailRequested event,
    Emitter<ScreeningHistoryState> emit,
  ) async {
    // Simpan state sebelumnya agar tidak hilang saat back
    final previousState = state is ScreeningHistoryLoaded ? state : null;

    emit(ScreeningHistoryLoading());

    final result = await getScreeningHistoryDetail(
      GetScreeningHistoryDetailParams(id: event.id),
    );

    result.fold(
      (failure) => emit(ScreeningHistoryError(failure.message)),
      (detail) => emit(
        ScreeningHistoryDetailLoaded(
          detail: detail,
          previousState: previousState,
        ),
      ),
    );
  }

  Future<void> _onDeleteHistory(
    DeleteScreeningHistoryRequested event,
    Emitter<ScreeningHistoryState> emit,
  ) async {
    final currentState = state;
    if (currentState is ScreeningHistoryDetailLoaded) {
      emit(ScreeningHistoryLoading());
    }

    final result = await deleteScreeningHistory(
      DeleteScreeningHistoryParams(id: event.id),
    );

    result.fold((failure) => emit(ScreeningHistoryError(failure.message)), (_) {
      if (currentState is ScreeningHistoryLoaded) {
        final updatedHistory =
            currentState.history.where((item) => item.id != event.id).toList();
        emit(currentState.copyWith(history: updatedHistory));
      } else if (currentState is ScreeningHistoryDetailLoaded) {
        emit(ScreeningHistoryDeleteSuccess(id: event.id));
      }
    });
  }
}
