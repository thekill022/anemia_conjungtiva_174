import 'package:final_ucp/features/anemia_screening/domain/entities/screening_result_entity.dart';

class ScreeningResultModel {
  final String? id;
  final String? userId;
  final double finalScore;
  final String riskLabel;
  final String? recommendation;
  final String? screeningResult;
  final double questionnaireScore;
  final double eyeScore;
  final List<Map<String, dynamic>> answerJson;
  final DateTime? createdAt;

  const ScreeningResultModel({
    this.id,
    this.userId,
    required this.finalScore,
    required this.riskLabel,
    this.recommendation,
    this.screeningResult,
    required this.questionnaireScore,
    required this.eyeScore,
    required this.answerJson,
    this.createdAt,
  });

  factory ScreeningResultModel.fromEntity(ScreeningResultEntity entity) {
    return ScreeningResultModel(
      id: entity.id,
      userId: entity.userId,
      finalScore: entity.finalScore,
      riskLabel: _riskLevelToString(entity.riskLevel),
      recommendation: entity.recommendation,
      screeningResult: entity.screeningResult,
      questionnaireScore: entity.questionnaireScore,
      eyeScore: entity.eyeScore,
      answerJson: entity.answers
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
      'final_score': finalScore,
      'risk_label': riskLabel,
      if (recommendation != null) 'recommendation': recommendation,
      if (screeningResult != null) 'screening_result': screeningResult,
      'questionnaire_score': questionnaireScore,
      'eye_score': eyeScore,
      'answer_json': answerJson,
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
