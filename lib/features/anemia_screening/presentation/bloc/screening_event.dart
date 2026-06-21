import 'package:equatable/equatable.dart';
import 'package:final_ucp/features/anemia_screening/domain/entities/screening_result_entity.dart';

sealed class ScreeningEvent extends Equatable {
  const ScreeningEvent();

  @override
  List<Object?> get props => [];
}

final class ScreeningStarted extends ScreeningEvent {
  const ScreeningStarted();
}

final class ScreeningImageCaptured extends ScreeningEvent {
  final String imagePath;

  const ScreeningImageCaptured({required this.imagePath});

  @override
  List<Object?> get props => [imagePath];
}

final class ScreeningQuestionnaireSubmitted extends ScreeningEvent {
  final List<QuestionnaireAnswer> answers;

  const ScreeningQuestionnaireSubmitted({required this.answers});

  @override
  List<Object?> get props => [answers];
}

final class ScreeningComputeRequested extends ScreeningEvent {
  const ScreeningComputeRequested();
}

final class ScreeningResultSubmitted extends ScreeningEvent {
  const ScreeningResultSubmitted();
}
