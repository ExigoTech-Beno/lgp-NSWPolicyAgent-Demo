# Setup Authentication for Power Platform CLI
# Run this once before deploying.
# Usage: .\scripts\setup-auth.ps1 [-DeviceCode] [-ServicePrincipal]

param(
    [switch]$DeviceCode,
    [switch]$ServicePrincipal
)

$pac = "C:\Users\BenOpit\AppData\Local\Microsoft\PowerAppsCLI\pac.launcher.exe"

# Load .env if present
$envFile = Join-Path $PSScriptRoot "..\\.env"
if (Test-Path $envFile) {
    Get-Content $envFile | ForEach-Object {
        if ($_ -match '^\s*([^#][^=]+)=(.*)$') {
            [System.Environment]::SetEnvironmentVariable($matches[1].Trim(), $matches[2].Trim())
        }
    }
} else {
    Write-Warning ".env file not found. Copy .env.example to .env and fill in your values."
    exit 1
}

$envUrl    = $env:PP_ENVIRONMENT_URL
$tenantId  = $env:PP_TENANT_ID
$clientId  = $env:PP_CLIENT_ID
$clientSecret = $env:PP_CLIENT_SECRET

if (-not $envUrl) {
    Write-Error "PP_ENVIRONMENT_URL is not set in .env"
    exit 1
}

if ($ServicePrincipal -and $clientId -and $clientSecret) {
    Write-Host "Authenticating with service principal..."
    & $pac auth create `
        --environment $envUrl `
        --tenant $tenantId `
        --applicationId $clientId `
        --clientSecret $clientSecret
} else {
    Write-Host "Authenticating with device code (interactive)..."
    Write-Host "A browser window will open. Sign in with your Microsoft 365 account."
    & $pac auth create `
        --environment $envUrl `
        --tenant $tenantId `
        --deviceCode
}

Write-Host ""
Write-Host "Current auth profiles:"
& $pac auth list
