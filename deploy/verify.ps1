param([switch]$Full)
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
$binding = '127.0.0.1:3000'
if ($Full) {
    $binding = docker compose -f compose.yaml port web 80
    if ($LASTEXITCODE -ne 0 -or !$binding) { throw 'Start full deployment first.' }
}
$base = "http://$binding"
$page = Invoke-WebRequest -UseBasicParsing -Uri "$base/" -TimeoutSec 15
if ($page.Content -notmatch 'jshERP-boot') { throw 'Unexpected web page' }
$entry = [regex]::Match($page.Content, '<script[^>]+src\s*=\s*["'']?([^"'' >]*(?:js/)?app[^"'' >]*\.js)')
if (!$entry.Success) { throw 'Vue application bundle not found in index.html' }
$asset = [System.Uri]::new([System.Uri]$base, $entry.Groups[1].Value)
if ($asset.Authority -ne $binding) { throw 'Unexpected asset URL' }
$js = Invoke-WebRequest -UseBasicParsing -Method Head -Uri $asset -TimeoutSec 15
if ($js.Headers['Content-Type'] -notmatch 'javascript') { throw 'Vue application bundle unavailable' }
$api = "$base/jshERP-boot"
$title = Invoke-RestMethod -Uri "$api/platformConfig/getPlatform/name" -TimeoutSec 15
if (!$title -or $title -eq ('ERP' + [char]0x7cfb + [char]0x7edf)) { throw 'Check database connection and platform name' }
$image = Invoke-RestMethod -Uri "$api/user/randomImage" -TimeoutSec 15
if ($image.code -ne 200 -or $image.data.base64 -notlike 'data:image/*') { throw 'Captcha failed. Check Redis and Java fonts.' }
Write-Host "OK: Vue bundle, proxy, platform name and captcha. $base/"
