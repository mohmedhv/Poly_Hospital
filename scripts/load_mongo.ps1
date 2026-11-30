# Exports consultations from PostgreSQL, imports them into MongoDB, runs the queries.
$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")
function Check($what) { if ($LASTEXITCODE -ne 0) { throw "$what failed" } }

& .\scripts\run_sql.ps1 mongo/export_consultations.sql

docker cp advdb-postgres:/tmp/consultations.ndjson mongo/consultations.ndjson; Check "cp from postgres"
docker cp mongo/consultations.ndjson advdb-mongo:/tmp/consultations.ndjson;    Check "cp to mongo"

docker exec advdb-mongo mongoimport -u student -p student --authenticationDatabase admin `
  --db hospital --collection consultations --drop --file /tmp/consultations.ndjson
Check "mongoimport"

docker cp mongo/queries.js advdb-mongo:/tmp/queries.js; Check "cp queries"
docker exec advdb-mongo mongosh -u student -p student --authenticationDatabase admin --quiet --file /tmp/queries.js
Check "mongosh queries"
Write-Host "MONGO LOAD DONE" -ForegroundColor Green
