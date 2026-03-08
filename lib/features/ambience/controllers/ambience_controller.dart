import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/ambience_model.dart';
import '../../../data/repositories/ambience_repository.dart';

const List<String> availableTags = ['Focus', 'Calm', 'Sleep', 'Reset'];

class AmbienceState {
  const AmbienceState({
    this.isLoading = false,
    this.error,
    this.ambiences = const [],
    this.searchQuery = '',
    this.selectedTag,
  });

  final bool isLoading;
  final String? error;
  final List<AmbienceModel> ambiences;
  final String searchQuery;
  final String? selectedTag;

  List<AmbienceModel> get filteredAmbiences {
    return ambiences.where((ambience) {
      final query = searchQuery.trim().toLowerCase();
      final matchesQuery = query.isEmpty ||
          ambience.title.toLowerCase().contains(query) ||
          ambience.description.toLowerCase().contains(query);
      final matchesTag = selectedTag == null || ambience.tag == selectedTag;
      return matchesQuery && matchesTag;
    }).toList();
  }

  AmbienceState copyWith({
    bool? isLoading,
    String? error,
    List<AmbienceModel>? ambiences,
    String? searchQuery,
    String? selectedTag,
    bool clearTag = false,
    bool clearError = false,
  }) {
    return AmbienceState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
      ambiences: ambiences ?? this.ambiences,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedTag: clearTag ? null : selectedTag ?? this.selectedTag,
    );
  }
}

class AmbienceController extends StateNotifier<AmbienceState> {
  AmbienceController(this._repository) : super(const AmbienceState()) {
    loadAmbiences();
  }

  final AmbienceRepository _repository;

  Future<void> loadAmbiences() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final ambiences = await _repository.fetchAmbiences();
      state = state.copyWith(
        isLoading: false,
        ambiences: ambiences,
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        error: 'Unable to load ambiences right now.',
      );
    }
  }

  void setQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setTag(String? tag) {
    state = state.copyWith(selectedTag: tag, clearTag: tag == null);
  }

  void clearFilters() {
    state = state.copyWith(searchQuery: '', clearTag: true);
  }
}

final ambienceRepositoryProvider = Provider<AmbienceRepository>((ref) {
  return AmbienceRepository();
});

final ambienceControllerProvider =
    StateNotifierProvider<AmbienceController, AmbienceState>((ref) {
  return AmbienceController(ref.read(ambienceRepositoryProvider));
});
