
#!/usr/bin/env bash
set -Eeuo pipefail

# ==========================================
# WTS SENTIMENT ANALYSIS - AUTO INSTALLER
# ==========================================

REPO_URL="https://github.com/ITB2526GerardRomero/wts-sentiment-deploy.git"
INSTALL_DIR="/opt/wts-sentiment"

echo "=========================================="
echo "  WTS SENTIMENT ANALYSIS - INSTALLER"
echo "=========================================="

# 1. Comprobar que se ejecuta como root
if [ "$EUID" -ne 0 ]; then
    echo "Ejecuta este instalador con sudo."
    exit 1
fi

# 2. Instalar Docker si no existe
if ! command -v docker >/dev/null 2>&1; then
    echo "Instalando Docker..."
    apt-get update
    apt-get install -y docker.io docker-compose-v2 git
fi

# 3. Comprobar Docker Compose
if ! docker compose version >/dev/null 2>&1; then
    echo "ERROR: Docker Compose no está disponible."
    exit 1
fi

# 4. Iniciar Docker
systemctl enable --now docker

# 5. Instalar Git si no existe
if ! command -v git >/dev/null 2>&1; then
    apt-get update
    apt-get install -y git
fi

# 6. Descargar configuración del proyecto
if [ -d "$INSTALL_DIR/.git" ]; then
    echo "Actualizando configuración..."
    git -C "$INSTALL_DIR" pull --ff-only
else
    echo "Descargando proyecto..."
    mkdir -p "$(dirname "$INSTALL_DIR")"
    git clone "$REPO_URL" "$INSTALL_DIR"
fi

cd "$INSTALL_DIR"

# 7. Crear archivo de configuración si no existe
if [ ! -f .env ]; then
    cp .env.example .env
    chmod 600 .env
    echo "Se ha creado .env. Debes configurar las contraseñas."
fi

# 8. Descargar imágenes y arrancar servicios
echo "Descargando imágenes..."
docker compose pull

echo "Arrancando WTS Sentiment Analysis..."
docker compose up -d

echo "=========================================="
echo "  INSTALACION INICIADA"
echo "=========================================="
echo "Consulta el estado con:"
echo "cd $INSTALL_DIR && docker compose ps"
echo ""
echo "Consulta los registros con:"
echo "cd $INSTALL_DIR && docker compose logs -f"
