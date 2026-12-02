#!/usr/bin/env bash
# Full rebuild of PostgreSQL (db clinic) + MongoDB (db hospital). Containers must be up.
set -euo pipefail
cd "$(dirname "$0")/.."
PSQL="docker exec -i advdb-postgres psql -U student -v ON_ERROR_STOP=1"
until [ "$(docker inspect -f '{{.State.Health.Status}}' advdb-postgres)" = healthy ]; do sleep 3; done
$PSQL -d postgres -c "DROP DATABASE IF EXISTS clinic WITH (FORCE)" -c "CREATE DATABASE clinic"
for f in sql/0*.sql; do echo ">>> $f"; $PSQL -d clinic < "$f"; done
$PSQL -d clinic < mongo/export_consultations.sql
docker cp advdb-postgres:/tmp/consultations.ndjson mongo/consultations.ndjson
docker cp mongo/consultations.ndjson advdb-mongo:/tmp/consultations.ndjson
until docker exec advdb-mongo mongosh -u student -p student --authenticationDatabase admin --quiet --eval "db.runCommand({ping:1}).ok" >/dev/null 2>&1; do sleep 3; done
docker exec advdb-mongo mongoimport -u student -p student --authenticationDatabase admin \
  --db hospital --collection consultations --drop --file /tmp/consultations.ndjson
docker cp mongo/queries.js advdb-mongo:/tmp/queries.js
docker exec advdb-mongo mongosh -u student -p student --authenticationDatabase admin --quiet --file /tmp/queries.js
echo "REBUILD COMPLETE"
