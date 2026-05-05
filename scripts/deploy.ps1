# Deploy NSW Local Council Policy Agent to Copilot Studio
# Packages the solution and deploys to the target Power Platform environment.
#
# FIRST-TIME SETUP:
#   1. Copy .env.example to .env and fill in your environment details
#   2. Run: .\scripts\setup-auth.ps1
#   3. Create the agent in Copilot Studio UI using agent/declarative-agent.json as the spec
#   4. Run: .\scripts\extract-template.ps1 -BotId <your-copilot-schema-name>
#   5. Then run this script for all future deployments
#
# SUBSEQUENT DEPLOYMENTS (after template is extracted):
#   .\scripts\deploy.ps1
#
# Usage:
#   .\scripts\deploy.ps1 [-SkipPack] [-CreateNew] [-Publish]

param(
    [switch]$SkipPack,   # Skip solution pack step (use existing .zip)
    [switch]$CreateNew,  # Create a new copilot from template instead of importing solution
    [switch]$Publish     # Publish the copilot after import
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$pac          = "C:\Users\BenOpit\AppData\Local\Microsoft\PowerAppsCLI\pac.launcher.exe"
$projectRoot  = Split-Path $PSScriptRoot -Parent
$solutionDir  = Join-Path $projectRoot "solution"
$outputDir    = Join-Path $projectRoot "out"
$templateFile = Join-Path $projectRoot "agent\copilot-template.yaml"
$solutionZip  = Join-Path $outputDir   "NSWLGAPolicyAgent.zip"

# ── Load .env ──────────────────────────────────────────────────────────────
$envFile = Join-Path $projectRoot ".env"
if (-not (Test-Path $envFile)) {
    Write-Error ".env not found. Copy .env.example to .env and fill in your values."
    exit 1
}
Get-Content $envFile | ForEach-Object {
    if ($_ -match '^\s*([^#][^=]+)=(.*)$') {
        [System.Environment]::SetEnvironmentVariable($matches[1].Trim(), $matches[2].Trim())
    }
}

$envUrl      = $env:PP_ENVIRONMENT_URL
$schemaName  = $env:COPILOT_SCHEMA_NAME
$displayName = $env:COPILOT_DISPLAY_NAME
$solution    = $env:SOLUTION_NAME
$botId       = $env:COPILOT_BOT_ID   # Set after first creation

if (-not $envUrl) { Write-Error "PP_ENVIRONMENT_URL not set in .env"; exit 1 }

Write-Host "================================================"
Write-Host " NSW Local Council Policy Agent — Deployment"
Write-Host "================================================"
Write-Host " Environment : $envUrl"
Write-Host " Solution    : $solution"
Write-Host " Copilot     : $displayName"
Write-Host "================================================"
Write-Host ""

# ── Verify auth ────────────────────────────────────────────────────────────
Write-Host "[1/4] Checking authentication..."
$authStatus = & $pac auth who 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Error "Not authenticated. Run .\scripts\setup-auth.ps1 first."
    exit 1
}
Write-Host "  Authenticated OK"
Write-Host ""

if ($CreateNew) {
    # ── Deploy from template (fresh environment) ──────────────────────────
    if (-not (Test-Path $templateFile)) {
        Write-Error "Template file not found: $templateFile`nRun .\scripts\extract-template.ps1 first."
        exit 1
    }

    Write-Host "[2/4] Creating copilot from template..."
    & $pac copilot create `
        --environment $envUrl `
        --schemaName  $schemaName `
        --displayName $displayName `
        --templateFileName $templateFile `
        --solution    $solution

    if ($LASTEXITCODE -ne 0) { Write-Error "Copilot creation failed."; exit 1 }
    Write-Host "  Copilot created OK"

} else {
    # ── Deploy via solution pack + import ─────────────────────────────────
    New-Item -ItemType Directory -Force -Path $outputDir | Out-Null

    if (-not $SkipPack) {
        Write-Host "[2/4] Packing solution..."
        & $pac solution pack `
            --zipFile   $solutionZip `
            --folder    (Join-Path $solutionDir "src") `
            --packagetype Unmanaged

        if ($LASTEXITCODE -ne 0) { Write-Error "Solution pack failed."; exit 1 }
        Write-Host "  Packed → $solutionZip"
    } else {
        Write-Host "[2/4] Skipping pack (using existing zip)"
    }
    Write-Host ""

    Write-Host "[3/4] Importing solution to $envUrl ..."
    & $pac solution import `
        --path        $solutionZip `
        --environment $envUrl `
        --activate-plugins `
        --force-overwrite

    if ($LASTEXITCODE -ne 0) { Write-Error "Solution import failed."; exit 1 }
    Write-Host "  Import OK"
}

Write-Host ""

# ── Publish ────────────────────────────────────────────────────────────────
if ($Publish) {
    $publishBot = if ($botId) { $botId } else { $schemaName }
    Write-Host "[4/4] Publishing copilot ($publishBot)..."
    & $pac copilot publish `
        --environment $envUrl `
        --bot         $publishBot

    # pac copilot publish may return non-zero even on success (known SDK issue);
    # verify via 'pac copilot list' if in doubt.
    Write-Host "  Publish command sent (check Copilot Studio if unsure)"
} else {
    Write-Host "[4/4] Skipping publish (run with -Publish to publish after deploy)"
}

Write-Host ""
Write-Host "================================================"
Write-Host " Deployment complete!"
Write-Host " Check status: pac copilot status --bot $schemaName"
Write-Host "================================================"
