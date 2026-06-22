import 'package:equatable/equatable.dart';

enum RiskLevel { low, medium, high }

class QuestionnaireAnswer extends Equatable {
  final String questionId;
  final int value;

  const QuestionnaireAnswer({
    required this.questionId,
    required this.value,
  });

  @override
  List<Object?> get props => [questionId, value];
}

class ScreeningResultEntity extends Equatable {
  final String? id;
  final String? userId;
  final double finalScore;
  final RiskLevel riskLevel;
  final String? recommendation;
  final String? screeningResult;
  final double questionnaireScore;
  final double eyeScore;
  final List<QuestionnaireAnswer> answers;
  final DateTime? createdAt;

  const ScreeningResultEntity({
    this.id,
    this.userId,
    required this.finalScore,
    required this.riskLevel,
    this.recommendation,
    this.screeningResult,
    required this.questionnaireScore,
    required this.eyeScore,
    required this.answers,
    this.createdAt,
  });

  ScreeningResultEntity copyWith({
    String? id,
    String? userId,
    double? finalScore,
    RiskLevel? riskLevel,
    String? recommendation,
    String? screeningResult,
    double? questionnaireScore,
    double? eyeScore,
    List<QuestionnaireAnswer>? answers,
    DateTime? createdAt,
  }) {
    return ScreeningResultEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      finalScore: finalScore ?? this.finalScore,
      riskLevel: riskLevel ?? this.riskLevel,
      recommendation: recommendation ?? this.recommendation,
      screeningResult: screeningResult ?? this.screeningResult,
      questionnaireScore: questionnaireScore ?? this.questionnaireScore,
      eyeScore: eyeScore ?? this.eyeScore,
      answers: answers ?? this.answers,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        finalScore,
        riskLevel,
        recommendation,
        screeningResult,
        questionnaireScore,
        eyeScore,
        answers,
        createdAt,
      ];
}
