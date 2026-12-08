import 'package:flutter_application_1/features/detection/models/disease_type.dart';
import 'package:flutter_application_1/features/history/models/saved_analysis.dart';

int _nextId = 1;

/// Crea un análisis guardado de prueba.
SavedAnalysis analysis(
  DiseaseType disease,
  double confidence, {
  DateTime? at,
  String notes = '',
  String imagePath = '/no/existe.jpg',
}) {
  return SavedAnalysis(
    id: _nextId++,
    userId: 'usuario-prueba',
    disease: disease,
    confidence: confidence,
    probabilities: {disease: confidence},
    imagePath: imagePath,
    analyzedAt: at ?? DateTime(2026, 12, 7, 10),
    notes: notes,
  );
}
