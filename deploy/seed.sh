#!/bin/sh
# Seeds demo data through the API itself (run inside the container). Safe to re-run.
# Creates user "demo" / "Rent-A-Car#Demo2026" (public demo login), an admin with $ADMIN_PASSWORD, and a few cars.
set -e
cd /var/www/app
API=http://localhost/api
j() { curl -s -H 'Content-Type: application/json' "$@"; }
j -X POST $API/sign-up -d '{"username":"demo","password":"Rent-A-Car#Demo2026"}'; echo
j -X POST $API/sign-up -d "{\"username\":\"admin\",\"password\":\"${ADMIN_PASSWORD:?}\"}"; echo
php bin/console dbal:run-sql "UPDATE \"user\" SET roles='[\"ROLE_ADMIN\"]' WHERE username='admin'"
TOKEN=$(j -X POST $API/login -d "{\"username\":\"admin\",\"password\":\"$ADMIN_PASSWORD\"}" | php -r 'echo json_decode(stream_get_contents(STDIN))->token ?? "";')
[ -n "$TOKEN" ] || { echo "admin login failed"; exit 1; }
COUNT=$(j -H "Authorization: Bearer $TOKEN" $API/cars | php -r '$d=json_decode(stream_get_contents(STDIN),true); echo is_array($d)?count($d):0;')
[ "$COUNT" -gt 0 ] && { echo "cars already seeded"; exit 0; }
for car in "Toyota Corolla|5|Compact sedan, automatic" "Dacia Duster|5|SUV, 4x4, diesel" "Renault Clio|5|City car, manual" "Peugeot 3008|5|Family SUV, automatic" "Mercedes Vito|8|Van for groups"; do
  IFS='|' read name seats desc <<EOT
$car
EOT
  j -X POST -H "Authorization: Bearer $TOKEN" $API/cars -d "{\"name\":\"$name\",\"seats\":$seats,\"description\":\"$desc\",\"isPublished\":true}"; echo
done
