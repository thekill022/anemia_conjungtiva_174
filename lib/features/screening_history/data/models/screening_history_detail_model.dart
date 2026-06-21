import 'package:final_ucp/features/anemia_screening/domain/entities/screening_result_entity.dart';

class ScreeningHistoryDetailModel {
  final String id;
  final String? userId;
  final String? imagePath;
  final double imageScore;
  final double questionnaireScore;
  final double finalScore;
  final String riskLevel;
  final List<Map<String, dynamic>> answers;
  final DateTime createdAt;

  const ScreeningHistoryDetailModel({
    required this.id,
    this.userId,
    this.imagePath,
    required this.imageScore,
    required this.questionnaireScore,
    required this.finalScore,
    required this.riskLevel,
    required this.answers,
    required this.createdAt,
  });

  factory ScreeningHistoryDetailModel.fromJson(Map<String, dynamic> json) {
    return ScreeningHistoryDetailModel(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString(),
      imagePath: json['imagePath']?.toString(),
      imageScore: (json['imageScore'] as num?)?.toDouble() ?? 0.0,
      questionnaireScore:
          (json['questionnaireScore'] as num?)?.toDouble() ?? 0.0,
      finalScore: (json['finalScore'] as num?)?.toDouble() ?? 0.0,
      riskLevel: json['riskLevel']?.toString() ?? 'low',
      answers: (json['answers'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'].toString())
          : DateTime.now(),
    );
  }

  ScreeningResultEntity toEntity() {
    return ScreeningResultEntity(
      id: id,
      userId: userId,
      imagePath: imagePath,
      imageScore: imageScore,
      questionnaireScore: questionnaireScore,
      finalScore: finalScore,
      riskLevel: ScreeningResultModelHelper.parseRiskLevel(riskLevel),
      answers: answers
          .map((a) => QuestionnaireAnswer(
                questionId: a['questionId']?.toString() ?? '',
                value: (a['value'] as num?)?.toInt() ?? 0,
              ))
          .toList(),
      createdAt: createdAt,
    );
  }
}

class ScreeningResultModelHelper {
  static RiskLevel parseRiskLevel(String value) {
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
