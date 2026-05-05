# Update the public website with the Copilot Studio token endpoint URL.
# Run this after enabling the Custom Website channel in Copilot Studio.
#
# Usage: .\scripts\update-token-endpoint.ps1 -TokenEndpoint "https://..."

param(
    [Parameter(Mandatory=$true)]
    [string]$TokenEndpoint
)

$ErrorActionPreference = "Stop"
$siteDir = Join-Path $PSScriptRoot "..\hosting"
$htmlFile = Join-Path $siteDir "index.html"
$envFile  = Join-Path $PSScriptRoot "..\.env"

# Load .env for storage account name
if (Test-Path $envFile) {
    Get-Content $envFile | ForEach-Object {
        if ($_ -match '^\s*([^#][^=]+)=(.*)$') {
            [System.Environment]::SetEnvironmentVariable($matches[1].Trim(), $matches[2].Trim())
        }
    }
}
$storageAccount = $env:HOSTING_STORAGE_ACCOUNT
if (-not $storageAccount) { $storageAccount = "nswlgapolicyagent" }

Write-Host ""
Write-Host "Updating token endpoint..."
Write-Host "  Endpoint: $TokenEndpoint"
Write-Host "  Storage:  $storageAccount"
Write-Host ""

# Update the HTML file
$html = Get-Content $htmlFile -Raw
$html = $html -replace 'const TOKEN_ENDPOINT = ".*?"', "const TOKEN_ENDPOINT = `"$TokenEndpoint`""
Set-Content $htmlFile $html -Encoding UTF8
Write-Host "Updated index.html locally."

# Get storage account key for upload
$key = az storage account keys list --account-name $storageAccount --resource-group "NSW-LGA-PolicyAgent" --query "[0].value" -o tsv 2>&1
if (-not $key -or $key -match "ERROR") {
    Write-Host "Could not get storage key. Trying with auth-mode login..."
    az storage blob upload --account-name $storageAccount --container-name '$web' --name "index.html" --file $htmlFile --content-type "text/html" --overwrite --auth-mode login --output none
} else {
    az storage blob upload --account-name $storageAccount --account-key $key --container-name '$web' --name "index.html" --file $htmlFile --content-type "text/html" --overwrite --output none
}

# Save to .env
if (Test-Path $envFile) {
    $envContent = Get-Content $envFile
    if ($envContent -match "TOKEN_ENDPOINT=") {
        $envContent = $envContent -replace "TOKEN_ENDPOINT=.*", "TOKEN_ENDPOINT=$TokenEndpoint"
    } else {
        $envContent += "`nTOKEN_ENDPOINT=$TokenEndpoint"
    }
    Set-Content $envFile $envContent
}

$url = if ($env:HOSTING_URL) { $env:HOSTING_URL } else { "https://nswlgapolicyagent.z8.web.core.windows.net/" }
Write-Host ""
Write-Host "Done! Website is live at: $url"
