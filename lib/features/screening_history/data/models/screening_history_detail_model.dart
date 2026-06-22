import 'package:final_ucp/features/anemia_screening/domain/entities/screening_result_entity.dart';

class ScreeningHistoryDetailModel {
  final String id;
  final String? userId;
  final double finalScore;
  final String riskLabel;
  final String? recommendation;
  final String? screeningResult;
  final double questionnaireScore;
  final double eyeScore;
  final List<Map<String, dynamic>> answerJson;
  final DateTime createdAt;

  const ScreeningHistoryDetailModel({
    required this.id,
    this.userId,
    required this.finalScore,
    required this.riskLabel,
    this.recommendation,
    this.screeningResult,
    required this.questionnaireScore,
    required this.eyeScore,
    required this.answerJson,
    required this.createdAt,
  });

  factory ScreeningHistoryDetailModel.fromJson(Map<String, dynamic> json) {
    return ScreeningHistoryDetailModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString(),
      finalScore: (json['final_score'] as num?)?.toDouble() ?? 0.0,
      riskLabel: json['risk_label']?.toString() ?? 'low',
      recommendation: json['recommendation']?.toString(),
      screeningResult: json['screening_result']?.toString(),
      questionnaireScore: (json['questionnaire_score'] as num?)?.toDouble() ?? 0.0,
      eyeScore: (json['eye_score'] as num?)?.toDouble() ?? 0.0,
      answerJson: (json['answer_json'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'].toString())
          : DateTime.now(),
    );
  }

  ScreeningResultEntity toEntity() {
    return ScreeningResultEntity(
      id: id,
      userId: userId,
      finalScore: finalScore,
      riskLevel: _parseRiskLevel(riskLabel),
      recommendation: recommendation,
      screeningResult: screeningResult,
      questionnaireScore: questionnaireScore,
      eyeScore: eyeScore,
      answers: answerJson
          .map((a) => QuestionnaireAnswer(
                questionId: a['questionId']?.toString() ?? '',
                value: (a['value'] as num?)?.toInt() ?? 0,
              ))
          .toList(),
      createdAt: createdAt,
    );
  }

  static RiskLevel _parseRiskLevel(String value) {
    switch (value.toLowerCase()) {
      case 'medium':
        return RiskLevel.medium;
      case 'high':
        return RiskLevel.high;
      case 'low':
      default:
        return RiskLevel.low;
    }
  }
}
