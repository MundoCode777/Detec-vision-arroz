import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/fade_slide.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/section_card.dart';
import '../../detection/models/disease_type.dart';
import '../../history/models/saved_analysis.dart';
import '../../history/providers/history_provider.dart';
import 'result_screen.dart';

class LastResultScreen extends StatelessWidget {
  final VoidCallback onStartAnalysis;

  const LastResultScreen({super.key, required this.onStartAnalysis});

  void _openDetail(BuildContext context, SavedAnalysis analysis) {
    Navigator.pushNamed(
      context,
      AppRoutes.result,
      arguments: ResultScreenArgs(analysisId: analysis.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final history = context.watch<HistoryProvider>();
    final latest = history.latest;

    if (latest == null) {
      return _EmptyResults(onStart: onStartAnalysis);
    }

    final recent = history.items.take(10).toList();
    final withSymptoms = recent
        .where((a) => a.isReliable && !a.disease.isHealthy)
        .length;
    final healthy = recent
        .where((a) => a.isReliable && a.disease.isHealthy)
        .length;

    final reliable = latest.isReliable;
    final color = reliable ? latest.disease.color : AppColors.textLight;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FadeSlide(
            child: Text(
              'Último resultado',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const SizedBox(height: 6),
          FadeSlide(
            delay: const Duration(milliseconds: 80),
            child: Text(
              'Escaneado ${Formatters.friendly(latest.analyzedAt).toLowerCase()}',
              style: const TextStyle(fontSize: 15, color: AppColors.textLight),
            ),
          ),
          const SizedBox(height: 20),

          // Última imagen escaneada
          FadeSlide(
            delay: const Duration(milliseconds: 140),
            child: GestureDetector(
              onTap: () => _openDetail(context, latest),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: SizedBox(
                  height: 260,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.file(
                        File(latest.imagePath),
                        fit: BoxFit.cover,
                        cacheWidth: 1000,
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Color(0xCC000000)],
                            stops: [0.45, 1],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 20,
                        right: 20,
                        bottom: 18,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                reliable
                                    ? (latest.disease.isHealthy
                                          ? 'Sin enfermedad'
                                          : 'Enfermedad detectada')
                                    : 'Poco confiable',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              reliable
                                  ? latest.disease.label
                                  : 'Resultado no concluyente',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${latest.confidencePercent} % de confianza',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Estado del cultivo
          FadeSlide(
            delay: const Duration(milliseconds: 220),
            child: SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Estado del cultivo',
                    style: TextStyle(fontSize: 14, color: AppColors.textLight),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    reliable
                        ? latest.disease.cropStatus
                        : 'No se pudo determinar',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () => _openDetail(context, latest),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: Text(
                      reliable ? 'Ver detalle y tratamiento' : 'Ver detalle',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Resumen reciente
          FadeSlide(
            delay: const Duration(milliseconds: 300),
            child: SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Últimos ${recent.length} análisis',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textLight,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _Stat(
                        value: recent.length,
                        label: 'Analizados',
                        color: AppColors.textDark,
                      ),
                      _Stat(
                        value: withSymptoms,
                        label: 'Con síntomas',
                        color: const Color(0xFFE67E22),
                      ),
                      _Stat(
                        value: healthy,
                        label: 'Sanas',
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final int value;
  final String label;
  final Color color;

  const _Stat({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value.toDouble()),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => Text(
              v.round().toString(),
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.textLight),
          ),
        ],
      ),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  final VoidCallback onStart;

  const _EmptyResults({required this.onStart});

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
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.document_scanner_outlined,
                  size: 48,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Aún no hay resultados',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Analiza una hoja y su diagnóstico aparecerá aquí.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textLight,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: 240,
                child: PrimaryButton(
                  label: 'Analizar una hoja',
                  onPressed: onStart,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
