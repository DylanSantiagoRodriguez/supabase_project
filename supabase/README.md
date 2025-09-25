# Diario de Humor - Flutter App

Una aplicación móvil para registrar y analizar el estado de ánimo diario con promedios automáticos y gráficas de evolución.

## Características

- 📱 **Registro de humor**: Escala de 1-5 con emojis y notas opcionales
- 📊 **Promedios diarios**: Cálculo automático del humor promedio del día
- 📈 **Gráficas**: Visualización de la evolución del humor (línea y barras)
- 📅 **Historial**: Revisión de registros por día con detalles
- 🎨 **UI moderna**: Interfaz intuitiva con Material Design 3

## Configuración

### 1. Configurar Supabase

1. Ve a [supabase.com](https://supabase.com) y crea una cuenta
2. Crea un nuevo proyecto
3. Ve a **Settings > API**
4. Copia la **URL del proyecto** y la **clave anónima (anon key)**

### 2. Configurar la aplicación

1. Abre el archivo `lib/config/supabase_config.dart`
2. Reemplaza los valores:
   ```dart
   static const String supabaseUrl = 'TU_URL_DE_SUPABASE';
   static const String supabaseAnonKey = 'TU_CLAVE_ANONIMA';
   ```

### 3. Crear la tabla en Supabase

En el **SQL Editor** de Supabase, ejecuta este script:

```sql
-- Crear tabla para registros de humor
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
```

### 4. Instalar dependencias

```bash
flutter pub get
```

### 5. Ejecutar la aplicación

```bash
flutter run
```

## Estructura del proyecto

```
lib/
├── config/
│   └── supabase_config.dart      # Configuración de Supabase
├── models/
│   ├── mood_entry.dart           # Modelo para registros de humor
│   └── daily_mood_summary.dart   # Modelo para resúmenes diarios
├── screens/
│   ├── home_screen.dart          # Pantalla principal con navegación
│   ├── mood_entry_screen.dart    # Registro de humor
│   ├── history_screen.dart       # Historial de registros
│   ├── mood_detail_screen.dart   # Detalle de un día específico
│   └── charts_screen.dart        # Gráficas de evolución
├── services/
│   └── supabase_service.dart     # Servicio para operaciones de BD
└── main.dart                     # Punto de entrada de la app
```

## Funcionalidades

### 🏠 Pantalla Principal
- Saludo personalizado según la hora
- Resumen del humor del día actual
- Acciones rápidas para navegar
- Consejos diarios

### ➕ Registro de Humor
- Selector visual de humor (1-5) con emojis
- Campo de nota opcional
- Guardado automático con timestamp
- Validación de datos

### 📅 Historial
- Lista de días con promedios
- Filtros por período (7/30 días)
- Navegación a detalles por día
- Indicadores visuales de humor

### 📊 Gráficas
- Gráfica de línea y barras
- Estadísticas del período
- Filtros de tiempo
- Colores según nivel de humor

### 🔍 Detalle de Día
- Timeline de registros del día
- Estadísticas específicas
- Notas destacadas
- Promedio del día

## Tecnologías utilizadas

- **Flutter**: Framework de desarrollo móvil
- **Supabase**: Backend como servicio (BaaS)
- **fl_chart**: Librería para gráficas
- **intl**: Internacionalización y formato de fechas
- **Material Design 3**: Sistema de diseño

## Próximas mejoras

- [ ] Autenticación de usuarios
- [ ] Notificaciones para recordar registrar humor
- [ ] Exportación de datos
- [ ] Temas personalizables
- [ ] Análisis de patrones con IA
- [ ] Compartir estadísticas
- [ ] Modo offline

## Contribuir

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## Licencia

Este proyecto está bajo la Licencia MIT - ver el archivo [LICENSE](LICENSE) para detalles.

## Soporte

Si tienes problemas o preguntas:

1. Revisa la documentación de [Supabase](https://supabase.com/docs)
2. Consulta la documentación de [Flutter](https://flutter.dev/docs)
3. Abre un issue en este repositorio

---

¡Disfruta registrando y analizando tu humor! 😊