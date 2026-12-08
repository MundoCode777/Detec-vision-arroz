import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/fade_slide.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/section_card.dart';
import '../../detection/models/disease_type.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const List<_Tip> _photoTips = [
    _Tip(
      icon: Icons.wb_sunny_outlined,
      title: 'Buena luz',
      text:
          'Toma la foto con luz natural, de preferencia en la mañana o al '
          'final de la tarde. Evita el sol directo que deja brillos y las '
          'sombras fuertes.',
    ),
    _Tip(
      icon: Icons.center_focus_strong_outlined,
      title: 'Enfoque nítido',
      text:
          'Acércate a unos 15 a 30 cm de la hoja y toca la pantalla sobre '
          'la mancha para enfocar. Mantén el celular quieto al disparar.',
    ),
    _Tip(
      icon: Icons.crop_free_rounded,
      title: 'Fondo simple',
      text:
          'Que la hoja ocupe casi toda la foto. Si puedes, ponla sobre la '
          'palma de la mano o un fondo liso, sin otras hojas detrás.',
    ),
    _Tip(
      icon: Icons.eco_outlined,
      title: 'Una hoja, la zona afectada',
      text:
          'Fotografía una sola hoja y procura que se vean bien las manchas. '
          'Si hay varias zonas dañadas, haz un análisis por cada una.',
    ),
    _Tip(
      icon: Icons.water_drop_outlined,
      title: 'Hoja seca y limpia',
      text:
          'Las gotas de rocío o el barro pueden confundirse con manchas. '
          'Sacude o seca la hoja con cuidado antes de la foto.',
    ),
  ];

  static const List<DiseaseType> _diseases = [
    DiseaseType.piricularia,
    DiseaseType.helminthosporium,
    DiseaseType.bacteriosis,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          children: [
            const FadeSlide(
              child: PageHeader(
                title: 'Ayuda',
                subtitle: 'Consejos para obtener mejores resultados',
              ),
            ),
            const SizedBox(height: 24),
            const FadeSlide(
              delay: Duration(milliseconds: 80),
              child: _SectionTitle(
                icon: Icons.photo_camera_outlined,
                text: 'Cómo tomar buenas fotos',
              ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < _photoTips.length; i++)
              FadeSlide(
                delay: Duration(milliseconds: 120 + i * 50),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _TipCard(tip: _photoTips[i]),
                ),
              ),
            const SizedBox(height: 18),
            const FadeSlide(
              delay: Duration(milliseconds: 380),
              child: _SectionTitle(
                icon: Icons.menu_book_outlined,
                text: 'Glosario de enfermedades',
              ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < _diseases.length; i++)
              FadeSlide(
                delay: Duration(milliseconds: 420 + i * 60),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _DiseaseCard(disease: _diseases[i]),
                ),
              ),
            const SizedBox(height: 18),
            FadeSlide(
              delay: const Duration(milliseconds: 620),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.accent.withValues(alpha: 0.5),
                  ),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded, color: AppColors.textDark),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Importante',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            '${AppStrings.appName} es una herramienta de '
                            'apoyo y puede equivocarse. No reemplaza la '
                            'revisión de un técnico agrícola. Antes de '
                            'aplicar cualquier producto, confirma el '
                            'diagnóstico con un profesional.',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textDark,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tip {
  final IconData icon;
  final String title;
  final String text;

  const _Tip({required this.icon, required this.title, required this.text});
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String text;

  const _SectionTitle({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
      ],
    );
  }
}

class _TipCard extends StatelessWidget {
  final _Tip tip;

  const _TipCard({required this.tip});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(tip.icon, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tip.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tip.text,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textLight,
                    height: 1.4,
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

class _DiseaseCard extends StatelessWidget {
  final DiseaseType disease;

  const _DiseaseCard({required this.disease});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: disease.color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  disease.label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ),
            ],
          ),
          if (disease.scientificName != null) ...[
            const SizedBox(height: 2),
            Padding(
              padding: const EdgeInsets.only(left: 22),
              child: Text(
                disease.scientificName!,
                style: const TextStyle(
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                  color: AppColors.textLight,
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            disease.summary,
            style: const TextStyle(
              fontSize: 13.5,
              color: AppColors.textDark,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
