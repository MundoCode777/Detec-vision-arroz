import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../../detection/models/disease_type.dart';
import '../models/saved_analysis.dart';

/// Crea un PDF con los análisis del historial. Funciona sin internet.
class HistoryPdfExporter {
  HistoryPdfExporter._();

  static const PdfColor _green = PdfColor.fromInt(0xFF1F6F43);
  static const PdfColor _greenLight = PdfColor.fromInt(0xFFDCEFE3);
  static const PdfColor _textLight = PdfColor.fromInt(0xFF7A8A80);
  static const PdfColor _border = PdfColor.fromInt(0xFFE3E8E1);

  /// Nombre sugerido del archivo, por ejemplo
  /// arrozvision_historial_2026-12-07.pdf
  static String fileName(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return 'arrozvision_historial_${date.year}-$m-$d.pdf';
  }

  static Future<Uint8List> build({
    required List<SavedAnalysis> analyses,
    required String filterLabel,
    required String userName,
    required String userEmail,
    DateTime? now,
  }) async {
    final exportedAt = now ?? DateTime.now();

    // Las miniaturas se preparan en otro hilo para no trabar la pantalla.
    final thumbnails = await compute(
      _makeThumbnails,
      analyses.map((a) => a.imagePath).toList(),
    );

    final doc = pw.Document(
      title: 'Historial de análisis - ${AppStrings.appName}',
      author: _safe(userName),
      creator: AppStrings.appName,
    );

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(32, 32, 32, 40),
        header: (context) => context.pageNumber == 1
            ? _header(
                exportedAt: exportedAt,
                filterLabel: filterLabel,
                userName: userName,
                userEmail: userEmail,
                total: analyses.length,
              )
            : pw.SizedBox(),
        footer: _footer,
        build: (context) => [
          _table(analyses, thumbnails),
          pw.SizedBox(height: 16),
          pw.Text(
            _safe(
              'Nota: ${AppStrings.appName} es una herramienta de apoyo. '
              'Confirma cada diagnóstico con un técnico agrícola antes de '
              'aplicar cualquier tratamiento.',
            ),
            style: const pw.TextStyle(fontSize: 9, color: _textLight),
          ),
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _header({
    required DateTime exportedAt,
    required String filterLabel,
    required String userName,
    required String userEmail,
    required int total,
  }) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 18),
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: _greenLight,
        borderRadius: pw.BorderRadius.circular(12),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            _safe('${AppStrings.appName} - Historial de análisis'),
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
              color: _green,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            _safe(AppStrings.fincaName),
            style: const pw.TextStyle(fontSize: 11, color: _textLight),
          ),
          pw.SizedBox(height: 10),
          _info('Usuario', '$userName ($userEmail)'),
          _info('Exportado', Formatters.dateTime(exportedAt)),
          _info('Filtro', filterLabel),
          _info('Total de análisis', '$total'),
        ],
      ),
    );
  }

  static pw.Widget _info(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 2),
      child: pw.RichText(
        text: pw.TextSpan(
          style: const pw.TextStyle(fontSize: 10),
          children: [
            pw.TextSpan(
              text: _safe('$label: '),
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.TextSpan(text: _safe(value)),
          ],
        ),
      ),
    );
  }

  static pw.Widget _table(
    List<SavedAnalysis> analyses,
    List<Uint8List?> thumbnails,
  ) {
    const headerStyle = pw.TextStyle(fontSize: 10, color: PdfColors.white);
    const cellStyle = pw.TextStyle(fontSize: 9);
    const padding = pw.EdgeInsets.all(6);

    pw.Widget headerCell(String text) => pw.Padding(
      padding: padding,
      child: pw.Text(_safe(text), style: headerStyle),
    );

    pw.Widget cell(String text, {PdfColor? color}) => pw.Padding(
      padding: padding,
      child: pw.Text(
        _safe(text),
        style: color == null ? cellStyle : cellStyle.copyWith(color: color),
      ),
    );

    return pw.Table(
      border: pw.TableBorder.all(color: _border, width: 0.6),
      columnWidths: const {
        0: pw.FixedColumnWidth(62),
        1: pw.FixedColumnWidth(78),
        2: pw.FlexColumnWidth(2),
        3: pw.FixedColumnWidth(58),
        4: pw.FlexColumnWidth(3),
      },
      defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
      children: [
        pw.TableRow(
          repeat: true,
          decoration: const pw.BoxDecoration(color: _green),
          children: [
            headerCell('Foto'),
            headerCell('Fecha'),
            headerCell('Diagnóstico'),
            headerCell('Confianza'),
            headerCell('Observaciones'),
          ],
        ),
        for (var i = 0; i < analyses.length; i++)
          pw.TableRow(
            children: [
              pw.Padding(
                padding: const pw.EdgeInsets.all(4),
                child: thumbnails[i] == null
                    ? pw.SizedBox(
                        width: 54,
                        height: 54,
                        child: pw.Center(child: pw.Text('-', style: cellStyle)),
                      )
                    : pw.Image(
                        pw.MemoryImage(thumbnails[i]!),
                        width: 54,
                        height: 54,
                        fit: pw.BoxFit.cover,
                      ),
              ),
              cell(Formatters.dateTime(analyses[i].analyzedAt)),
              cell(
                _diagnosis(analyses[i]),
                color: analyses[i].isReliable ? null : _textLight,
              ),
              cell('${analyses[i].confidencePercent} %'),
              cell(analyses[i].notes.trim().isEmpty ? '-' : analyses[i].notes),
            ],
          ),
      ],
    );
  }

  static String _diagnosis(SavedAnalysis analysis) {
    if (!analysis.isReliable) {
      return 'No concluyente (posible ${analysis.disease.label})';
    }
    return analysis.disease.label;
  }

  static pw.Widget _footer(pw.Context context) {
    return pw.Container(
      alignment: pw.Alignment.centerRight,
      margin: const pw.EdgeInsets.only(top: 10),
      child: pw.Text(
        _safe(
          '${AppStrings.appName} · Página ${context.pageNumber} de '
          '${context.pagesCount}',
        ),
        style: const pw.TextStyle(fontSize: 9, color: _textLight),
      ),
    );
  }

  /// Las fuentes integradas del PDF solo tienen caracteres latinos
  /// (incluidas tildes y ñ). Lo demás, como emojis, se reemplaza.
  static String _safe(String text) {
    return String.fromCharCodes(
      text.runes.map((r) => r == 0x0A || (r >= 0x20 && r <= 0xFF) ? r : 0x3F),
    );
  }
}

/// Lee cada foto y la reduce a una miniatura JPG pequeña.
/// Si una foto ya no existe, devuelve null en su lugar.
List<Uint8List?> _makeThumbnails(List<String> paths) {
  return [
    for (final path in paths)
      () {
        try {
          final file = File(path);
          if (!file.existsSync()) return null;
          final decoded = img.decodeImage(file.readAsBytesSync());
          if (decoded == null) return null;
          final square = img.copyResizeCropSquare(decoded, size: 160);
          return Uint8List.fromList(img.encodeJpg(square, quality: 75));
        } catch (_) {
          return null;
        }
      }(),
  ];
}
