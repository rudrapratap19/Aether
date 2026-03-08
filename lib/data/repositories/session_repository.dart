import 'package:hive/hive.dart';

import '../../services/storage_service.dart';

class SessionRepository {
  static const String _activeSessionKey = 'active_session';

  Box<Map> get _box => Hive.box<Map>(StorageService.sessionBoxName);

  Future<void> saveActiveSession(Map<String, dynamic> state) async {
    await _box.put(_activeSessionKey, state);
  }

  Map<String, dynamic>? loadActiveSession() {
    final data = _box.get(_activeSessionKey);
    if (data == null) return null;
    return Map<String, dynamic>.from(data);
  }

  Future<void> clearActiveSession() async {
    await _box.delete(_activeSessionKey);
  }
}
