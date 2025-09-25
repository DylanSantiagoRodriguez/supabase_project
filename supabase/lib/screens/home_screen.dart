import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/daily_mood_summary.dart';
import '../services/supabase_service.dart';
import 'mood_entry_screen.dart';
import 'history_screen.dart';
import 'charts_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _HomeTab(onNavigateToTab: (index) {
            setState(() {
              _currentIndex = index;
            });
          }),
          const MoodEntryScreen(),
          const HistoryScreen(),
          const ChartsScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle),
            label: 'Registrar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Historial',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.show_chart),
            label: 'Gráficas',
          ),
        ],
      ),
    );
  }
}

class _HomeTab extends StatefulWidget {
  final Function(int) onNavigateToTab;
  
  const _HomeTab({required this.onNavigateToTab});

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  DailyMoodSummary? _todaySummary;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTodaySummary();
  }

  Future<void> _loadTodaySummary() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final summary = await SupabaseService.getDailyMoodSummary(today);
      setState(() {
        _todaySummary = summary;
      });
    } catch (e) {
      // Error silencioso
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _debugDatabase() async {
    try {
      print('🔧 DEBUG: Iniciando prueba de base de datos...');
      
      // Probar obtener todos los registros
      final allEntries = await SupabaseService.getMoodEntries();
      print('📊 Total de registros en la base de datos: ${allEntries.length}');
      
      if (allEntries.isNotEmpty) {
        final lastEntry = allEntries.first;
        print('📅 Último registro:');
        print('   - ID: ${lastEntry.id}');
        print('   - Nivel: ${lastEntry.moodLevel}');
        print('   - Fecha: ${lastEntry.createdAt}');
        print('   - Nota: ${lastEntry.note ?? "Sin nota"}');
      }
      
      // Probar resúmenes diarios
      final summaries = await SupabaseService.getDailyMoodSummaries(7);
      print('📈 Resúmenes de los últimos 7 días: ${summaries.length}');
      
      for (final summary in summaries) {
        print('   - ${summary.day}: ${summary.totalEntries} registros, promedio: ${summary.averageMood.toStringAsFixed(1)}');
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Debug completado. Ver consola para detalles. Total: ${allEntries.length} registros'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('❌ ERROR en debug: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error en debug: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diario de Humor'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTodaySummary,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadTodaySummary,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Saludo
                    _buildWelcomeCard(),
                    
                    const SizedBox(height: 24),
                    
                    // Resumen de hoy
                    _buildTodaySummary(),
                    
                    const SizedBox(height: 24),
                    
                    // Acciones rápidas
                    _buildQuickActions(),
                    
                    const SizedBox(height: 24),
                    
                    // Consejos
                    _buildTipsCard(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildWelcomeCard() {
    final now = DateTime.now();
    final greeting = _getGreeting(now.hour);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              greeting,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              DateFormat('EEEE, d MMMM yyyy', 'es').format(now),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '¿Cómo te sientes hoy? Registra tu humor para mantener un seguimiento de tu bienestar emocional.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodaySummary() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Resumen de hoy',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            if (_todaySummary == null || _todaySummary!.totalEntries == 0)
              _buildNoEntriesToday()
            else
              _buildTodayWithEntries(),
          ],
        ),
      ),
    );
  }

  Widget _buildNoEntriesToday() {
    return Column(
      children: [
        Icon(
          Icons.sentiment_neutral,
          size: 64,
          color: Colors.grey[400],
        ),
        const SizedBox(height: 16),
        Text(
          'Aún no has registrado tu humor hoy',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '¡Comienza registrando cómo te sientes!',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.grey[500],
          ),
        ),
      ],
    );
  }

  Widget _buildTodayWithEntries() {
    final summary = _todaySummary!;
    
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              summary.moodEmoji,
              style: const TextStyle(fontSize: 48),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  summary.moodDescription,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: _getMoodColor(summary.averageMood),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Promedio: ${summary.averageMood.toStringAsFixed(1)}/5.0',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),
        
        const SizedBox(height: 16),
        
        LinearProgressIndicator(
          value: summary.averageMood / 5.0,
          backgroundColor: Colors.grey[300],
          valueColor: AlwaysStoppedAnimation<Color>(
            _getMoodColor(summary.averageMood),
          ),
          minHeight: 8,
        ),
        
        const SizedBox(height: 16),
        
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem(
              Icons.access_time,
              '${summary.totalEntries}',
              'Registros',
            ),
            _buildStatItem(
              Icons.note,
              '${summary.notes.length}',
              'Notas',
            ),
            _buildStatItem(
              Icons.trending_up,
              summary.averageMood.toStringAsFixed(1),
              'Promedio',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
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

  Widget _buildQuickActions() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Acciones rápidas',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    'Registrar Humor',
                    Icons.add_circle,
                    Colors.blue,
                    () => widget.onNavigateToTab(1), // Pestaña de registro
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildActionButton(
                    'Ver Historial',
                    Icons.history,
                    Colors.green,
                    () => widget.onNavigateToTab(2), // Pestaña de historial
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    'Ver Gráficas',
                    Icons.show_chart,
                    Colors.orange,
                    () => widget.onNavigateToTab(3), // Pestaña de gráficas
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildActionButton(
                    'Refrescar',
                    Icons.refresh,
                    Colors.purple,
                    _loadTodaySummary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    'Debug DB',
                    Icons.bug_report,
                    Colors.red,
                    _debugDatabase,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(), // Espacio vacío para mantener el layout
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTipsCard() {
    final tips = [
      'Registra tu humor varias veces al día para obtener un promedio más preciso',
      'Las notas te ayudarán a recordar qué influyó en tu estado de ánimo',
      'Revisa tus gráficas regularmente para identificar patrones',
      'Un humor bajo ocasional es normal, lo importante es la tendencia general',
    ];
    
    final randomTip = tips[DateTime.now().day % tips.length];
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.lightbulb,
                  color: Colors.amber[600],
                ),
                const SizedBox(width: 8),
                Text(
                  'Consejo del día',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              randomTip,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  String _getGreeting(int hour) {
    if (hour < 12) return '¡Buenos días!';
    if (hour < 18) return '¡Buenas tardes!';
    return '¡Buenas noches!';
  }

  Color _getMoodColor(double mood) {
    if (mood >= 4.0) return Colors.green;
    if (mood >= 3.0) return Colors.blue;
    if (mood >= 2.0) return Colors.orange;
    return Colors.red;
  }
}
