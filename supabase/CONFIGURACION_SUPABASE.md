# 🔧 Configuración de Supabase - Diario de Humor

Esta guía te ayudará a configurar Supabase como backend para tu aplicación de Diario de Humor.

## 📋 Pasos de Configuración

### 1. Crear Proyecto en Supabase

1. Ve a [supabase.com](https://supabase.com)
2. Crea una cuenta o inicia sesión
3. Haz clic en "New Project"
4. Completa la información:
   - **Name**: `mood-diary` (o el nombre que prefieras)
   - **Database Password**: Crea una contraseña segura
   - **Region**: Elige la región más cercana a ti
5. Haz clic en "Create new project"

### 2. Obtener Credenciales

1. Una vez creado el proyecto, ve a **Settings** → **API**
2. Copia los siguientes valores:
   - **Project URL** (ejemplo: `https://abcdefghijklmnop.supabase.co`)
   - **anon public** key (clave anónima)

### 3. Configurar Variables de Entorno

1. En la raíz de tu proyecto Flutter, crea un archivo llamado `.env`
2. Agrega el siguiente contenido:

```env
# Configuración de Supabase
SUPABASE_URL=https://tu-proyecto.supabase.co
SUPABASE_ANON_KEY=tu-clave-anonima-aqui
```

**⚠️ IMPORTANTE**: Reemplaza los valores con los de tu proyecto real.

### 4. Crear la Tabla en la Base de Datos

1. En tu proyecto de Supabase, ve a **SQL Editor**
2. Haz clic en "New query"
3. Copia y pega el siguiente script SQL:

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

4. Haz clic en "Run" para ejecutar el script

### 5. Instalar Dependencias

```bash
flutter pub get
```

### 6. Ejecutar la Aplicación

```bash
flutter run
```

## 🔒 Seguridad

### Variables de Entorno
- ✅ **NUNCA** subas el archivo `.env` a un repositorio público
- ✅ El archivo `.env` ya está incluido en `.gitignore`
- ✅ Usa el archivo `env_template.txt` como plantilla

### Políticas de Seguridad (RLS)
- La tabla tiene Row Level Security habilitado
- Para desarrollo, se permite acceso completo
- Para producción, considera crear políticas más específicas

## 🧪 Verificar la Configuración

### 1. Verificar Conexión
La aplicación debería iniciar sin errores. Si ves un error como:
```
Variables de entorno de Supabase no configuradas
```
Significa que el archivo `.env` no está configurado correctamente.

### 2. Probar Funcionalidad
1. Abre la aplicación
2. Ve a la pestaña "Registrar"
3. Selecciona un nivel de humor y guarda
4. Ve a "Historial" para ver si se guardó correctamente

### 3. Verificar en Supabase
1. Ve a tu proyecto de Supabase
2. Navega a **Table Editor** → **mood_entries**
3. Deberías ver los registros que has creado

## 🚨 Solución de Problemas

### Error: "Variables de entorno no configuradas"
- Verifica que el archivo `.env` existe en la raíz del proyecto
- Verifica que las variables `SUPABASE_URL` y `SUPABASE_ANON_KEY` están definidas
- Verifica que no hay espacios extra en los valores

### Error: "Failed to connect to Supabase"
- Verifica que la URL de Supabase es correcta
- Verifica que la clave anónima es correcta
- Verifica tu conexión a internet

### Error: "Table doesn't exist"
- Verifica que ejecutaste el script SQL correctamente
- Verifica que la tabla `mood_entries` existe en el Table Editor

### Error: "Permission denied"
- Verifica que las políticas RLS están configuradas correctamente
- Verifica que la clave anónima tiene los permisos necesarios

## 📱 Próximos Pasos

Una vez configurado correctamente, puedes:

1. **Personalizar la UI**: Modificar colores, temas, etc.
2. **Agregar autenticación**: Implementar login de usuarios
3. **Mejorar seguridad**: Crear políticas RLS más específicas
4. **Agregar funcionalidades**: Notificaciones, exportación, etc.

## 📞 Soporte

Si tienes problemas:

1. Revisa la [documentación oficial de Supabase](https://supabase.com/docs)
2. Consulta la [documentación de Flutter](https://flutter.dev/docs)
3. Verifica que sigues todos los pasos de esta guía

---

¡Tu aplicación de Diario de Humor está lista para usar! 🎉
