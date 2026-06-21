import 'package:equatable/equatable.dart';
import 'package:final_ucp/features/anemia_screening/domain/entities/screening_result_entity.dart';

class ScreeningHistoryEntity extends Equatable {
  final String id;
  final double finalScore;
  final RiskLevel riskLevel;
  final DateTime createdAt;

  const ScreeningHistoryEntity({
    required this.id,
    required this.finalScore,
    required this.riskLevel,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, finalScore, riskLevel, createdAt];
}
