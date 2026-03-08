import 'package:hive/hive.dart';

import '../../data/models/journal_entry.dart';
import '../../services/storage_service.dart';

class JournalRepository {
  Box<Map> get _box => Hive.box<Map>(StorageService.journalBoxName);

  Future<void> saveEntry(JournalEntry entry) async {
    await _box.put(entry.id, entry.toMap());
  }

  List<JournalEntry> getAllEntries() {
    final entries = _box.values.map(JournalEntry.fromMap).toList();
    entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return entries;
  }
}
