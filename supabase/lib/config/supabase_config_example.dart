import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  // EJEMPLO DE CONFIGURACIÓN - REEMPLAZA CON TUS VALORES REALES
  static const String supabaseUrl = 'https://tu-proyecto.supabase.co';
  static const String supabaseAnonKey = 'tu-clave-anonima-aqui';

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }
}

/*
PASOS PARA CONFIGURAR SUPABASE:

1. Ve a https://supabase.com y crea una cuenta
2. Crea un nuevo proyecto
3. Ve a Settings > API
4. Copia la URL del proyecto y la clave anónima (anon key)
5. Reemplaza los valores arriba con tus datos reales
6. Ejecuta el script SQL en el SQL Editor de Supabase (ver README.md)

IMPORTANTE: 
- No subas este archivo con tus claves reales a un repositorio público
- Usa variables de entorno en producción
- Considera usar autenticación para mayor seguridad
*/
