import 'package:flutter/foundation.dart';

import '../../detection/models/detection_result.dart';
import '../../detection/models/disease_type.dart';
import '../data/analysis_repository.dart';
import '../models/saved_analysis.dart';

enum HistoryFilter {
  all,
  piricularia,
  helminthosporium,
  bacteriosis,
  healthy,
  inconclusive,
}

extension HistoryFilterX on HistoryFilter {
  String get label {
    switch (this) {
      case HistoryFilter.all:
        return 'Todos';
      case HistoryFilter.piricularia:
        return 'Piricularia';
      case HistoryFilter.helminthosporium:
        return 'Helminthosporium';
      case HistoryFilter.bacteriosis:
        return 'Bacteriosis';
      case HistoryFilter.healthy:
        return 'Sanas';
      case HistoryFilter.inconclusive:
        return 'No concluyentes';
    }
  }

  bool matches(SavedAnalysis analysis) {
    switch (this) {
      case HistoryFilter.all:
        return true;
      case HistoryFilter.inconclusive:
        return !analysis.isReliable;
      case HistoryFilter.piricularia:
        return analysis.isReliable &&
            analysis.disease == DiseaseType.piricularia;
      case HistoryFilter.helminthosporium:
        return analysis.isReliable &&
            analysis.disease == DiseaseType.helminthosporium;
      case HistoryFilter.bacteriosis:
        return analysis.isReliable &&
            analysis.disease == DiseaseType.bacteriosis;
      case HistoryFilter.healthy:
        return analysis.isReliable && analysis.disease == DiseaseType.healthy;
    }
  }
}

class HistoryProvider extends ChangeNotifier {
  final AnalysisRepository _repository;

  HistoryProvider(this._repository);

  String? _userId;
  List<SavedAnalysis> _items = [];
  HistoryFilter _filter = HistoryFilter.all;
  bool _isLoading = false;

  List<SavedAnalysis> get items => List.unmodifiable(_items);
  List<SavedAnalysis> get filteredItems =>
      _items.where(_filter.matches).toList();
  HistoryFilter get filter => _filter;
  bool get isLoading => _isLoading;
  SavedAnalysis? get latest => _items.isEmpty ? null : _items.first;

  int countFor(HistoryFilter filter) => _items.where(filter.matches).length;

  SavedAnalysis? byId(int id) {
    for (final analysis in _items) {
      if (analysis.id == id) return analysis;
    }
    return null;
  }

  /// Se llama cuando cambia el usuario que inició sesión.
  void setUser(String? userId) {
    if (userId == _userId) return;
    _userId = userId;
    _items = [];
    _filter = HistoryFilter.all;
    if (userId != null) {
      Future.microtask(load);
    }
  }

  void setFilter(HistoryFilter filter) {
    if (filter == _filter) return;
    _filter = filter;
    notifyListeners();
  }

  Future<void> load() async {
    final userId = _userId;
    if (userId == null) return;

    _isLoading = true;
    notifyListeners();
    try {
      final loaded = await _repository.listByUser(userId);
      if (userId == _userId) _items = loaded;
    } catch (_) {
      // Si falla la lectura, se deja la lista como está.
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<SavedAnalysis> saveResult(DetectionResult result) async {
    final userId = _userId;
    if (userId == null) {
      throw StateError('No hay una sesión iniciada.');
    }
    final saved = await _repository.insert(userId, result);
    _items = [saved, ..._items];
    notifyListeners();
    return saved;
  }

  Future<void> updateNotes(SavedAnalysis analysis, String notes) async {
    await _repository.updateNotes(analysis.id, notes);
    _items = [
      for (final item in _items)
        if (item.id == analysis.id) item.copyWith(notes: notes) else item,
    ];
    notifyListeners();
  }

  Future<void> delete(SavedAnalysis analysis) async {
    await _repository.delete(analysis);
    _items = _items.where((item) => item.id != analysis.id).toList();
    notifyListeners();
  }
}
