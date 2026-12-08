import '../../detection/models/disease_type.dart';
import '../../history/models/saved_analysis.dart';
import '../../history/providers/history_provider.dart';

enum StatsPeriod { week, month }

/// Una barra del gráfico de tiempo: un periodo y cuántos análisis tuvo.
class PeriodCount {
  final DateTime start;
  final String label;
  final int total;
  final int withDisease;

  const PeriodCount({
    required this.start,
    required this.label,
    required this.total,
    required this.withDisease,
  });
}

/// Cálculos de estadísticas a partir del historial local.
/// Funciones puras para poder probarse fácilmente.
class StatsCalculator {
  StatsCalculator._();

  static const List<String> _months = [
    'Ene',
    'Feb',
    'Mar',
    'Abr',
    'May',
    'Jun',
    'Jul',
    'Ago',
    'Sep',
    'Oct',
    'Nov',
    'Dic',
  ];

  /// Categorías que se muestran en la distribución, en este orden.
  static const List<HistoryFilter> categories = [
    HistoryFilter.piricularia,
    HistoryFilter.helminthosporium,
    HistoryFilter.bacteriosis,
    HistoryFilter.healthy,
    HistoryFilter.inconclusive,
  ];

  /// Cuántos análisis hay de cada categoría.
  static Map<HistoryFilter, int> distribution(List<SavedAnalysis> items) {
    return {
      for (final category in categories)
        category: items.where(category.matches).length,
    };
  }

  /// Análisis fiables con alguna enfermedad.
  static int withDisease(List<SavedAnalysis> items) {
    return items.where((a) => a.isReliable && !a.disease.isHealthy).length;
  }

  /// Agrupa por semana (lunes a domingo) o por mes, de la más antigua a la
  /// más reciente, terminando en el periodo de [now].
  static List<PeriodCount> byPeriod(
    List<SavedAnalysis> items,
    StatsPeriod period, {
    int count = 6,
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now();
    final current = periodStart(reference, period);

    final starts = <DateTime>[
      for (var i = count - 1; i >= 0; i--) _shift(current, period, -i),
    ];

    return [
      for (final start in starts)
        () {
          final end = _shift(start, period, 1);
          final inPeriod = items.where(
            (a) => !a.analyzedAt.isBefore(start) && a.analyzedAt.isBefore(end),
          );
          return PeriodCount(
            start: start,
            label: _label(start, period),
            total: inPeriod.length,
            withDisease: inPeriod
                .where((a) => a.isReliable && !a.disease.isHealthy)
                .length,
          );
        }(),
    ];
  }

  /// Primer instante de la semana (lunes) o del mes que contiene [date].
  static DateTime periodStart(DateTime date, StatsPeriod period) {
    switch (period) {
      case StatsPeriod.week:
        final day = DateTime(date.year, date.month, date.day);
        return DateTime(day.year, day.month, day.day - (day.weekday - 1));
      case StatsPeriod.month:
        return DateTime(date.year, date.month);
    }
  }

  static DateTime _shift(DateTime start, StatsPeriod period, int amount) {
    switch (period) {
      case StatsPeriod.week:
        return DateTime(start.year, start.month, start.day + 7 * amount);
      case StatsPeriod.month:
        return DateTime(start.year, start.month + amount);
    }
  }

  static String _label(DateTime start, StatsPeriod period) {
    switch (period) {
      case StatsPeriod.week:
        final day = start.day.toString().padLeft(2, '0');
        final month = start.month.toString().padLeft(2, '0');
        return '$day/$month';
      case StatsPeriod.month:
        return _months[start.month - 1];
    }
  }
}
