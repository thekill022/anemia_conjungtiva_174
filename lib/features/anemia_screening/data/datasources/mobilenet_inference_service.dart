import 'dart:io';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

abstract class MobilenetInferenceService {
  Future<double> classify(String imagePath);
}

class MobilenetInferenceServiceImpl implements MobilenetInferenceService {
  // Model baru yang dikonversi dari anemia_cnn (1).keras
  static const String _modelAsset = 'assets/models/conjunctiva_mobilenet.tflite';
  static const int _inputSize = 224;

  Interpreter? _interpreter;

  Future<Interpreter> get _model async {
    if (_interpreter != null) return _interpreter!;

    final modelPath = await _loadModelFromAssets();
    final interpreterOptions = InterpreterOptions()
      ..threads = 2
      ..useNnApiForAndroid = false;

    _interpreter = Interpreter.fromFile(
      File(modelPath),
      options: interpreterOptions,
    );

    return _interpreter!;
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

  @override
  Future<double> classify(String imagePath) async {
    final interpreter = await _model;

    final inputBuffer = await _preprocessImage(imagePath);

    // Output shape [1, 1] sesuai hasil konversi TFLite
    final output = List.generate(
      1,
      (_) => List<double>.filled(1, 0.0),
    );

    interpreter.run(inputBuffer, output);

    return output[0][0];
  }

  Future<List<List<List<List<double>>>>> _preprocessImage(
    String imagePath,
  ) async {
    final file = File(imagePath);
    final bytes = await file.readAsBytes();
    img.Image? image = img.decodeImage(bytes);

    if (image == null) {
      throw FormatException('Tidak dapat membaca gambar: $imagePath');
    }

    // Resize ke 224x224 dengan crop center (maintain aspect ratio)
    image = _resizeWithCenterCrop(image, _inputSize);

    // Bentuk input: [1, 224, 224, 3]
    final input = List.generate(
      1,
      (_) => List.generate(
        _inputSize,
        (y) => List.generate(
          _inputSize,
          (x) {
            final pixel = image!.getPixel(x, y);
            return [
              pixel.r.toDouble(),
              pixel.g.toDouble(),
              pixel.b.toDouble(),
            ];
          },
        ),
      ),
    );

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

    // Resize ke target size
    return img.copyResize(
      cropped,
      width: targetSize,
      height: targetSize,
      interpolation: img.Interpolation.cubic,
    );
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
