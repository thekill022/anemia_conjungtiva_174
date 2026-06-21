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
  final String? imagePath;
  final double imageScore;
  final double questionnaireScore;
  final double finalScore;
  final RiskLevel riskLevel;
  final List<QuestionnaireAnswer> answers;
  final DateTime? createdAt;

  const ScreeningResultEntity({
    this.id,
    this.userId,
    this.imagePath,
    required this.imageScore,
    required this.questionnaireScore,
    required this.finalScore,
    required this.riskLevel,
    required this.answers,
    this.createdAt,
  });

  ScreeningResultEntity copyWith({
    String? id,
    String? userId,
    String? imagePath,
    double? imageScore,
    double? questionnaireScore,
    double? finalScore,
    RiskLevel? riskLevel,
    List<QuestionnaireAnswer>? answers,
    DateTime? createdAt,
  }) {
    return ScreeningResultEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      imagePath: imagePath ?? this.imagePath,
      imageScore: imageScore ?? this.imageScore,
      questionnaireScore: questionnaireScore ?? this.questionnaireScore,
      finalScore: finalScore ?? this.finalScore,
      riskLevel: riskLevel ?? this.riskLevel,
      answers: answers ?? this.answers,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        imagePath,
        imageScore,
        questionnaireScore,
        finalScore,
        riskLevel,
        answers,
        createdAt,
      ];
}
