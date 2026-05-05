# Extract Copilot Template from an existing Copilot Studio agent
# Run this once after you have created the agent in Copilot Studio UI.
# The extracted template can then be used for future deployments via deploy.ps1.
#
# Usage: .\scripts\extract-template.ps1 -BotId <copilot-schema-name-or-id>

param(
    [Parameter(Mandatory=$true)]
    [string]$BotId
)

$pac = "C:\Users\BenOpit\AppData\Local\Microsoft\PowerAppsCLI\pac.launcher.exe"
$templateFile = Join-Path $PSScriptRoot "..\agent\copilot-template.yaml"

# Load .env
$envFile = Join-Path $PSScriptRoot "..\\.env"
if (Test-Path $envFile) {
    Get-Content $envFile | ForEach-Object {
        if ($_ -match '^\s*([^#][^=]+)=(.*)$') {
            [System.Environment]::SetEnvironmentVariable($matches[1].Trim(), $matches[2].Trim())
        }
    }
}

$envUrl = $env:PP_ENVIRONMENT_URL

Write-Host "Extracting copilot template from: $BotId"
Write-Host "Environment: $envUrl"
Write-Host "Output: $templateFile"
Write-Host ""

& $pac copilot extract-template `
    --environment $envUrl `
    --bot $BotId `
    --templateFileName $templateFile `
    --overwrite `
    --templateName "NSWLGAPolicyAgentTemplate" `
    --templateVersion "1.0.0"

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "Template extracted successfully to: $templateFile"
    Write-Host "Commit this file to source control — it is the deployment artifact for future runs."
} else {
    Write-Error "Template extraction failed. Ensure you are authenticated (run setup-auth.ps1 first)."
}
