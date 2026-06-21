import 'dart:convert';
import 'package:flutter/services.dart';

class ScreeningConfig {
  final double imageWeight;
  final double questionnaireWeight;
  final double lowRiskThreshold;
  final double mediumRiskThreshold;

  const ScreeningConfig({
    required this.imageWeight,
    required this.questionnaireWeight,
    required this.lowRiskThreshold,
    required this.mediumRiskThreshold,
  });

  factory ScreeningConfig.fromJson(Map<String, dynamic> json) {
    return ScreeningConfig(
      imageWeight: (json['imageWeight'] as num).toDouble(),
      questionnaireWeight: (json['questionnaireWeight'] as num).toDouble(),
      lowRiskThreshold: (json['lowRiskThreshold'] as num).toDouble(),
      mediumRiskThreshold: (json['mediumRiskThreshold'] as num).toDouble(),
    );
  }
}

abstract class ScreeningConfigDataSource {
  Future<ScreeningConfig> getConfig();
}

class ScreeningConfigAssetDataSource implements ScreeningConfigDataSource {
  ScreeningConfig? _cachedConfig;

  @override
  Future<ScreeningConfig> getConfig() async {
    if (_cachedConfig != null) {
      return _cachedConfig!;
    }

    final jsonString = await rootBundle.loadString(
      'assets/config/screening_config.json',
    );
    final json = jsonDecode(jsonString) as Map<String, dynamic>;
    _cachedConfig = ScreeningConfig.fromJson(json);
    return _cachedConfig!;
  }
}
