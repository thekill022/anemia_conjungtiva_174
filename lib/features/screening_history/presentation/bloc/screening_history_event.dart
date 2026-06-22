import 'package:equatable/equatable.dart';

sealed class ScreeningHistoryEvent extends Equatable {
  const ScreeningHistoryEvent();

  @override
  List<Object?> get props => [];
}

final class FetchScreeningHistoryRequested extends ScreeningHistoryEvent {
  const FetchScreeningHistoryRequested();
}

final class LoadMoreScreeningHistoryRequested extends ScreeningHistoryEvent {
  const LoadMoreScreeningHistoryRequested();
}

final class FetchScreeningHistoryDetailRequested extends ScreeningHistoryEvent {
  final String id;

  const FetchScreeningHistoryDetailRequested({required this.id});

  @override
  List<Object?> get props => [id];
}

final class DeleteScreeningHistoryRequested extends ScreeningHistoryEvent {
  final String id;

  const DeleteScreeningHistoryRequested({required this.id});

  @override
  List<Object?> get props => [id];
}
