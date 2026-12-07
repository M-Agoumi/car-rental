#!/bin/sh
set -e
cd /var/www/app
[ -f config/jwt/private.pem ] || { php bin/console lexik:jwt:generate-keypair --skip-if-exists -n; chown -R www-data:www-data config/jwt; }
for i in $(seq 1 30); do php bin/console dbal:run-sql "SELECT 1" >/dev/null 2>&1 && break; echo "waiting for db ($i)"; sleep 2; done
# the project has no migrations: sync the schema from the entities
php bin/console doctrine:schema:update --force --complete -n
php bin/console cache:clear && chown -R www-data:www-data var
exec "$@"
