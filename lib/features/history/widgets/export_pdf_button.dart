import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../auth/providers/auth_provider.dart';
import '../data/history_pdf_exporter.dart';
import '../providers/history_provider.dart';

enum _ExportAction { share, save }

/// Botón que exporta a PDF los análisis del filtro actual.
class ExportPdfButton extends StatefulWidget {
  const ExportPdfButton({super.key});

  @override
  State<ExportPdfButton> createState() => _ExportPdfButtonState();
}

class _ExportPdfButtonState extends State<ExportPdfButton> {
  bool _working = false;

  Future<void> _export() async {
    final history = context.read<HistoryProvider>();
    final user = context.read<AuthProvider>().user;
    final analyses = history.filteredItems;
    if (analyses.isEmpty) return;

    final action = await showModalBottomSheet<_ExportAction>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _ExportSheet(
        count: analyses.length,
        filterLabel: history.filter.label,
      ),
    );
    if (action == null || !mounted) return;

    setState(() => _working = true);
    try {
      final now = DateTime.now();
      final bytes = await HistoryPdfExporter.build(
        analyses: analyses,
        filterLabel: history.filter.label,
        userName: (user?.name.isNotEmpty ?? false) ? user!.name : 'Usuario',
        userEmail: user?.email ?? '',
        now: now,
      );
      final name = HistoryPdfExporter.fileName(now);

      switch (action) {
        case _ExportAction.share:
          await Printing.sharePdf(bytes: bytes, filename: name);
        case _ExportAction.save:
          await Printing.layoutPdf(name: name, onLayout: (_) async => bytes);
      }
    } catch (_) {
      if (mounted) {
        AppSnackbar.show(
          context,
          'No se pudo crear el PDF. Intenta de nuevo.',
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasItems = context.select<HistoryProvider, bool>(
      (h) => h.filteredItems.isNotEmpty,
    );

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: _working
          ? const Padding(
              key: ValueKey('working'),
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            )
          : IconButton(
              key: const ValueKey('button'),
              tooltip: 'Exportar a PDF',
              onPressed: hasItems ? _export : null,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.primaryLight,
                foregroundColor: AppColors.primaryDark,
                disabledBackgroundColor: AppColors.fieldFill,
              ),
              icon: const Icon(Icons.picture_as_pdf_outlined),
            ),
    );
  }
}

class _ExportSheet extends StatelessWidget {
  final int count;
  final String filterLabel;

  const _ExportSheet({required this.count, required this.filterLabel});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.fieldFill,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Exportar a PDF',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              count == 1
                  ? 'Se incluirá 1 análisis (filtro: $filterLabel).'
                  : 'Se incluirán $count análisis (filtro: $filterLabel).',
              style: const TextStyle(fontSize: 14, color: AppColors.textLight),
            ),
            const SizedBox(height: 16),
            _ActionTile(
              icon: Icons.share_rounded,
              title: 'Compartir',
              subtitle: 'WhatsApp, correo, Drive y otras apps',
              onTap: () => Navigator.pop(context, _ExportAction.share),
            ),
            const SizedBox(height: 10),
            _ActionTile(
              icon: Icons.save_alt_rounded,
              title: 'Guardar o imprimir',
              subtitle:
                  'Elige "Guardar como PDF" para guardarlo en el teléfono',
              onTap: () => Navigator.pop(context, _ExportAction.save),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.fieldFill,
      borderRadius: BorderRadius.circular(16),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Icon(icon, color: AppColors.primary),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.textDark,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: AppColors.textLight),
        ),
      ),
    );
  }
}
