import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/journal_entry.dart';
import '../../../data/repositories/journal_repository.dart';

class JournalState {
  const JournalState({
    this.entries = const [],
    this.isSaving = false,
  });

  final List<JournalEntry> entries;
  final bool isSaving;

  JournalState copyWith({
    List<JournalEntry>? entries,
    bool? isSaving,
  }) {
    return JournalState(
      entries: entries ?? this.entries,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}

class JournalController extends StateNotifier<JournalState> {
  JournalController(this._repository) : super(const JournalState()) {
    loadEntries();
  }

  final JournalRepository _repository;

  void loadEntries() {
    final entries = _repository.getAllEntries();
    state = state.copyWith(entries: entries);
  }

  Future<void> saveReflection({
    required String ambienceId,
    required String ambienceTitle,
    required String mood,
    required String text,
  }) async {
    state = state.copyWith(isSaving: true);
    final entry = JournalEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      ambienceId: ambienceId,
      ambienceTitle: ambienceTitle,
      mood: mood,
      text: text.trim(),
      createdAt: DateTime.now(),
    );

    await _repository.saveEntry(entry);
    loadEntries();
    state = state.copyWith(isSaving: false);
  }
}

final journalRepositoryProvider = Provider<JournalRepository>((ref) {
  return JournalRepository();
});

final journalControllerProvider =
    StateNotifierProvider<JournalController, JournalState>((ref) {
  return JournalController(ref.read(journalRepositoryProvider));
});
