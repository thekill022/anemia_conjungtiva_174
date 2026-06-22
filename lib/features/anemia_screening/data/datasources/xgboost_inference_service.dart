import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:onnxruntime/onnxruntime.dart';
import 'package:path_provider/path_provider.dart';

import '../../domain/entities/screening_result_entity.dart';

abstract class XgboostInferenceService {
  Future<double> predict(List<QuestionnaireAnswer> answers);
}

/// Maps the simplified 5-question questionnaire to the 8 raw features
/// expected by the tabular XGBoost model.
///
/// NOTE: This is an MVP heuristic. For clinical use the questionnaire
/// should be expanded to collect the exact numeric features the model was
/// trained on (age, gender, pregnancy status, protein_g, iron_mg,
/// vitamin_c_mg, caffeine_mg, bmi).
class _QuestionnaireToXgbFeaturesMapper {
  static const List<String> featureNames = [
    'age',
    'gender',
    'is_pregnant',
    'protein_g',
    'iron_mg',
    'vitamin_c_mg',
    'caffeine_mg',
    'bmi',
  ];

  // Default values for features not directly captured by the UI.
  static const double _defaultAge = 30.0;
  static const double _defaultGender = 2.0; // female
  static const double _defaultPregnant = 0.0;
  static const double _defaultCaffeineMg = 80.0;
  static const double _defaultBmi = 23.0;

  static List<double> map(List<QuestionnaireAnswer> answers) {
    final values = <String, int>{
      for (final answer in answers) answer.questionId: answer.value,
    };

    final meatIntake = values['meat_intake'] ?? 0;
    final greenVeg = values['green_veg'] ?? 0;
    final vitaminC = values['vitamin_c'] ?? 0;

    // Heuristic conversions from frequency answers (0-3) to approximate
    // nutritional intake values.
    final proteinG = 45.0 + meatIntake * 30.0;
    final ironMg = 6.0 + meatIntake * 4.0 + greenVeg * 1.5;
    final vitaminCMg = 25.0 + vitaminC * 35.0;

    return [
      _defaultAge,
      _defaultGender,
      _defaultPregnant,
      proteinG,
      ironMg,
      vitaminCMg,
      _defaultCaffeineMg,
      _defaultBmi,
    ];
  }
}

class XgboostInferenceServiceImpl implements XgboostInferenceService {
  // Model XGBoost dalam format ONNX (hasil konversi pipeline sklearn).
  static const String _modelAsset = 'assets/models/anemia_tabular_xgb.onnx';

  OrtSession? _session;
  OrtSessionOptions? _sessionOptions;

  Future<OrtSession> get _model async {
    if (_session != null) return _session!;

    // Ensure the global ONNX Runtime environment is initialized.
    OrtEnv.instance.init();

    final modelPath = await _loadModelFromAssets();

    _sessionOptions = OrtSessionOptions()
      ..setIntraOpNumThreads(2)
      ..appendCPUProvider(CPUFlags.useNone);

    _session = OrtSession.fromFile(
      File(modelPath),
      _sessionOptions!,
    );

    return _session!;
  }

  Future<String> _loadModelFromAssets() async {
    final tempDir = await getTemporaryDirectory();
    final modelFile = File('${tempDir.path}/anemia_tabular_xgb.onnx');

    // Hapus file lama jika ada untuk memastikan model terbaru dari assets
    if (await modelFile.exists()) {
      await modelFile.delete();
    }

    final byteData = await rootBundle.load(_modelAsset);
    final buffer = byteData.buffer.asUint8List();
    await modelFile.writeAsBytes(buffer, flush: true);

    return modelFile.path;
  }

  @override
  Future<double> predict(List<QuestionnaireAnswer> answers) async {
    final session = await _model;
    final features = _QuestionnaireToXgbFeaturesMapper.map(answers);

    final inputs = <String, OrtValue>{};
    for (int i = 0; i < _QuestionnaireToXgbFeaturesMapper.featureNames.length; i++) {
      final name = _QuestionnaireToXgbFeaturesMapper.featureNames[i];
      inputs[name] = OrtValueTensor.createTensorWithDataList(
        [Float32List.fromList([features[i]])],
        [1, 1],
      );
    }

    final runOptions = OrtRunOptions();
    final outputs = session.run(runOptions, inputs, ['probabilities']);
    runOptions.release();

    for (final input in inputs.values) {
      input.release();
    }

    final probabilities = outputs[0] as OrtValueTensor?;
    if (probabilities == null) {
      throw StateError('ONNX model did not return probabilities');
    }

    final value = probabilities.value;
    probabilities.release();

    // Output shape is [1, 2] -> [prob_class_0, prob_class_1].
    final List<List<num>> rows = value as List<List<num>>;
    return rows[0][1].toDouble();
  }

  void dispose() {
    _session?.release();
    _sessionOptions?.release();
    _session = null;
    _sessionOptions = null;
  }
}

class XgboostInferenceServiceStub implements XgboostInferenceService {
  const XgboostInferenceServiceStub();

  @override
  Future<double> predict(List<QuestionnaireAnswer> answers) async {
    // TODO: Ganti dengan implementasi runtime XGBoost (ONNX/TFLite) setelah model tersedia.
    // Untuk pengembangan UI/flow, kembalikan nilai deterministik.
    await Future.delayed(const Duration(milliseconds: 300));
    if (answers.isEmpty) return 0.0;
    final sum = answers.fold<int>(0, (acc, answer) => acc + answer.value);
    return (sum / (answers.length * 4)).clamp(0.0, 1.0);
  }
}
