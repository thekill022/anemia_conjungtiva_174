import 'package:final_ucp/features/anemia_screening/domain/entities/screening_result_entity.dart';
import 'package:final_ucp/features/screening_history/domain/entities/screening_history_entity.dart';

class ScreeningHistoryModel {
  final String id;
  final double finalScore;
  final String riskLabel;
  final DateTime createdAt;

  const ScreeningHistoryModel({
    required this.id,
    required this.finalScore,
    required this.riskLabel,
    required this.createdAt,
  });

  factory ScreeningHistoryModel.fromJson(Map<String, dynamic> json) {
    return ScreeningHistoryModel(
      id: json['id']?.toString() ?? '',
      finalScore: (json['final_score'] as num?)?.toDouble() ?? 0.0,
      riskLabel: json['risk_label']?.toString() ?? 'low',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'].toString())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'final_score': finalScore,
      'risk_label': riskLabel,
      'created_at': createdAt.toIso8601String(),
    };
  }

  ScreeningHistoryEntity toEntity() {
    return ScreeningHistoryEntity(
      id: id,
      finalScore: finalScore,
      riskLevel: _parseRiskLevel(riskLabel),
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
