import 'package:final_ucp/features/anemia_screening/domain/entities/screening_result_entity.dart';
import 'package:final_ucp/features/screening_history/domain/entities/screening_history_entity.dart';

class ScreeningHistoryModel {
  final String id;
  final double finalScore;
  final String riskLevel;
  final DateTime createdAt;

  const ScreeningHistoryModel({
    required this.id,
    required this.finalScore,
    required this.riskLevel,
    required this.createdAt,
  });

  factory ScreeningHistoryModel.fromJson(Map<String, dynamic> json) {
    return ScreeningHistoryModel(
      id: json['id']?.toString() ?? '',
      finalScore: (json['finalScore'] as num?)?.toDouble() ?? 0.0,
      riskLevel: json['riskLevel']?.toString() ?? 'low',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'].toString())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'finalScore': finalScore,
      'riskLevel': riskLevel,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  ScreeningHistoryEntity toEntity() {
    return ScreeningHistoryEntity(
      id: id,
      finalScore: finalScore,
      riskLevel: _parseRiskLevel(riskLevel),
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
