import 'dart:convert';

import 'package:flutter_application_1/features/detection/models/disease_type.dart';
import 'package:flutter_application_1/features/history/models/saved_analysis.dart';
import 'package:flutter_application_1/features/history/providers/history_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  final items = [
    analysis(DiseaseType.piricularia, 0.9),
    analysis(DiseaseType.piricularia, 0.5),
    analysis(DiseaseType.piricularia, 0.2), // no concluyente
    analysis(DiseaseType.helminthosporium, 0.7),
    analysis(DiseaseType.bacteriosis, 0.8),
    analysis(DiseaseType.healthy, 0.95),
    analysis(DiseaseType.healthy, 0.3), // no concluyente
  ];

  int count(HistoryFilter filter) => items.where(filter.matches).length;

  test('Todos incluye cada análisis', () {
    expect(count(HistoryFilter.all), items.length);
  });

  test('cada enfermedad cuenta solo los resultados fiables', () {
    expect(count(HistoryFilter.piricularia), 2);
    expect(count(HistoryFilter.helminthosporium), 1);
    expect(count(HistoryFilter.bacteriosis), 1);
    expect(count(HistoryFilter.healthy), 1);
  });

  test('No concluyentes agrupa los de confianza menor a 40 %', () {
    expect(count(HistoryFilter.inconclusive), 2);
  });

  test('las categorías (sin Todos) no se superponen', () {
    final sum = HistoryFilter.values
        .where((f) => f != HistoryFilter.all)
        .map(count)
        .fold<int>(0, (a, b) => a + b);
    expect(sum, items.length);
  });

  test('SavedAnalysis se lee bien desde la base de datos', () {
    final saved = SavedAnalysis.fromMap({
      'id': 7,
      'user_id': 'abc',
      'disease': 'bacteriosis',
      'confidence': 0.75,
      'probabilities': jsonEncode({'bacteriosis': 0.75, 'healthy': 0.25}),
      'image_path': '/fotos/1.jpg',
      'analyzed_at': '2026-12-07T10:30:00.000',
      'notes': 'Lote 3',
    });

    expect(saved.disease, DiseaseType.bacteriosis);
    expect(saved.isReliable, isTrue);
    expect(saved.probabilities[DiseaseType.healthy], 0.25);
    expect(saved.analyzedAt, DateTime(2026, 12, 7, 10, 30));
    expect(saved.notes, 'Lote 3');
    expect(saved.copyWith(notes: 'Nuevo').notes, 'Nuevo');
  });
}
