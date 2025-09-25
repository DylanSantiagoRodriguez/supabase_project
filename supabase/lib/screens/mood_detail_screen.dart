import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/mood_entry.dart';

class MoodDetailScreen extends StatelessWidget {
  final String date;
  final List<MoodEntry> entries;

  const MoodDetailScreen({
    super.key,
    required this.date,
    required this.entries,
  });

  @override
  Widget build(BuildContext context) {
    final dateTime = DateTime.parse(date);
    final averageMood = entries.isEmpty 
        ? 0.0 
        : entries.fold(0, (sum, entry) => sum + entry.moodLevel) / entries.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(DateFormat('EEEE, d MMMM yyyy', 'es').format(dateTime)),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        centerTitle: true,
      ),
      body: entries.isEmpty
          ? _buildEmptyState(context)
          : _buildDetailContent(context, averageMood),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.sentiment_neutral,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No hay registros para este día',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailContent(BuildContext context, double averageMood) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Resumen del día
          _buildDaySummary(context, averageMood),
          
          const SizedBox(height: 24),
          
          // Lista de registros
          Text(
            'Registros del día:',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          
          ...entries.map((entry) => _buildEntryCard(context, entry)),
        ],
      ),
    );
  }

  Widget _buildDaySummary(BuildContext context, double averageMood) {
    final moodEmoji = _getMoodEmoji(averageMood);
    final moodDescription = _getMoodDescription(averageMood);
    final moodColor = _getMoodColor(averageMood);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              'Resumen del día',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            // Emoji y descripción
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  moodEmoji,
                  style: const TextStyle(fontSize: 48),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      moodDescription,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: moodColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Promedio: ${averageMood.toStringAsFixed(1)}/5.0',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Barra de progreso
            LinearProgressIndicator(
              value: averageMood / 5.0,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(moodColor),
              minHeight: 8,
            ),
            
            const SizedBox(height: 16),
            
            // Estadísticas
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  context,
                  Icons.access_time,
                  '${entries.length}',
                  'Registros',
                ),
                _buildStatItem(
                  context,
                  Icons.note,
                  '${entries.where((e) => e.note != null && e.note!.isNotEmpty).length}',
                  'Notas',
                ),
                _buildStatItem(
                  context,
                  Icons.trending_up,
                  '${entries.map((e) => e.moodLevel).reduce((a, b) => a > b ? a : b)}',
                  'Máximo',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(
          icon,
          color: Theme.of(context).primaryColor,
          size: 24,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).primaryColor,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildEntryCard(BuildContext context, MoodEntry entry) {
    final moodEmoji = _getMoodEmoji(entry.moodLevel.toDouble());
    final moodDescription = _getMoodDescription(entry.moodLevel.toDouble());
    final moodColor = _getMoodColor(entry.moodLevel.toDouble());

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hora y emoji
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('HH:mm').format(entry.createdAt),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    Text(
                      moodEmoji,
                      style: const TextStyle(fontSize: 24),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      moodDescription,
                      style: TextStyle(
                        color: moodColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            // Barra de nivel
            LinearProgressIndicator(
              value: entry.moodLevel / 5.0,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(moodColor),
              minHeight: 4,
            ),
            
            // Nota si existe
            if (entry.note != null && entry.note!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.format_quote,
                      size: 16,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        entry.note!,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getMoodEmoji(double mood) {
    if (mood >= 4.5) return '😄';
    if (mood >= 3.5) return '😊';
    if (mood >= 2.5) return '😐';
    if (mood >= 1.5) return '😔';
    return '😢';
  }

  String _getMoodDescription(double mood) {
    if (mood >= 4.5) return 'Excelente';
    if (mood >= 3.5) return 'Bueno';
    if (mood >= 2.5) return 'Regular';
    if (mood >= 1.5) return 'Mal';
    return 'Muy mal';
  }

  Color _getMoodColor(double mood) {
    if (mood >= 4.0) return Colors.green;
    if (mood >= 3.0) return Colors.blue;
    if (mood >= 2.0) return Colors.orange;
    return Colors.red;
  }
}
