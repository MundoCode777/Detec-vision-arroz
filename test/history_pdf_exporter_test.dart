import 'dart:convert';

import 'package:flutter_application_1/features/detection/models/disease_type.dart';
import 'package:flutter_application_1/features/history/data/history_pdf_exporter.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  test('el nombre del archivo lleva la fecha', () {
    expect(
      HistoryPdfExporter.fileName(DateTime(2026, 3, 9)),
      'arrozvision_historial_2026-03-09.pdf',
    );
  });

  test('crea un PDF aunque falten fotos y haya tildes o emojis', () async {
    final bytes = await HistoryPdfExporter.build(
      analyses: [
        analysis(DiseaseType.piricularia, 0.85, notes: 'Lote Ñandú, señal 🌾'),
        analysis(DiseaseType.healthy, 0.2),
      ],
      filterLabel: 'Todos',
      userName: 'José Pérez',
      userEmail: 'jose@finca.com',
      now: DateTime(2026, 12, 7),
    );

    expect(bytes.length, greaterThan(500));
    expect(ascii.decode(bytes.sublist(0, 4)), '%PDF');
  });
}
