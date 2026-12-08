import 'dart:convert';

import '../../detection/models/detection_result.dart';
import '../../detection/models/disease_type.dart';

/// Un análisis guardado en el teléfono.
class SavedAnalysis {
  final int id;
  final String userId;
  final DiseaseType disease;
  final double confidence; // de 0.0 a 1.0
  final Map<DiseaseType, double> probabilities;
  final String imagePath;
  final DateTime analyzedAt;
  final String notes;

  const SavedAnalysis({
    required this.id,
    required this.userId,
    required this.disease,
    required this.confidence,
    required this.probabilities,
    required this.imagePath,
    required this.analyzedAt,
    required this.notes,
  });

  bool get isReliable => confidence >= DetectionResult.minConfidence;

  int get confidencePercent => (confidence * 100).round();

  List<MapEntry<DiseaseType, double>> get sortedProbabilities {
    final entries = probabilities.entries.toList();
    entries.sort((a, b) => b.value.compareTo(a.value));
    return entries;
  }

  SavedAnalysis copyWith({String? notes}) {
    return SavedAnalysis(
      id: id,
      userId: userId,
      disease: disease,
      confidence: confidence,
      probabilities: probabilities,
      imagePath: imagePath,
      analyzedAt: analyzedAt,
      notes: notes ?? this.notes,
    );
  }

  factory SavedAnalysis.fromMap(Map<String, Object?> map) {
    final raw =
        jsonDecode(map['probabilities'] as String) as Map<String, dynamic>;

    return SavedAnalysis(
      id: map['id'] as int,
      userId: map['user_id'] as String,
      disease: DiseaseType.values.byName(map['disease'] as String),
      confidence: (map['confidence'] as num).toDouble(),
      probabilities: {
        for (final entry in raw.entries)
          DiseaseType.values.byName(entry.key): (entry.value as num).toDouble(),
      },
      imagePath: map['image_path'] as String,
      analyzedAt: DateTime.parse(map['analyzed_at'] as String),
      notes: (map['notes'] as String?) ?? '',
    );
  }
}
