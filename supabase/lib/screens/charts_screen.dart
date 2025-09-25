import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/daily_mood_summary.dart';
import '../services/supabase_service.dart';

class ChartsScreen extends StatefulWidget {
  const ChartsScreen({super.key});

  @override
  State<ChartsScreen> createState() => _ChartsScreenState();
}

class _ChartsScreenState extends State<ChartsScreen> {
  List<DailyMoodSummary> _dailySummaries = [];
  bool _isLoading = true;
  int _selectedPeriod = 7; // 7, 30 días
  String _chartType = 'line'; // 'line', 'bar'

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final summaries = await SupabaseService.getDailyMoodSummaries(_selectedPeriod);
      setState(() {
        _dailySummaries = summaries;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar datos: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gráficas de Humor'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                _chartType = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'line',
                child: Text('Gráfica de línea'),
              ),
              const PopupMenuItem(
                value: 'bar',
                child: Text('Gráfica de barras'),
              ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _dailySummaries.isEmpty
              ? _buildEmptyState()
              : _buildChartsContent(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.show_chart,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No hay datos para mostrar',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Registra tu humor para ver las gráficas',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartsContent() {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Selector de período
            _buildPeriodSelector(),
            
            const SizedBox(height: 24),
            
            // Estadísticas resumen
            _buildSummaryStats(),
            
            const SizedBox(height: 24),
            
            // Gráfica principal
            _buildMainChart(),
            
            const SizedBox(height: 24),
            
            // Lista de días
            _buildDaysList(),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Período de análisis:',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Text('7 días'),
                    selected: _selectedPeriod == 7,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _selectedPeriod = 7;
                        });
                        _loadData();
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: const Text('30 días'),
                    selected: _selectedPeriod == 30,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _selectedPeriod = 30;
                        });
                        _loadData();
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryStats() {
    if (_dailySummaries.isEmpty) return const SizedBox.shrink();

    final validSummaries = _dailySummaries.where((s) => s.totalEntries > 0).toList();
    if (validSummaries.isEmpty) return const SizedBox.shrink();

    final averageMood = validSummaries.fold(0.0, (sum, s) => sum + s.averageMood) / validSummaries.length;
    final maxMood = validSummaries.map((s) => s.averageMood).reduce((a, b) => a > b ? a : b);
    final minMood = validSummaries.map((s) => s.averageMood).reduce((a, b) => a < b ? a : b);
    final totalEntries = validSummaries.fold(0, (sum, s) => sum + s.totalEntries);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Estadísticas del período:',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatCard(
                  'Promedio',
                  averageMood.toStringAsFixed(1),
                  _getMoodEmoji(averageMood),
                  _getMoodColor(averageMood),
                ),
                _buildStatCard(
                  'Máximo',
                  maxMood.toStringAsFixed(1),
                  _getMoodEmoji(maxMood),
                  _getMoodColor(maxMood),
                ),
                _buildStatCard(
                  'Mínimo',
                  minMood.toStringAsFixed(1),
                  _getMoodEmoji(minMood),
                  _getMoodColor(minMood),
                ),
                _buildStatCard(
                  'Total',
                  '$totalEntries',
                  '📝',
                  Colors.blue,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, String emoji, Color color) {
    return Column(
      children: [
        Text(
          emoji,
          style: const TextStyle(fontSize: 24),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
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

  Widget _buildMainChart() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Evolución del humor:',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 250,
              child: _chartType == 'line' ? _buildLineChart() : _buildBarChart(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLineChart() {
    final spots = <FlSpot>[];
    
    for (int i = 0; i < _dailySummaries.length; i++) {
      final summary = _dailySummaries[i];
      if (summary.totalEntries > 0) {
        spots.add(FlSpot(i.toDouble(), summary.averageMood));
      }
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(show: true),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toStringAsFixed(1),
                  style: const TextStyle(fontSize: 12),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                if (value.toInt() < _dailySummaries.length) {
                  final date = DateTime.parse(_dailySummaries[value.toInt()].date);
                  return Text(
                    DateFormat('d/M').format(date),
                    style: const TextStyle(fontSize: 10),
                  );
                }
                return const Text('');
              },
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: true),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: Theme.of(context).primaryColor,
            barWidth: 3,
            dotData: FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
            ),
          ),
        ],
        minY: 0,
        maxY: 5,
      ),
    );
  }

  Widget _buildBarChart() {
    final bars = <BarChartGroupData>[];
    
    for (int i = 0; i < _dailySummaries.length; i++) {
      final summary = _dailySummaries[i];
      bars.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: summary.totalEntries > 0 ? summary.averageMood : 0,
              color: summary.totalEntries > 0 
                  ? _getMoodColor(summary.averageMood)
                  : Colors.grey[300]!,
              width: 20,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
            ),
          ],
        ),
      );
    }

    return BarChart(
      BarChartData(
        gridData: FlGridData(show: true),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toStringAsFixed(1),
                  style: const TextStyle(fontSize: 12),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                if (value.toInt() < _dailySummaries.length) {
                  final date = DateTime.parse(_dailySummaries[value.toInt()].date);
                  return Text(
                    DateFormat('d/M').format(date),
                    style: const TextStyle(fontSize: 10),
                  );
                }
                return const Text('');
              },
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: true),
        barGroups: bars,
        maxY: 5,
      ),
    );
  }

  Widget _buildDaysList() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Días con registros:',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ..._dailySummaries
                .where((s) => s.totalEntries > 0)
                .map((summary) => _buildDayItem(summary)),
          ],
        ),
      ),
    );
  }

  Widget _buildDayItem(DailyMoodSummary summary) {
    final date = DateTime.parse(summary.date);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Text(
            summary.moodEmoji,
            style: const TextStyle(fontSize: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('EEEE, d MMMM', 'es').format(date),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${summary.averageMood.toStringAsFixed(1)}/5.0 • ${summary.totalEntries} registro${summary.totalEntries != 1 ? 's' : ''}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          LinearProgressIndicator(
            value: summary.averageMood / 5.0,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(
              _getMoodColor(summary.averageMood),
            ),
            minHeight: 4,
          ),
        ],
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

  Color _getMoodColor(double mood) {
    if (mood >= 4.0) return Colors.green;
    if (mood >= 3.0) return Colors.blue;
    if (mood >= 2.0) return Colors.orange;
    return Colors.red;
  }
}
