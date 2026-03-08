class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.ambienceId,
    required this.ambienceTitle,
    required this.mood,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String ambienceId;
  final String ambienceTitle;
  final String mood;
  final String text;
  final DateTime createdAt;

  String get preview {
    final lines = text.trim().split('\n').where((line) => line.trim().isNotEmpty);
    if (lines.isEmpty) return '';
    final first = lines.first.trim();
    return first.length > 80 ? '${first.substring(0, 80)}...' : first;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ambienceId': ambienceId,
      'ambienceTitle': ambienceTitle,
      'mood': mood,
      'text': text,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory JournalEntry.fromMap(Map<dynamic, dynamic> map) {
    return JournalEntry(
      id: map['id'] as String,
      ambienceId: map['ambienceId'] as String,
      ambienceTitle: map['ambienceTitle'] as String,
      mood: map['mood'] as String,
      text: map['text'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
