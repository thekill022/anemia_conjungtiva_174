import 'package:equatable/equatable.dart';
import 'package:final_ucp/features/anemia_screening/domain/entities/screening_result_entity.dart';
import 'package:final_ucp/features/screening_history/domain/entities/screening_history_entity.dart';

sealed class ScreeningHistoryState extends Equatable {
  const ScreeningHistoryState();

  @override
  List<Object?> get props => [];
}

final class ScreeningHistoryInitial extends ScreeningHistoryState {}

final class ScreeningHistoryLoading extends ScreeningHistoryState {}

final class ScreeningHistoryLoaded extends ScreeningHistoryState {
  final List<ScreeningHistoryEntity> history;
  final int currentPage;
  final bool hasReachedMax;

  const ScreeningHistoryLoaded({
    required this.history,
    this.currentPage = 1,
    this.hasReachedMax = false,
  });

  ScreeningHistoryLoaded copyWith({
    List<ScreeningHistoryEntity>? history,
    int? currentPage,
    bool? hasReachedMax,
  }) {
    return ScreeningHistoryLoaded(
      history: history ?? this.history,
      currentPage: currentPage ?? this.currentPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }

  @override
  List<Object?> get props => [history, currentPage, hasReachedMax];
}

final class ScreeningHistoryDetailLoaded extends ScreeningHistoryState {
  final ScreeningResultEntity detail;
  final ScreeningHistoryState? previousState;

  const ScreeningHistoryDetailLoaded({
    required this.detail,
    this.previousState,
  });

  @override
  List<Object?> get props => [detail, previousState];
}

final class ScreeningHistoryDeleteSuccess extends ScreeningHistoryState {
  final String id;

  const ScreeningHistoryDeleteSuccess({required this.id});

  @override
  List<Object?> get props => [id];
}

final class ScreeningHistoryError extends ScreeningHistoryState {
  final String message;

  const ScreeningHistoryError(this.message);

  @override
  List<Object?> get props => [message];
}
