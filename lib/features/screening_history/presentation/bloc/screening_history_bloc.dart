import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_ucp/features/screening_history/domain/usecases/get_screening_history.dart';
import 'package:final_ucp/features/screening_history/domain/usecases/get_screening_history_detail.dart';
import 'package:final_ucp/features/screening_history/presentation/bloc/screening_history_event.dart';
import 'package:final_ucp/features/screening_history/presentation/bloc/screening_history_state.dart';

class ScreeningHistoryBloc
    extends Bloc<ScreeningHistoryEvent, ScreeningHistoryState> {
  final GetScreeningHistory getScreeningHistory;
  final GetScreeningHistoryDetail getScreeningHistoryDetail;

  static const int _limit = 10;

  ScreeningHistoryBloc({
    required this.getScreeningHistory,
    required this.getScreeningHistoryDetail,
  }) : super(ScreeningHistoryInitial()) {
    on<FetchScreeningHistoryRequested>(_onFetchHistory);
    on<LoadMoreScreeningHistoryRequested>(_onLoadMoreHistory);
    on<FetchScreeningHistoryDetailRequested>(_onFetchDetail);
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

    result.fold(
      (failure) => emit(ScreeningHistoryError(failure.message)),
      (history) {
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
      },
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
