import 'package:final_ucp/features/anemia_screening/domain/entities/screening_result_entity.dart';

class ScreeningResultModel {
  final String? id;
  final String? userId;
  final String? imagePath;
  final double imageScore;
  final double questionnaireScore;
  final double finalScore;
  final String riskLevel;
  final List<Map<String, dynamic>> answers;
  final DateTime? createdAt;

  const ScreeningResultModel({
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

  factory ScreeningResultModel.fromEntity(ScreeningResultEntity entity) {
    return ScreeningResultModel(
      id: entity.id,
      userId: entity.userId,
      imagePath: entity.imagePath,
      imageScore: entity.imageScore,
      questionnaireScore: entity.questionnaireScore,
      finalScore: entity.finalScore,
      riskLevel: _riskLevelToString(entity.riskLevel),
      answers: entity.answers
          .map((answer) => {
                'questionId': answer.questionId,
                'value': answer.value,
              })
          .toList(),
      createdAt: entity.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (userId != null) 'userId': userId,
      if (imagePath != null) 'imagePath': imagePath,
      'imageScore': imageScore,
      'questionnaireScore': questionnaireScore,
      'finalScore': finalScore,
      'riskLevel': riskLevel,
      'answers': answers,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }

  static String _riskLevelToString(RiskLevel level) {
    switch (level) {
      case RiskLevel.low:
        return 'low';
      case RiskLevel.medium:
        return 'medium';
      case RiskLevel.high:
        return 'high';
    }
  }
}
