$ErrorActionPreference = "Stop"

$env:BACKEND_IMAGE = "ghcr.io/menneli/cloud-technologies/lunch-backend:5bf2de1e0252fb9be213e37ecc30d7bc0a77c469"

$composeFile = Join-Path $PSScriptRoot "docker-compose.rollback.yml"

Write-Host "Starting rollback..."
Write-Host "Restoring image: $env:BACKEND_IMAGE"

$start = Get-Date

docker compose -p lunch-rollback -f $composeFile up -d --force-recreate backend

if ($LASTEXITCODE -ne 0) {
throw "Rollback deployment failed!"
}

$recovered = $false

for ($i = 0; $i -lt 30; $i++) {
Start-Sleep -Seconds 1

curl.exe -fsS http://localhost:8000/api/stations -o NUL 2>$null

if ($LASTEXITCODE -eq 0) {
    $recovered = $true
    break
}
}

$elapsed = ((Get-Date) - $start).TotalSeconds

if ($recovered) {
Write-Host "Rollback successful!"
Write-Host "Recovery time: $([math]::Round($elapsed, 2)) seconds"
} else {
Write-Host "Rollback failed! API is still unavailable."
exit 1
}