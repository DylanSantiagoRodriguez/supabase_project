class MoodEntry {
  final int? id; // BIGINT IDENTITY
  final int moodLevel; // 1-5 escala
  final String? note;
  final DateTime createdAt; // created_at TIMESTAMPTZ

  MoodEntry({
    this.id,
    required this.moodLevel,
    this.note,
    required this.createdAt,
  });

  // Convertir de Map (desde Supabase) a MoodEntry
  factory MoodEntry.fromMap(Map<String, dynamic> map) {
    return MoodEntry(
      id: map['id'],
      moodLevel: map['mood_level'] ?? 0,
      note: map['note'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  // Convertir de MoodEntry a Map (para Supabase)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'mood_level': moodLevel,
      'note': note,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Crear una copia con nuevos valores
  MoodEntry copyWith({
    int? id,
    int? moodLevel,
    String? note,
    DateTime? createdAt,
  }) {
    return MoodEntry(
      id: id ?? this.id,
      moodLevel: moodLevel ?? this.moodLevel,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Obtener la fecha en formato YYYY-MM-DD
  String get date {
    return '${createdAt.year}-${createdAt.month.toString().padLeft(2, '0')}-${createdAt.day.toString().padLeft(2, '0')}';
  }

  @override
  String toString() {
    return 'MoodEntry(id: $id, moodLevel: $moodLevel, note: $note, createdAt: $createdAt)';
  }
}
