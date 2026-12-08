import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../../detection/models/detection_result.dart';
import '../models/saved_analysis.dart';

/// Guarda los análisis en una base de datos local (sin internet).
class AnalysisRepository {
  static const String _table = 'analisis';

  Database? _db;

  Future<Database> _database() async {
    final existing = _db;
    if (existing != null) return existing;

    final folder = await getDatabasesPath();
    final db = await openDatabase(
      p.join(folder, 'arroz_analisis.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_table (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id TEXT NOT NULL,
            disease TEXT NOT NULL,
            confidence REAL NOT NULL,
            probabilities TEXT NOT NULL,
            image_path TEXT NOT NULL,
            analyzed_at TEXT NOT NULL,
            notes TEXT NOT NULL DEFAULT ''
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_analisis_usuario ON $_table(user_id, analyzed_at)',
        );
      },
    );
    _db = db;
    return db;
  }

  Future<SavedAnalysis> insert(String userId, DetectionResult result) async {
    final db = await _database();
    final imagePath = await _storeImage(result.imagePath);

    final id = await db.insert(_table, {
      'user_id': userId,
      'disease': result.disease.name,
      'confidence': result.confidence,
      'probabilities': jsonEncode({
        for (final entry in result.probabilities.entries)
          entry.key.name: entry.value,
      }),
      'image_path': imagePath,
      'analyzed_at': result.analyzedAt.toIso8601String(),
      'notes': '',
    });

    return SavedAnalysis(
      id: id,
      userId: userId,
      disease: result.disease,
      confidence: result.confidence,
      probabilities: result.probabilities,
      imagePath: imagePath,
      analyzedAt: result.analyzedAt,
      notes: '',
    );
  }

  Future<List<SavedAnalysis>> listByUser(String userId) async {
    final db = await _database();
    final rows = await db.query(
      _table,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'analyzed_at DESC',
    );
    return rows.map(SavedAnalysis.fromMap).toList();
  }

  Future<void> updateNotes(int id, String notes) async {
    final db = await _database();
    await db.update(_table, {'notes': notes}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> delete(SavedAnalysis analysis) async {
    final db = await _database();
    await db.delete(_table, where: 'id = ?', whereArgs: [analysis.id]);

    final file = File(analysis.imagePath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  /// Copia la foto a la carpeta privada de la app, reducida.
  Future<String> _storeImage(String sourcePath) async {
    final docs = await getApplicationDocumentsDirectory();
    final folder = Directory(p.join(docs.path, 'analisis_imagenes'));
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }

    final target = p.join(
      folder.path,
      '${DateTime.now().microsecondsSinceEpoch}.jpg',
    );
    final bytes = await compute(_prepareStoredImage, sourcePath);
    await File(target).writeAsBytes(bytes);
    return target;
  }
}

/// Lee la foto, corrige su orientación y la reduce a 1280 px como máximo.
/// Debe ser una función de nivel superior para poder correr en otro hilo.
Uint8List _prepareStoredImage(String path) {
  final decoded = img.decodeImage(File(path).readAsBytesSync());
  if (decoded == null) {
    throw StateError('No se pudo leer la imagen.');
  }

  var image = img.bakeOrientation(decoded);
  if (image.width > 1280 || image.height > 1280) {
    image = image.width >= image.height
        ? img.copyResize(image, width: 1280)
        : img.copyResize(image, height: 1280);
  }
  return Uint8List.fromList(img.encodeJpg(image, quality: 88));
}
