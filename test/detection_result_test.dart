import 'package:flutter_application_1/features/detection/models/detection_result.dart';
import 'package:flutter_application_1/features/detection/models/disease_type.dart';
import 'package:flutter_test/flutter_test.dart';

DetectionResult _result(double confidence) {
  return DetectionResult(
    disease: DiseaseType.piricularia,
    confidence: confidence,
    imagePath: '/tmp/hoja.jpg',
    analyzedAt: DateTime(2026, 12, 7),
    probabilities: {
      DiseaseType.piricularia: confidence,
      DiseaseType.healthy: 1 - confidence,
    },
  );
}

void main() {
  test('el umbral mínimo de confianza es 40 %', () {
    expect(DetectionResult.minConfidence, 0.4);
  });

  test('por debajo de 40 % el resultado no es fiable (No concluyente)', () {
    expect(_result(0.0).isReliable, isFalse);
    expect(_result(0.39).isReliable, isFalse);
  });

  test('desde 40 % el resultado es fiable', () {
    expect(_result(0.4).isReliable, isTrue);
    expect(_result(0.6).isReliable, isTrue);
    expect(_result(0.99).isReliable, isTrue);
  });

  test('el porcentaje se redondea', () {
    expect(_result(0.404).confidencePercent, 40);
    expect(_result(0.876).confidencePercent, 88);
  });

  test('las probabilidades se ordenan de mayor a menor', () {
    final sorted = _result(0.3).sortedProbabilities;
    expect(sorted.first.key, DiseaseType.healthy);
    expect(sorted.last.key, DiseaseType.piricularia);
  });
}
