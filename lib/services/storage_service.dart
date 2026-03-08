import 'package:hive_flutter/hive_flutter.dart';

class StorageService {
  static const String journalBoxName = 'journal_entries';
  static const String sessionBoxName = 'session_state';

  static Future<void> initialize() async {
    await Hive.initFlutter();
    await Hive.openBox<Map>(journalBoxName);
    await Hive.openBox<Map>(sessionBoxName);
  }
}
