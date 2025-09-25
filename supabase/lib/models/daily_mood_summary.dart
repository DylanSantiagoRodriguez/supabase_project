class DailyMoodSummary {
  final String day; // Fecha en formato YYYY-MM-DD (desde la vista)
  final double averageMood; // average_mood desde la vista
  final int totalEntries; // total_entries desde la vista
  final List<String> notes; // Notas del día (se obtienen por separado)

  DailyMoodSummary({
    required this.day,
    required this.averageMood,
    required this.totalEntries,
    required this.notes,
  });

  // Convertir de Map (desde la vista daily_mood_summary) a DailyMoodSummary
  factory DailyMoodSummary.fromMap(Map<String, dynamic> map) {
    return DailyMoodSummary(
      day: map['day'],
      averageMood: (map['average_mood'] ?? 0.0).toDouble(),
      totalEntries: map['total_entries'] ?? 0,
      notes: List<String>.from(map['notes'] ?? []),
    );
  }

  // Convertir a Map
  Map<String, dynamic> toMap() {
    return {
      'day': day,
      'average_mood': averageMood,
      'total_entries': totalEntries,
      'notes': notes,
    };
  }

  // Obtener emoji basado en el promedio de humor
  String get moodEmoji {
    if (averageMood >= 4.5) return '😄';
    if (averageMood >= 3.5) return '😊';
    if (averageMood >= 2.5) return '😐';
    if (averageMood >= 1.5) return '😔';
    return '😢';
  }

  // Obtener descripción del humor
  String get moodDescription {
    if (averageMood >= 4.5) return 'Excelente';
    if (averageMood >= 3.5) return 'Bueno';
    if (averageMood >= 2.5) return 'Regular';
    if (averageMood >= 1.5) return 'Mal';
    return 'Muy mal';
  }

  // Alias para compatibilidad con el código existente
  String get date => day;

  @override
  String toString() {
    return 'DailyMoodSummary(day: $day, averageMood: $averageMood, totalEntries: $totalEntries)';
  }
}
