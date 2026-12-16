param([switch]$Dev, [switch]$InitOnly, [switch]$Full)
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
if (!(Test-Path -LiteralPath '../jshERP-boot/docs/jsh_erp.sql' -PathType Leaf)) {
    throw 'Place deploy next to jshERP-boot and jshERP-web.'
}
function New-JshSecret {
    $buffer = New-Object byte[] 24
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    try { $rng.GetBytes($buffer) } finally { $rng.Dispose() }
    return [BitConverter]::ToString($buffer).Replace('-', '').ToLowerInvariant()
}
if (!(Test-Path -LiteralPath '.env')) {
    @("DB_ROOT_PASSWORD=$(New-JshSecret)", "DB_PASSWORD=$(New-JshSecret)",
      "REDIS_PASSWORD=$(New-JshSecret)", 'WEB_PORT=18080', 'MYSQL_PORT=23306',
      'REDIS_PORT=26379') | Set-Content -LiteralPath '.env' -Encoding ASCII
    Write-Host 'Generated deploy/.env. Keep this file private and retain it with the data volumes.'
}
$devSettings = @(Get-Content -LiteralPath '.env' | Where-Object { $_ -match '^(DB_PASSWORD|REDIS_PASSWORD|MYSQL_PORT|REDIS_PORT)=' })
if ($devSettings.Count -ne 4) { throw 'Check DB_PASSWORD, REDIS_PASSWORD, MYSQL_PORT and REDIS_PORT in deploy/.env.' }
$devSettings | Set-Content -LiteralPath '.idea-db.properties' -Encoding ASCII
if ($InitOnly) { exit 0 }
if ($Dev -and $Full) { throw 'Choose either -Dev or -Full.' }
$Dev = -not $Full
$flags = @('compose', '-f', 'compose.yaml')
if ($Dev) {
    $flags += @('-f', 'compose.dev.yaml', 'up', '-d', '--wait', 'mysql', 'redis')
} else {
    $flags += @('up', '-d', '--build', '--wait')
}
& docker @flags
if ($LASTEXITCODE -ne 0) { throw 'Start failed. Check Docker Desktop and docker compose logs --tail 80.' }
if ($Dev) {
    Write-Host 'MySQL and Redis ready. See deploy/.env for local ports and credentials.'
} else {
    $port = (docker compose -f compose.yaml port web 80) -replace '^.*:', ''
    Write-Host "Open http://127.0.0.1:$port/"
}

