#!/bin/bash

# Script de configuración para Supabase - Diario de Humor
# Este script te ayuda a configurar tu proyecto de Supabase

echo "🔧 Configuración de Supabase para Diario de Humor"
echo "=================================================="
echo ""

# Verificar si el archivo .env ya existe
if [ -f ".env" ]; then
    echo "⚠️  El archivo .env ya existe."
    read -p "¿Deseas sobrescribirlo? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "❌ Configuración cancelada."
        exit 1
    fi
fi

echo "📝 Configurando variables de entorno..."
echo ""

# Solicitar URL de Supabase
read -p "🔗 Ingresa la URL de tu proyecto Supabase (ej: https://abc123.supabase.co): " SUPABASE_URL

# Validar URL
if [[ ! $SUPABASE_URL =~ ^https://.*\.supabase\.co$ ]]; then
    echo "❌ URL inválida. Debe ser del formato: https://tu-proyecto.supabase.co"
    exit 1
fi

# Solicitar clave anónima
read -p "🔑 Ingresa tu clave anónima de Supabase: " SUPABASE_ANON_KEY

# Validar que la clave no esté vacía
if [ -z "$SUPABASE_ANON_KEY" ]; then
    echo "❌ La clave anónima no puede estar vacía."
    exit 1
fi

# Crear archivo .env
echo "📄 Creando archivo .env..."
cat > .env << EOF
# Configuración de Supabase
SUPABASE_URL=$SUPABASE_URL
SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY
EOF

echo "✅ Archivo .env creado exitosamente!"
echo ""

# Instalar dependencias
echo "📦 Instalando dependencias..."
flutter pub get

if [ $? -eq 0 ]; then
    echo "✅ Dependencias instaladas correctamente!"
else
    echo "❌ Error al instalar dependencias."
    exit 1
fi

echo ""
echo "🎉 ¡Configuración completada!"
echo ""
echo "📋 Próximos pasos:"
echo "1. Ve a tu proyecto de Supabase"
echo "2. Ejecuta el script SQL en el SQL Editor (ver CONFIGURACION_SUPABASE.md)"
echo "3. Ejecuta 'flutter run' para iniciar la aplicación"
echo ""
echo "📚 Para más información, consulta CONFIGURACION_SUPABASE.md"
