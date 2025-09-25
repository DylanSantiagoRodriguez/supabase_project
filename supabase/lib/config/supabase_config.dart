import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class SupabaseConfig {
  // Variables de entorno cargadas desde .env
  static String get supabaseUrl => dotenv.env['SUPABASE_URL'] ?? '';
  static String get supabaseAnonKey => dotenv.env['SUPABASE_ANON_KEY'] ?? '';

  static Future<void> initialize() async {
    // Cargar variables de entorno desde .env
    await dotenv.load(fileName: ".env");
    
    // Validar que las variables estén configuradas
    if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
      throw Exception(
        'Variables de entorno de Supabase no configuradas. '
        'Asegúrate de crear un archivo .env con SUPABASE_URL y SUPABASE_ANON_KEY'
      );
    }
    
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }
}

/*
INSTRUCCIONES PARA CONFIGURAR SUPABASE:

1. Ve a https://supabase.com y crea una cuenta
2. Crea un nuevo proyecto
3. Ve a Settings > API
4. Copia la URL del proyecto y la clave anónima (anon key)
5. Crea un archivo .env en la raíz del proyecto con:
   SUPABASE_URL=https://tu-proyecto.supabase.co
   SUPABASE_ANON_KEY=tu-clave-anonima-aqui

6. En el SQL Editor de Supabase, ejecuta este script para crear la tabla:

CREATE TABLE mood_entries (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  mood_level INTEGER NOT NULL CHECK (mood_level >= 1 AND mood_level <= 5),
  note TEXT,
  timestamp TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  date DATE NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Crear índices para mejorar el rendimiento
CREATE INDEX idx_mood_entries_date ON mood_entries(date);
CREATE INDEX idx_mood_entries_timestamp ON mood_entries(timestamp);

-- Habilitar RLS (Row Level Security)
ALTER TABLE mood_entries ENABLE ROW LEVEL SECURITY;

-- Crear política para permitir todas las operaciones (para desarrollo)
-- En producción, deberías crear políticas más específicas
CREATE POLICY "Enable all operations for all users" ON mood_entries
FOR ALL USING (true);

7. Opcional: Configurar autenticación si planeas tener usuarios
*/
