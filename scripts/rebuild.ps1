# Full clean rebuild: wipes data, restarts containers, loads PostgreSQL then MongoDB.
$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")
docker compose --profile sql --profile doc down -v
docker compose --profile sql --profile doc up -d
do { Start-Sleep 3; $s = docker inspect -f "{{.State.Health.Status}}" advdb-postgres } until ($s -eq "healthy")
& .\scripts\run_all.ps1
# wait until MongoDB answers
do { Start-Sleep 3; docker exec advdb-mongo mongosh -u student -p student --authenticationDatabase admin --quiet --eval "db.runCommand({ping:1}).ok" 2>$null | Out-Null } until ($LASTEXITCODE -eq 0)
& .\scripts\load_mongo.ps1
Write-Host "REBUILD COMPLETE" -ForegroundColor Green
