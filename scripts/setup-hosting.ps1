# Deploy NSW Policy Agent public website to Azure Blob Storage (static website)
# Run this ONCE to create the hosting infrastructure.
# Then run update-token-endpoint.ps1 after enabling the channel in Copilot Studio.
#
# Prerequisites: Azure CLI authenticated (az login)
#
# Usage: .\scripts\setup-hosting.ps1 [-ResourceGroup myRG] [-Location australiaeast]

param(
    [string]$ResourceGroup = "NSW-LGA-PolicyAgent",
    [string]$Location      = "australiaeast",
    [string]$StorageAccount = "nswlgapolicyagent"  # must be globally unique, lowercase, 3-24 chars
)

$ErrorActionPreference = "Stop"
$siteDir = Join-Path $PSScriptRoot "..\hosting"
$envFile  = Join-Path $PSScriptRoot "..\.env"

Write-Host ""
Write-Host "============================================================"
Write-Host " NSW Local Council Policy Assistant — Public Website Setup"
Write-Host "============================================================"
Write-Host " Resource Group:  $ResourceGroup"
Write-Host " Location:        $Location"
Write-Host " Storage Account: $StorageAccount"
Write-Host ""

# ── 1. Resource group ───────────────────────────────────────────────────────
Write-Host "[1/5] Ensuring resource group exists..."
$rgExists = az group exists --name $ResourceGroup | ConvertFrom-Json
if (-not $rgExists) {
    az group create --name $ResourceGroup --location $Location | Out-Null
    Write-Host "  Created resource group: $ResourceGroup"
} else {
    Write-Host "  Resource group already exists: $ResourceGroup"
}

# ── 2. Storage account ─────────────────────────────────────────────────────
Write-Host ""
Write-Host "[2/5] Creating storage account..."
$exists = az storage account check-name --name $StorageAccount --query "nameAvailable" -o tsv 2>$null
if ($exists -eq "false") {
    Write-Host "  Storage account already exists: $StorageAccount"
} else {
    az storage account create `
        --name           $StorageAccount `
        --resource-group $ResourceGroup `
        --location       $Location `
        --sku            Standard_LRS `
        --kind           StorageV2 `
        --allow-blob-public-access true `
        --output none
    Write-Host "  Created: $StorageAccount"
}

# ── 3. Enable static website ───────────────────────────────────────────────
Write-Host ""
Write-Host "[3/5] Enabling static website hosting..."
az storage blob service-properties update `
    --account-name   $StorageAccount `
    --static-website `
    --index-document index.html `
    --404-document   index.html `
    --output none
Write-Host "  Static website enabled"

# ── 4. Upload site files ───────────────────────────────────────────────────
Write-Host ""
Write-Host "[4/5] Uploading website files..."
az storage blob upload-batch `
    --account-name $StorageAccount `
    --source       $siteDir `
    --destination  '$web' `
    --overwrite    true `
    --output none
Write-Host "  Files uploaded"

# ── 5. Get the public URL ──────────────────────────────────────────────────
Write-Host ""
Write-Host "[5/5] Getting public URL..."
$url = az storage account show `
    --name           $StorageAccount `
    --resource-group $ResourceGroup `
    --query "primaryEndpoints.web" -o tsv

Write-Host ""
Write-Host "============================================================"
Write-Host " Setup complete!"
Write-Host ""
Write-Host " Public URL: $url"
Write-Host ""
Write-Host " NEXT STEP — Enable the chat channel in Copilot Studio:"
Write-Host "   1. Open: https://copilotstudio.microsoft.com"
Write-Host "   2. Open agent: NSW Local Council Policy Assistant"
Write-Host "   3. Go to: Settings → Channels → Custom website"
Write-Host "   4. Enable it and copy the Token endpoint URL"
Write-Host "   5. Run: .\scripts\update-token-endpoint.ps1 -TokenEndpoint <URL>"
Write-Host ""
Write-Host " The website is live but will show a connection error until"
Write-Host " step 5 is done."
Write-Host "============================================================"

# Save URL to .env
if (Test-Path $envFile) {
    $envContent = Get-Content $envFile
    if ($envContent -match "HOSTING_URL=") {
        $envContent = $envContent -replace "HOSTING_URL=.*", "HOSTING_URL=$url"
    } else {
        $envContent += "`nHOSTING_URL=$url"
        $envContent += "`nHOSTING_STORAGE_ACCOUNT=$StorageAccount"
        $envContent += "`nHOSTING_RESOURCE_GROUP=$ResourceGroup"
    }
    Set-Content $envFile $envContent
    Write-Host " URL saved to .env"
}
