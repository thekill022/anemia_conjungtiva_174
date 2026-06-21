import 'package:equatable/equatable.dart';
import 'package:final_ucp/features/anemia_screening/domain/entities/screening_result_entity.dart';

enum ScreeningStatus {
  initial,
  loading,
  imageCaptured,
  questionnaireAnswered,
  resultLoaded,
  submitted,
  error,
}

class ScreeningState extends Equatable {
  final ScreeningStatus status;
  final String? imagePath;
  final List<QuestionnaireAnswer> answers;
  final double? imageScore;
  final double? questionnaireScore;
  final ScreeningResultEntity? result;
  final String? errorMessage;

  const ScreeningState({
    this.status = ScreeningStatus.initial,
    this.imagePath,
    this.answers = const [],
    this.imageScore,
    this.questionnaireScore,
    this.result,
    this.errorMessage,
  });

  ScreeningState copyWith({
    ScreeningStatus? status,
    String? imagePath,
    List<QuestionnaireAnswer>? answers,
    double? imageScore,
    double? questionnaireScore,
    ScreeningResultEntity? result,
    String? errorMessage,
  }) {
    return ScreeningState(
      status: status ?? this.status,
      imagePath: imagePath ?? this.imagePath,
      answers: answers ?? this.answers,
      imageScore: imageScore ?? this.imageScore,
      questionnaireScore: questionnaireScore ?? this.questionnaireScore,
      result: result ?? this.result,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        imagePath,
        answers,
        imageScore,
        questionnaireScore,
        result,
        errorMessage,
      ];
}
