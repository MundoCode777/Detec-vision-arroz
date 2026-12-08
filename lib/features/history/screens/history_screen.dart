import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/fade_slide.dart';
import '../../results/screens/result_screen.dart';
import '../models/saved_analysis.dart';
import '../providers/history_provider.dart';
import '../widgets/analysis_tile.dart';
import '../widgets/confirm_delete.dart';
import '../widgets/export_pdf_button.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  void _open(BuildContext context, SavedAnalysis analysis) {
    Navigator.pushNamed(
      context,
      AppRoutes.result,
      arguments: ResultScreenArgs(analysisId: analysis.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final history = context.watch<HistoryProvider>();
    final items = history.filteredItems;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
          child: FadeSlide(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Historial',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    ExportPdfButton(),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${history.items.length} análisis guardados en este teléfono',
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.textLight,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        FadeSlide(
          delay: const Duration(milliseconds: 100),
          child: SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: HistoryFilter.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, index) {
                final filter = HistoryFilter.values[index];
                final selected = filter == history.filter;
                return ChoiceChip(
                  label: Text('${filter.label} (${history.countFor(filter)})'),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (_) => history.setFilter(filter),
                  selectedColor: AppColors.primaryLight,
                  backgroundColor: AppColors.surface,
                  side: BorderSide(
                    color: selected ? AppColors.primary : AppColors.fieldFill,
                  ),
                  labelStyle: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? AppColors.primaryDark
                        : AppColors.textDark,
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: history.isLoading && history.items.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : items.isEmpty
              ? _EmptyState(hasAnyAnalysis: history.items.isNotEmpty)
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, index) {
                    final analysis = items[index];
                    return FadeSlide(
                      key: ValueKey('fade_${analysis.id}'),
                      delay: Duration(milliseconds: math.min(index, 8) * 50),
                      child: Dismissible(
                        key: ValueKey(analysis.id),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (_) => confirmDeleteAnalysis(context),
                        onDismissed: (_) {
                          context.read<HistoryProvider>().delete(analysis);
                          AppSnackbar.show(context, 'Análisis eliminado');
                        },
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          decoration: BoxDecoration(
                            color: AppColors.error,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            color: Colors.white,
                          ),
                        ),
                        child: AnalysisTile(
                          analysis: analysis,
                          onTap: () => _open(context, analysis),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool hasAnyAnalysis;

  const _EmptyState({required this.hasAnyAnalysis});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: FadeSlide(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: const BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.history_rounded,
                  size: 44,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                hasAnyAnalysis
                    ? 'No hay análisis en este filtro'
                    : 'Todavía no hay análisis',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                hasAnyAnalysis
                    ? 'Prueba con otro filtro.'
                    : 'Cada análisis que hagas se guardará aquí, '
                          'aunque no tengas internet.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textLight,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
