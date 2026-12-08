import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../detection/models/disease_type.dart';
import '../data/disease_info.dart';

/// Tratamiento y recomendaciones, en tarjetas desplegables.
class TreatmentSection extends StatelessWidget {
  final DiseaseType disease;

  const TreatmentSection({super.key, required this.disease});

  @override
  Widget build(BuildContext context) {
    final guide = DiseaseGuides.of(disease);
    final color = disease.color;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          disease.isHealthy
              ? 'Recomendaciones'
              : 'Tratamiento y recomendaciones',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 12),
        _ExpandableCard(
          title: disease.isHealthy ? 'Qué hacer' : 'Qué hacer ahora',
          icon: disease.isHealthy
              ? Icons.visibility_outlined
              : Icons.healing_rounded,
          color: color,
          items: guide.actions,
          numbered: true,
          initiallyExpanded: true,
        ),
        const SizedBox(height: 10),
        _ExpandableCard(
          title: 'Cómo prevenirlo',
          icon: Icons.shield_outlined,
          color: color,
          items: guide.prevention,
        ),
        const SizedBox(height: 10),
        _ExpandableCard(
          title: 'Cuándo consultar a un técnico',
          icon: Icons.support_agent_rounded,
          color: color,
          items: guide.whenToConsult,
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 18,
                color: Color(0xFF8A6100),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  DiseaseGuides.disclaimer,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF6B4A00),
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ExpandableCard extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color color;
  final List<String> items;
  final bool numbered;
  final bool initiallyExpanded;

  const _ExpandableCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.items,
    this.numbered = false,
    this.initiallyExpanded = false,
  });

  @override
  State<_ExpandableCard> createState() => _ExpandableCardState();
}

class _ExpandableCardState extends State<_ExpandableCard> {
  late bool _open = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            InkWell(
              onTap: () => setState(() => _open = !_open),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: widget.color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(widget.icon, size: 20, color: widget.color),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    AnimatedRotation(
                      turns: _open ? 0.5 : 0,
                      duration: const Duration(milliseconds: 250),
                      child: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppColors.textLight,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: _open
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var i = 0; i < widget.items.length; i++)
                            Padding(
                              padding: EdgeInsets.only(top: i == 0 ? 0 : 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (widget.numbered)
                                    Container(
                                      width: 22,
                                      height: 22,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: widget.color.withValues(
                                          alpha: 0.12,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        '${i + 1}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: widget.color,
                                        ),
                                      ),
                                    )
                                  else
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        top: 8,
                                        left: 8,
                                        right: 8,
                                      ),
                                      child: Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: widget.color,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      widget.items[i],
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: AppColors.textDark,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    )
                  : const SizedBox(width: double.infinity, height: 0),
            ),
          ],
        ),
      ),
    );
  }
}
