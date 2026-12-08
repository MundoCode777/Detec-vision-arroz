import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import '../models/disease_type.dart';
import 'disease_classifier.dart';

const int _inputSize = 224;

/// Clasificador real: ejecuta el modelo TensorFlow Lite dentro del celular.
class TfliteDiseaseClassifier implements DiseaseClassifier {
  static const String _modelPath = 'assets/models/modelo_arroz.tflite';
  static const String _labelsPath = 'assets/models/etiquetas.txt';

  Interpreter? _interpreter;
  List<DiseaseType>? _classes;

  @override
  bool get isSimulated => false;

  Future<void> _ensureLoaded() async {
    if (_interpreter != null) return;

    final labelsText = await rootBundle.loadString(_labelsPath);
    final classes = labelsText
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .map(_parseLabel)
        .toList();

    final interpreter = await Interpreter.fromAsset(_modelPath);

    final outputSize = interpreter.getOutputTensor(0).shape.last;
    if (outputSize != classes.length) {
      throw StateError(
        'El modelo tiene $outputSize clases y etiquetas.txt tiene '
        '${classes.length}. Deben coincidir.',
      );
    }

    _classes = classes;
    _interpreter = interpreter;
  }

  DiseaseType _parseLabel(String label) {
    switch (label.toLowerCase()) {
      case 'piricularia':
        return DiseaseType.piricularia;
      case 'helminthosporium':
        return DiseaseType.helminthosporium;
      case 'bacteriosis':
        return DiseaseType.bacteriosis;
      case 'sana':
        return DiseaseType.healthy;
      default:
        throw StateError('Etiqueta desconocida en etiquetas.txt: $label');
    }
  }

  @override
  Future<Map<DiseaseType, double>> classify(String imagePath) async {
    await _ensureLoaded();
    final interpreter = _interpreter!;
    final classes = _classes!;

    // La foto se lee y se redimensiona en segundo plano.
    final pixels = await compute(_preprocess, imagePath);

    final input = pixels.reshape([1, _inputSize, _inputSize, 3]);
    final output = List<double>.filled(
      classes.length,
      0.0,
    ).reshape([1, classes.length]);

    interpreter.run(input, output);

    final scores = (output[0] as List)
        .map((value) => (value as num).toDouble())
        .toList();

    // Para comparar con el script de Python (solo aparece en modo debug).
    final resumen = [
      for (var i = 0; i < classes.length; i++)
        '${classes[i].label} ${(scores[i] * 100).toStringAsFixed(1)} %',
    ].join('  ');
    debugPrint('Probabilidades: $resumen');

    return {for (var i = 0; i < classes.length; i++) classes[i]: scores[i]};
  }
}

/// Lee la imagen y la deja en 224x224 (RGB, valores 0-255).
/// Igual que en el entrenamiento: no se corrige la rotación EXIF.
/// Debe ser una función de nivel superior para poder correr en otro hilo.
Float32List _preprocess(String path) {
  final bytes = File(path).readAsBytesSync();
  final decoded = img.decodeImage(bytes);
  if (decoded == null) {
    throw StateError('No se pudo leer la imagen.');
  }

  final resized = img.copyResize(
    decoded,
    width: _inputSize,
    height: _inputSize,
    interpolation: img.Interpolation.linear,
  );

  final data = Float32List(_inputSize * _inputSize * 3);
  var index = 0;
  for (var y = 0; y < _inputSize; y++) {
    for (var x = 0; x < _inputSize; x++) {
      final pixel = resized.getPixel(x, y);
      data[index++] = pixel.r.toDouble();
      data[index++] = pixel.g.toDouble();
      data[index++] = pixel.b.toDouble();
    }
  }
  return data;
}
