import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/ambience_model.dart';

class AmbienceRepository {
  static const String _assetPath = 'assets/data/ambiences.json';

  Future<List<AmbienceModel>> fetchAmbiences() async {
    final raw = await rootBundle.loadString(_assetPath);
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => AmbienceModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
