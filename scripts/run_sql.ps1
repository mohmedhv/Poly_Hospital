param([Parameter(Mandatory=$true)][string]$File, [string]$DatabaseName = "clinic")
$ErrorActionPreference = "Stop"
docker cp $File advdb-postgres:/tmp/run.sql
if ($LASTEXITCODE -ne 0) { throw "docker cp failed for $File" }
docker exec advdb-postgres psql -U student -d $DatabaseName -v ON_ERROR_STOP=1 -f /tmp/run.sql
if ($LASTEXITCODE -ne 0) { throw "psql failed on $File" }
