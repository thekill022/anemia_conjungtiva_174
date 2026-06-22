import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

abstract class MobilenetInferenceService {
  Future<double> classify(String imagePath);
}

class _PreprocessIsolateArgs {
  final String imagePath;
  final int inputSize;

  const _PreprocessIsolateArgs({
    required this.imagePath,
    required this.inputSize,
  });
}

/// Runs only the heavy image preprocessing in a background isolate.
/// Returns a flat Float32List of shape [1 * inputSize * inputSize * 3].
Float32List _preprocessInIsolate(_PreprocessIsolateArgs args) {
  final file = File(args.imagePath);
  final bytes = file.readAsBytesSync();
  img.Image? image = img.decodeImage(bytes);

  if (image == null) {
    throw FormatException('Tidak dapat membaca gambar: ${args.imagePath}');
  }

  // Resize ke inputSize x inputSize dengan crop center (maintain aspect ratio)
  image = _resizeWithCenterCrop(image, args.inputSize);

  // Get raw RGB bytes, then normalize to [0, 1] as a flat Float32List.
  // The exported TFLite model expects the same normalization used during
  // training: pixels scaled from [0,255] to [0,1].
  final rgbBytes = image.getBytes(order: img.ChannelOrder.rgb);
  final totalPixels = args.inputSize * args.inputSize * 3;
  final input = Float32List(totalPixels);
  for (int i = 0; i < rgbBytes.length; i++) {
    input[i] = rgbBytes[i] / 255.0;
  }

  return input;
}

img.Image _resizeWithCenterCrop(img.Image image, int targetSize) {
  final int srcWidth = image.width;
  final int srcHeight = image.height;

  // Tentukan dimensi crop berdasarkan aspect ratio
  final int cropSize = srcWidth < srcHeight ? srcWidth : srcHeight;
  final int cropX = (srcWidth - cropSize) ~/ 2;
  final int cropY = (srcHeight - cropSize) ~/ 2;

  // Crop center square
  img.Image cropped = img.copyCrop(
    image,
    x: cropX,
    y: cropY,
    width: cropSize,
    height: cropSize,
  );

  // Resize ke target size (linear is faster than cubic and accurate enough)
  return img.copyResize(
    cropped,
    width: targetSize,
    height: targetSize,
    interpolation: img.Interpolation.linear,
  );
}

class MobilenetInferenceServiceImpl implements MobilenetInferenceService {
  // Model baru yang dikonversi dari anemia_cnn (1).keras
  static const String _modelAsset = 'assets/models/conjunctiva_mobilenet.tflite';
  static const int _inputSize = 224;

  String? _modelPath;
  Interpreter? _interpreter;

  Future<String> get _modelPathAsync async {
    if (_modelPath != null) return _modelPath!;
    _modelPath = await _loadModelFromAssets();
    return _modelPath!;
  }

  Future<String> _loadModelFromAssets() async {
    final tempDir = await getTemporaryDirectory();
    final modelFile = File('${tempDir.path}/mobilenet_v2.tflite');

    if (await modelFile.exists()) {
      return modelFile.path;
    }

    final byteData = await rootBundle.load(_modelAsset);
    final buffer = byteData.buffer.asUint8List();
    await modelFile.writeAsBytes(buffer, flush: true);

    return modelFile.path;
  }

  Future<Interpreter> get _model async {
    if (_interpreter != null) return _interpreter!;

    final modelPath = await _modelPathAsync;
    final interpreterOptions = InterpreterOptions()
      ..threads = 2
      ..useNnApiForAndroid = false;

    _interpreter = Interpreter.fromFile(
      File(modelPath),
      options: interpreterOptions,
    );

    return _interpreter!;
  }

  @override
  Future<double> classify(String imagePath) async {
    final interpreter = await _model;

    // Run the heavy preprocessing off the UI thread.
    final Float32List inputBuffer = !kIsWeb
        ? await compute(
            _preprocessInIsolate,
            _PreprocessIsolateArgs(
              imagePath: imagePath,
              inputSize: _inputSize,
            ),
          )
        : _preprocessInIsolate(
            _PreprocessIsolateArgs(
              imagePath: imagePath,
              inputSize: _inputSize,
            ),
          );

    // Pass the underlying ByteBuffer so tflite_flutter copies the raw bytes
    // directly instead of recursively converting nested lists.
    final output = List.generate(1, (_) => List<double>.filled(1, 0.0));
    interpreter.run(inputBuffer.buffer, output);

    return output[0][0];
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
  }
}

class MobilenetInferenceServiceStub implements MobilenetInferenceService {
  const MobilenetInferenceServiceStub();

  @override
  Future<double> classify(String imagePath) async {
    // TODO: Ganti dengan implementasi tflite_flutter setelah model .tflite tersedia.
    await Future.delayed(const Duration(milliseconds: 500));
    return 0.55;
  }
}
