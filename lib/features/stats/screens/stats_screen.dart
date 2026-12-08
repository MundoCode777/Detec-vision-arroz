import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/fade_slide.dart';
import '../../../core/widgets/section_card.dart';
import '../../detection/models/disease_type.dart';
import '../../history/providers/history_provider.dart';
import '../data/stats_calculator.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  StatsPeriod _period = StatsPeriod.week;

  static Color _colorFor(HistoryFilter category) {
    switch (category) {
      case HistoryFilter.piricularia:
        return DiseaseType.piricularia.color;
      case HistoryFilter.helminthosporium:
        return DiseaseType.helminthosporium.color;
      case HistoryFilter.bacteriosis:
        return DiseaseType.bacteriosis.color;
      case HistoryFilter.healthy:
        return DiseaseType.healthy.color;
      case HistoryFilter.inconclusive:
      case HistoryFilter.all:
        return AppColors.textLight;
    }
  }

  @override
  Widget build(BuildContext context) {
    final history = context.watch<HistoryProvider>();
    final items = history.items;
    final distribution = StatsCalculator.distribution(items);
    final periods = StatsCalculator.byPeriod(items, _period);
    final sick = StatsCalculator.withDisease(items);
    final healthy = distribution[HistoryFilter.healthy] ?? 0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      children: [
        FadeSlide(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Estadísticas',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                items.isEmpty
                    ? 'Aún no hay análisis para resumir'
                    : 'Resumen de tus análisis guardados en este teléfono',
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.textLight,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        FadeSlide(
          delay: const Duration(milliseconds: 80),
          child: Row(
            children: [
              Expanded(
                child: _NumberTile(
                  value: items.length,
                  label: 'Análisis',
                  icon: Icons.document_scanner_rounded,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _NumberTile(
                  value: sick,
                  label: 'Con síntomas',
                  icon: Icons.warning_amber_rounded,
                  color: DiseaseType.bacteriosis.color,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _NumberTile(
                  value: healthy,
                  label: 'Sanas',
                  icon: Icons.check_circle_rounded,
                  color: DiseaseType.healthy.color,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FadeSlide(
          delay: const Duration(milliseconds: 160),
          child: SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _CardTitle(
                  title: 'Distribución por diagnóstico',
                  subtitle: 'Qué se encontró en las hojas analizadas',
                ),
                const SizedBox(height: 18),
                for (final category in StatsCalculator.categories)
                  _DistributionBar(
                    label: category.label,
                    count: distribution[category] ?? 0,
                    total: items.length,
                    color: _colorFor(category),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        FadeSlide(
          delay: const Duration(milliseconds: 240),
          child: SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _CardTitle(
                        title: 'Análisis en el tiempo',
                        subtitle: _period == StatsPeriod.week
                            ? 'Últimas 6 semanas'
                            : 'Últimos 6 meses',
                      ),
                    ),
                    _PeriodToggle(
                      value: _period,
                      onChanged: (p) => setState(() => _period = p),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _PeriodChart(
                  key: ValueKey(_period),
                  periods: periods,
                  barColor: AppColors.primary,
                  diseaseColor: DiseaseType.piricularia.color,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const _Legend(color: AppColors.primary, label: 'Total'),
                    const SizedBox(width: 16),
                    _Legend(
                      color: DiseaseType.piricularia.color,
                      label: 'Con síntomas',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CardTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const _CardTitle({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 13, color: AppColors.textLight),
        ),
      ],
    );
  }
}

class _NumberTile extends StatelessWidget {
  final int value;
  final String label;
  final IconData icon;
  final Color color;

  const _NumberTile({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value.toDouble()),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => Text(
              v.round().toString(),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: AppColors.textLight),
          ),
        ],
      ),
    );
  }
}

class _DistributionBar extends StatelessWidget {
  final String label;
  final int count;
  final int total;
  final Color color;

  const _DistributionBar({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final fraction = total == 0 ? 0.0 : count / total;
    final percent = (fraction * 100).round();

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              Text(
                '$count · $percent %',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Stack(
              children: [
                Container(height: 10, color: AppColors.fieldFill),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: fraction),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, _) => FractionallySizedBox(
                    widthFactor: v,
                    child: Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodToggle extends StatelessWidget {
  final StatsPeriod value;
  final ValueChanged<StatsPeriod> onChanged;

  const _PeriodToggle({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    Widget option(StatsPeriod period, String text) {
      final selected = period == value;
      return GestureDetector(
        onTap: () => onChanged(period),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: selected ? AppColors.primaryDark : AppColors.textLight,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          option(StatsPeriod.week, 'Semana'),
          option(StatsPeriod.month, 'Mes'),
        ],
      ),
    );
  }
}

class _PeriodChart extends StatelessWidget {
  static const double _chartHeight = 140;

  final List<PeriodCount> periods;
  final Color barColor;
  final Color diseaseColor;

  const _PeriodChart({
    super.key,
    required this.periods,
    required this.barColor,
    required this.diseaseColor,
  });

  @override
  Widget build(BuildContext context) {
    final maxValue = math.max(
      1,
      periods.fold<int>(0, (m, p) => math.max(m, p.total)),
    );

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (_, progress, _) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final period in periods)
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    period.total == 0 ? '' : '${period.total}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: _chartHeight,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        width: 22,
                        height: math.max(
                          4,
                          _chartHeight * progress * period.total / maxValue,
                        ),
                        decoration: BoxDecoration(
                          color: period.total == 0
                              ? AppColors.fieldFill
                              : barColor.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.bottomCenter,
                        clipBehavior: Clip.antiAlias,
                        child: period.withDisease == 0
                            ? null
                            : FractionallySizedBox(
                                heightFactor: period.withDisease / period.total,
                                widthFactor: 1,
                                child: ColoredBox(color: diseaseColor),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    period.label,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textLight,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;

  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textLight),
        ),
      ],
    );
  }
}
