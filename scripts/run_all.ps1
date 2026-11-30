$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")
Write-Host ">>> recreating database clinic" -ForegroundColor Cyan
docker exec advdb-postgres psql -U student -d postgres -v ON_ERROR_STOP=1 -c "DROP DATABASE IF EXISTS clinic WITH (FORCE)" -c "CREATE DATABASE clinic"
if ($LASTEXITCODE -ne 0) { throw "could not recreate database clinic" }
Get-ChildItem sql\0*.sql | Sort-Object Name | ForEach-Object {
  Write-Host ">>> $($_.Name)" -ForegroundColor Cyan
  & .\scripts\run_sql.ps1 "sql/$($_.Name)"
}
Write-Host "ALL SQL FILES DONE" -ForegroundColor Green
