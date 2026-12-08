import 'package:flutter_application_1/features/detection/models/disease_type.dart';
import 'package:flutter_application_1/features/history/providers/history_provider.dart';
import 'package:flutter_application_1/features/stats/data/stats_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  // Lunes 7 de diciembre de 2026.
  final now = DateTime(2026, 12, 7, 18);

  test('distribución y conteo de hojas con síntomas', () {
    final items = [
      analysis(DiseaseType.piricularia, 0.9),
      analysis(DiseaseType.bacteriosis, 0.6),
      analysis(DiseaseType.healthy, 0.8),
      analysis(DiseaseType.helminthosporium, 0.1),
    ];

    final distribution = StatsCalculator.distribution(items);
    expect(distribution[HistoryFilter.piricularia], 1);
    expect(distribution[HistoryFilter.bacteriosis], 1);
    expect(distribution[HistoryFilter.healthy], 1);
    expect(distribution[HistoryFilter.helminthosporium], 0);
    expect(distribution[HistoryFilter.inconclusive], 1);
    expect(StatsCalculator.withDisease(items), 2);
  });

  test('la semana empieza el lunes', () {
    final sunday = DateTime(2026, 12, 13, 23);
    expect(
      StatsCalculator.periodStart(sunday, StatsPeriod.week),
      DateTime(2026, 12, 7),
    );
  });

  test('agrupa por semana terminando en la actual', () {
    final items = [
      analysis(DiseaseType.piricularia, 0.9, at: DateTime(2026, 12, 7, 9)),
      analysis(DiseaseType.healthy, 0.9, at: DateTime(2026, 12, 6, 9)),
      analysis(DiseaseType.healthy, 0.9, at: DateTime(2026, 11, 30, 9)),
      analysis(DiseaseType.healthy, 0.9, at: DateTime(2026, 1, 1)), // fuera
    ];

    final weeks = StatsCalculator.byPeriod(
      items,
      StatsPeriod.week,
      count: 3,
      now: now,
    );

    expect(weeks.map((w) => w.label), ['23/11', '30/11', '07/12']);
    expect(weeks.map((w) => w.total), [0, 2, 1]);
    expect(weeks.last.withDisease, 1);
  });

  test('agrupa por mes, incluso cruzando el año', () {
    final items = [
      analysis(DiseaseType.bacteriosis, 0.7, at: DateTime(2026, 12, 1)),
      analysis(DiseaseType.healthy, 0.7, at: DateTime(2026, 11, 15)),
      analysis(DiseaseType.healthy, 0.7, at: DateTime(2026, 10, 31, 23)),
    ];

    final months = StatsCalculator.byPeriod(
      items,
      StatsPeriod.month,
      count: 3,
      now: now,
    );

    expect(months.map((m) => m.label), ['Oct', 'Nov', 'Dic']);
    expect(months.map((m) => m.total), [1, 1, 1]);

    final january = StatsCalculator.byPeriod(
      items,
      StatsPeriod.month,
      count: 2,
      now: DateTime(2027, 1, 5),
    );
    expect(january.map((m) => m.label), ['Dic', 'Ene']);
    expect(january.first.total, 1);
  });
}
