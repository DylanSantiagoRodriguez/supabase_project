import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/mood_entry.dart';
import '../models/daily_mood_summary.dart';

class SupabaseService {
  static final SupabaseClient _client = Supabase.instance.client;
  
  // Tabla de registros de humor
  static const String _moodEntriesTable = 'mood_entries';

  // Insertar un nuevo registro de humor
  static Future<MoodEntry> insertMoodEntry(MoodEntry entry) async {
    try {
      // No incluir el ID en el insert, se genera automáticamente
      final dataToInsert = {
        'mood_level': entry.moodLevel,
        'note': entry.note,
        'created_at': entry.createdAt.toIso8601String(),
      };
      
      final response = await _client
          .from(_moodEntriesTable)
          .insert(dataToInsert)
          .select()
          .single();
      
      return MoodEntry.fromMap(response);
    } catch (e) {
      throw Exception('Error al insertar registro de humor: $e');
    }
  }

  // Obtener todos los registros de humor
  static Future<List<MoodEntry>> getMoodEntries() async {
    try {
      final response = await _client
          .from(_moodEntriesTable)
          .select()
          .order('created_at', ascending: false);
      
      final entries = response.map<MoodEntry>((data) => MoodEntry.fromMap(data)).toList();
      print('🔍 DEBUG: Se obtuvieron ${entries.length} registros de humor');
      return entries;
    } catch (e) {
      print('❌ ERROR al obtener registros: $e');
      throw Exception('Error al obtener registros de humor: $e');
    }
  }

  // Obtener registros de humor de una fecha específica
  static Future<List<MoodEntry>> getMoodEntriesByDate(String date) async {
    try {
      final response = await _client
          .from(_moodEntriesTable)
          .select()
          .gte('created_at', '${date}T00:00:00.000Z')
          .lte('created_at', '${date}T23:59:59.999Z')
          .order('created_at', ascending: true);
      
      return response.map<MoodEntry>((data) => MoodEntry.fromMap(data)).toList();
    } catch (e) {
      throw Exception('Error al obtener registros de humor por fecha: $e');
    }
  }

  // Obtener registros de humor de los últimos N días
  static Future<List<MoodEntry>> getMoodEntriesLastDays(int days) async {
    try {
      final endDate = DateTime.now();
      final startDate = endDate.subtract(Duration(days: days));
      
      print('🔍 DEBUG: getMoodEntriesLastDays - Buscando registros desde ${startDate.toIso8601String()} hasta ${endDate.toIso8601String()}');
      
      final response = await _client
          .from(_moodEntriesTable)
          .select()
          .gte('created_at', startDate.toIso8601String())
          .lte('created_at', endDate.toIso8601String())
          .order('created_at', ascending: true);
      
      final entries = response.map<MoodEntry>((data) => MoodEntry.fromMap(data)).toList();
      print('🔍 DEBUG: getMoodEntriesLastDays - Se encontraron ${entries.length} registros');
      
      return entries;
    } catch (e) {
      print('❌ ERROR en getMoodEntriesLastDays: $e');
      throw Exception('Error al obtener registros de humor de los últimos días: $e');
    }
  }

  // Obtener resúmenes diarios (método alternativo sin vista)
  static Future<List<DailyMoodSummary>> getDailyMoodSummaries(int days) async {
    try {
      // Obtener todos los registros de los últimos N días
      final entries = await getMoodEntriesLastDays(days);
      print('🔍 DEBUG: getDailyMoodSummaries - Se obtuvieron ${entries.length} registros para $days días');
      
      if (entries.isEmpty) {
        print('⚠️ DEBUG: No hay registros para mostrar');
        return [];
      }
      
      // Agrupar por fecha
      final Map<String, List<MoodEntry>> groupedEntries = {};
      for (final entry in entries) {
        final date = entry.date;
        if (!groupedEntries.containsKey(date)) {
          groupedEntries[date] = [];
        }
        groupedEntries[date]!.add(entry);
      }
      
      // Crear resúmenes solo para días que tienen registros
      final summaries = <DailyMoodSummary>[];
      final sortedDates = groupedEntries.keys.toList()..sort();
      
      for (final dateString in sortedDates) {
        final dayEntries = groupedEntries[dateString]!;
        final averageMood = dayEntries.fold(0.0, (sum, entry) => sum + entry.moodLevel) / dayEntries.length;
        
        final notes = dayEntries
            .where((entry) => entry.note != null && entry.note!.isNotEmpty)
            .map((entry) => entry.note!)
            .toList();
        
        summaries.add(DailyMoodSummary(
          day: dateString,
          averageMood: averageMood,
          totalEntries: dayEntries.length,
          notes: notes,
        ));
      }
      
      final result = summaries.reversed.toList(); // Ordenar de más reciente a más antiguo
      print('🔍 DEBUG: Se crearon ${result.length} resúmenes diarios');
      for (final summary in result) {
        print('📅 ${summary.day}: ${summary.totalEntries} registros, promedio: ${summary.averageMood.toStringAsFixed(1)}');
      }
      return result;
    } catch (e) {
      print('❌ ERROR en getDailyMoodSummaries: $e');
      throw Exception('Error al obtener resúmenes diarios: $e');
    }
  }

  // Obtener resumen de un día específico (método alternativo sin vista)
  static Future<DailyMoodSummary> getDailyMoodSummary(String date) async {
    try {
      // Obtener registros del día específico
      final entries = await getMoodEntriesByDate(date);
      
      if (entries.isEmpty) {
        return DailyMoodSummary(
          day: date,
          averageMood: 0.0,
          totalEntries: 0,
          notes: [],
        );
      }
      
      // Calcular promedio
      final averageMood = entries.fold(0.0, (sum, entry) => sum + entry.moodLevel) / entries.length;
      
      // Obtener notas
      final notes = entries
          .where((entry) => entry.note != null && entry.note!.isNotEmpty)
          .map((entry) => entry.note!)
          .toList();
      
      return DailyMoodSummary(
        day: date,
        averageMood: averageMood,
        totalEntries: entries.length,
        notes: notes,
      );
    } catch (e) {
      throw Exception('Error al obtener resumen diario: $e');
    }
  }


  // Actualizar un registro de humor
  static Future<MoodEntry> updateMoodEntry(MoodEntry entry) async {
    try {
      final dataToUpdate = {
        'mood_level': entry.moodLevel,
        'note': entry.note,
        'created_at': entry.createdAt.toIso8601String(),
      };
      
      final response = await _client
          .from(_moodEntriesTable)
          .update(dataToUpdate)
          .eq('id', entry.id!)
          .select()
          .single();
      
      return MoodEntry.fromMap(response);
    } catch (e) {
      throw Exception('Error al actualizar registro de humor: $e');
    }
  }

  // Eliminar un registro de humor
  static Future<void> deleteMoodEntry(int id) async {
    try {
      await _client
          .from(_moodEntriesTable)
          .delete()
          .eq('id', id);
    } catch (e) {
      throw Exception('Error al eliminar registro de humor: $e');
    }
  }
}
