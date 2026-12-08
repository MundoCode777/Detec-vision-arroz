import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/fade_slide.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/section_card.dart';
import '../../detection/models/detection_result.dart';
import '../../detection/models/disease_type.dart';
import '../../history/models/saved_analysis.dart';
import '../../history/providers/history_provider.dart';
import '../../history/widgets/confirm_delete.dart';
import '../widgets/treatment_section.dart';

/// Argumentos para abrir el detalle de un análisis guardado.
class ResultScreenArgs {
  final int analysisId;

  /// true cuando se llega justo después de analizar una foto.
  final bool fromNewAnalysis;

  const ResultScreenArgs({
    required this.analysisId,
    this.fromNewAnalysis = false,
  });
}

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  SavedAnalysis? _last;

  Future<void> _delete(SavedAnalysis analysis) async {
    final history = context.read<HistoryProvider>();
    final confirmed = await confirmDeleteAnalysis(context);
    if (!confirmed || !mounted) return;

    Navigator.pop(context);
    await history.delete(analysis);
  }

  Future<void> _editNotes(SavedAnalysis analysis) async {
    final history = context.read<HistoryProvider>();
    final text = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _NotesSheet(initialText: analysis.notes),
    );
    if (text == null) return;
    await history.updateNotes(analysis, text);
  }

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as ResultScreenArgs?;
    final history = context.watch<HistoryProvider>();

    final analysis =
        (args == null ? null : history.byId(args.analysisId)) ?? _last;
    _last = analysis;

    if (analysis == null || args == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Resultado')),
        body: const Center(child: Text('No se encontró el análisis')),
      );
    }

    final reliable = analysis.isReliable;
    final color = reliable ? analysis.disease.color : AppColors.textLight;
    final minPercent = (DetectionResult.minConfidence * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resultado'),
        actions: [
          IconButton(
            tooltip: 'Eliminar análisis',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _delete(analysis),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Imagen analizada
              FadeSlide(
                child: Hero(
                  tag: 'analysis_${analysis.id}',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.file(
                      File(analysis.imagePath),
                      width: double.infinity,
                      height: 240,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Enfermedad detectada
              FadeSlide(
                delay: const Duration(milliseconds: 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            reliable
                                ? analysis.disease.icon
                                : Icons.help_outline_rounded,
                            size: 18,
                            color: color,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            reliable
                                ? (analysis.disease.isHealthy
                                      ? 'Sin enfermedad'
                                      : 'Enfermedad detectada')
                                : 'Poco confiable',
                            style: TextStyle(
                              color: color,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      reliable
                          ? analysis.disease.label
                          : 'Resultado no concluyente',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                        letterSpacing: -0.5,
                      ),
                    ),
                    if (reliable && analysis.disease.scientificName != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          analysis.disease.scientificName!,
                          style: const TextStyle(
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                            color: AppColors.textLight,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Nivel de confianza
              FadeSlide(
                delay: const Duration(milliseconds: 180),
                child: SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Nivel de confianza',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textLight,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: analysis.confidence),
                        duration: const Duration(milliseconds: 1000),
                        curve: Curves.easeOutCubic,
                        builder: (_, value, _) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${(value * 100).round()} %',
                              style: TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.w700,
                                color: color,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: value,
                                minHeight: 10,
                                color: color,
                                backgroundColor: AppColors.fieldFill,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Estado del cultivo y resumen
              FadeSlide(
                delay: const Duration(milliseconds: 260),
                child: SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Estado del cultivo',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textLight,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        reliable
                            ? analysis.disease.cropStatus
                            : 'No se pudo determinar',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        reliable
                            ? analysis.disease.summary
                            : 'La confianza (${analysis.confidencePercent} %) '
                                  'está por debajo del mínimo ($minPercent %). '
                                  'Toma otra foto con buena luz y la hoja bien '
                                  'enfocada.',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textDark,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Tratamiento y recomendaciones
              if (reliable) ...[
                const SizedBox(height: 24),
                FadeSlide(
                  delay: const Duration(milliseconds: 340),
                  child: TreatmentSection(disease: analysis.disease),
                ),
              ],
              const SizedBox(height: 24),

              // Probabilidades por clase
              FadeSlide(
                delay: const Duration(milliseconds: 420),
                child: SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Probabilidad por clase',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textLight,
                        ),
                      ),
                      const SizedBox(height: 14),
                      for (final entry in analysis.sortedProbabilities)
                        _ProbabilityRow(disease: entry.key, value: entry.value),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Observaciones
              FadeSlide(
                delay: const Duration(milliseconds: 500),
                child: SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Observaciones',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.textLight,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => _editNotes(analysis),
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            label: Text(
                              analysis.notes.isEmpty ? 'Añadir' : 'Editar',
                            ),
                          ),
                        ],
                      ),
                      Text(
                        analysis.notes.isEmpty
                            ? 'Sin observaciones. Anota el lote, la zona o lo '
                                  'que hiciste.'
                            : analysis.notes,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.4,
                          color: analysis.notes.isEmpty
                              ? AppColors.textLight
                              : AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Fecha y hora
              FadeSlide(
                delay: const Duration(milliseconds: 560),
                child: Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 18,
                      color: AppColors.textLight,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      Formatters.dateTime(analysis.analyzedAt),
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textLight,
                      ),
                    ),
                  ],
                ),
              ),

              if (args.fromNewAnalysis) ...[
                const SizedBox(height: 24),
                FadeSlide(
                  delay: const Duration(milliseconds: 620),
                  child: PrimaryButton(
                    label: 'Nuevo análisis',
                    onPressed: () =>
                        Navigator.popUntil(context, (route) => route.isFirst),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ProbabilityRow extends StatelessWidget {
  final DiseaseType disease;
  final double value;

  const _ProbabilityRow({required this.disease, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(
            width: 130,
            child: Text(
              disease.label,
              style: const TextStyle(fontSize: 13, color: AppColors.textDark),
            ),
          ),
          Expanded(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value),
              duration: const Duration(milliseconds: 1000),
              curve: Curves.easeOutCubic,
              builder: (_, v, _) => ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: v,
                  minHeight: 8,
                  color: disease.color,
                  backgroundColor: AppColors.fieldFill,
                ),
              ),
            ),
          ),
          SizedBox(
            width: 48,
            child: Text(
              '${(value * 100).round()} %',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotesSheet extends StatefulWidget {
  final String initialText;

  const _NotesSheet({required this.initialText});

  @override
  State<_NotesSheet> createState() => _NotesSheetState();
}

class _NotesSheetState extends State<_NotesSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialText,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Observaciones',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            minLines: 3,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'Ej.: lote 3, zona norte; se avisó al técnico',
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Guardar',
            onPressed: () => Navigator.pop(context, _controller.text.trim()),
          ),
        ],
      ),
    );
  }
}
