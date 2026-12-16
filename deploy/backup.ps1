$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
$name = 'jsh_erp-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '.sql'
$dest = Join-Path $PSScriptRoot 'backups'
New-Item -ItemType Directory -Path $dest -Force | Out-Null
$output = Join-Path $dest $name
if (Test-Path -LiteralPath $output) { throw 'Backup already exists' }
$remote = "/tmp/$name"
try {
    docker compose exec -T mysql sh -ec ('export MYSQL_PWD=$MYSQL_PASSWORD; mysqldump -u jsherp --single-transaction --quick --no-tablespaces --set-gtid-purged=OFF --default-character-set=utf8mb4 jsh_erp > ' + $remote)
    if ($LASTEXITCODE -ne 0) { throw 'mysqldump failed' }
    docker compose cp "mysql:$remote" "./backups/$name"
    if ($LASTEXITCODE -ne 0 -or (Get-Item -LiteralPath $output).Length -lt 1000) { throw 'Check backup file' }
    Write-Host "SQL backup: $output"
} finally {
    docker compose exec -T mysql rm -f $remote
}
