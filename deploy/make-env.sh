#!/bin/sh
# Writes deploy/.env.prod with fresh secrets. Usage: DB_PASSWORD=... sh make-env.sh
set -e; cd "$(dirname "$0")"
[ -f .env.prod ] && { echo ".env.prod exists"; exit 0; }
rnd() { head -c 48 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c "$1"; }
cat > .env.prod <<EOT
APP_ENV=prod
APP_DEBUG=0
APP_SECRET=$(rnd 40)
DATABASE_URL=postgresql://carrental:${DB_PASSWORD:?}@postgres:5432/carrental?serverVersion=16&charset=utf8
JWT_SECRET_KEY=%kernel.project_dir%/config/jwt/private.pem
JWT_PUBLIC_KEY=%kernel.project_dir%/config/jwt/public.pem
JWT_PASSPHRASE=$(rnd 32)
CORS_ALLOW_ORIGIN=^https://([a-z0-9-]+\.)?magoumi\.me$
ADMIN_PASSWORD=$(rnd 20)
EOT
chmod 600 .env.prod && chown 33:33 .env.prod  # www-data reads the mounted .env.local
echo "wrote .env.prod"
