import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_constants.dart';
import '../services/preferences_service.dart';
import 'core_providers.dart';

/// The most artifacts that can be compared at once.
const int maxCompareArtifacts = 4;

/// What happened when an artifact was offered to the comparison.
enum CompareAddResult {
  added,

  /// It was already selected (nothing changed).
  alreadySelected,

  /// The selection already holds [maxCompareArtifacts] (nothing changed).
  full,

  /// Not a permanent artifact ID (nothing changed).
  invalid,
}

/// Artifacts selected for comparison: permanent IDs in selection order, at
/// most [maxCompareArtifacts], persisted in this browser
/// ([PreferenceKeys.compareArtifactIds]). Hand-edited storage is cleaned on
/// load (invalid IDs and duplicates dropped, extra IDs cut).
class CompareSelectionNotifier extends Notifier<List<String>> {
  @override
  List<String> build() {
    final List<String> saved =
        ref.read(preferencesServiceProvider).getStringList(PreferenceKeys.compareArtifactIds) ?? const [];
    return List.unmodifiable(sanitize(saved));
  }

  /// Valid permanent IDs of [ids], without duplicates, in order, at most
  /// [maxCompareArtifacts].
  static List<String> sanitize(Iterable<String> ids) {
    final List<String> result = [];
    for (final String raw in ids) {
      final String id = raw.trim();
      if (!AppConstants.isValidArtifactId(id) || result.contains(id)) continue;
      result.add(id);
      if (result.length == maxCompareArtifacts) break;
    }
    return result;
  }

  bool contains(String id) => state.contains(id);

  bool get isFull => state.length >= maxCompareArtifacts;

  CompareAddResult add(String id) {
    if (!AppConstants.isValidArtifactId(id)) return CompareAddResult.invalid;
    if (state.contains(id)) return CompareAddResult.alreadySelected;
    if (isFull) return CompareAddResult.full;
    _save([...state, id]);
    return CompareAddResult.added;
  }

  void remove(String id) {
    if (!state.contains(id)) return;
    _save([
      for (final String s in state)
        if (s != id) s,
    ]);
  }

  /// Adds or removes [id]; returns the add result, or null when it was removed.
  CompareAddResult? toggle(String id) {
    if (contains(id)) {
      remove(id);
      return null;
    }
    return add(id);
  }

  /// Replaces the whole selection (e.g. from a shared `/compare?ids=` link).
  void setAll(Iterable<String> ids) {
    final List<String> clean = sanitize(ids);
    if (_sameOrder(clean, state)) return;
    _save(clean);
  }

  /// Moves the artifact at [from] to [to] (indices in the current order).
  void reorder(int from, int to) {
    if (from < 0 || from >= state.length || to < 0 || to >= state.length || from == to) return;
    final List<String> next = [...state];
    final String id = next.removeAt(from);
    next.insert(to, id);
    _save(next);
  }

  void clear() {
    if (state.isEmpty) return;
    _save(const []);
  }

  static bool _sameOrder(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _save(List<String> ids) {
    state = List.unmodifiable(ids);
    ref.read(preferencesServiceProvider).setStringList(PreferenceKeys.compareArtifactIds, ids);
  }
}

final compareSelectionProvider = NotifierProvider<CompareSelectionNotifier, List<String>>(CompareSelectionNotifier.new);

/// Whether one artifact is selected for comparison (rebuilds only when that changes).
final isComparedProvider = Provider.family<bool, String>((ref, id) => ref.watch(compareSelectionProvider).contains(id));
