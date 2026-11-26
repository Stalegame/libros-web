#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Despliegue del frontend libros-web en la VM lab-front (Ubuntu 22.04)
#
# Uso:
#   ./deploy-front.sh <IP_EXTERNA_BACK> [PUERTO_BACK]
# Ejemplo:
#   ./deploy-front.sh 34.123.45.67 3000
#
# Fija VITE_API_URL, compila el proyecto y sirve dist/ con Nginx en el puerto 80.
# IMPORTANTE: VITE_API_URL se fija en tiempo de build. Si cambia la IP del
# backend hay que volver a ejecutar este script.
# ---------------------------------------------------------------------------
set -euo pipefail

BACK_IP="${1:-}"
BACK_PORT="${2:-3000}"
if [ -z "$BACK_IP" ]; then
  echo "Uso: $0 <IP_EXTERNA_BACK> [PUERTO_BACK]"
  echo "Ejemplo: $0 34.123.45.67 3000"
  exit 1
fi

echo "==> Fijando VITE_API_URL=http://${BACK_IP}:${BACK_PORT}/api en .env.production"
echo "VITE_API_URL=http://${BACK_IP}:${BACK_PORT}/api" > .env.production

echo "==> Instalando dependencias y compilando (npm ci && npm run build)"
npm ci
npm run build

echo "==> Verificando Nginx"
if ! command -v nginx >/dev/null 2>&1; then
  sudo apt-get update
  sudo apt-get install -y nginx
fi

echo "==> Copiando dist/ a /var/www/libros"
sudo mkdir -p /var/www/libros
sudo rm -rf /var/www/libros/*
sudo cp -r dist/* /var/www/libros/

echo "==> Configurando Nginx (try_files evita 404 al recargar /nuevo o /libros/1)"
sudo cp nginx-libros.conf /etc/nginx/sites-available/default
sudo ln -sf /etc/nginx/sites-available/default /etc/nginx/sites-enabled/default
sudo nginx -t
sudo systemctl restart nginx

echo
echo "Frontend desplegado correctamente."
echo "  App:  http://<IP_FRONT>"
echo "  API:  http://${BACK_IP}:${BACK_PORT}/api"
echo
echo "Si cambia la IP del backend, vuelve a ejecutar este script para recompilar."
