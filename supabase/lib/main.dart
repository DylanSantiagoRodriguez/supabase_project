import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'config/supabase_config.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar formato de fechas para español
  await initializeDateFormatting('es', null);
  
  // Inicializar Supabase
  await SupabaseConfig.initialize();
  
  runApp(const MoodDiaryApp());
}

class MoodDiaryApp extends StatelessWidget {
  const MoodDiaryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Diario de Humor',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'ComicNeue', // Aplicar Comic Neue como fuente predeterminada
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          ),
        ),
        // Configurar estilos de texto con Comic Neue
        textTheme: const TextTheme(
          displayLarge: TextStyle(fontFamily: 'ComicNeue'),
          displayMedium: TextStyle(fontFamily: 'ComicNeue'),
          displaySmall: TextStyle(fontFamily: 'ComicNeue'),
          headlineLarge: TextStyle(fontFamily: 'ComicNeue'),
          headlineMedium: TextStyle(fontFamily: 'ComicNeue'),
          headlineSmall: TextStyle(fontFamily: 'ComicNeue'),
          titleLarge: TextStyle(fontFamily: 'ComicNeue'),
          titleMedium: TextStyle(fontFamily: 'ComicNeue'),
          titleSmall: TextStyle(fontFamily: 'ComicNeue'),
          bodyLarge: TextStyle(fontFamily: 'ComicNeue'),
          bodyMedium: TextStyle(fontFamily: 'ComicNeue'),
          bodySmall: TextStyle(fontFamily: 'ComicNeue'),
          labelLarge: TextStyle(fontFamily: 'ComicNeue'),
          labelMedium: TextStyle(fontFamily: 'ComicNeue'),
          labelSmall: TextStyle(fontFamily: 'ComicNeue'),
        ),
      ),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
