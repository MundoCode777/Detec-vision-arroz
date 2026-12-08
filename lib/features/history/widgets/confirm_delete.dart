import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Pregunta si se quiere eliminar un análisis. Devuelve true si se confirma.
Future<bool> confirmDeleteAnalysis(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text('Eliminar análisis'),
      content: const Text(
        'Se borrarán la foto y el resultado de este análisis. '
        'No se puede deshacer.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text(
            'Eliminar',
            style: TextStyle(color: AppColors.error),
          ),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
