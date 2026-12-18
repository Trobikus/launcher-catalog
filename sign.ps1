# Signiert payload.json zu catalog.json (läuft NUR auf deinem Rechner).
# Aufruf: .\sign.ps1 -LauncherRepo "D:\Dev\Projects\Grimoire interactive Launcher" -KeyFile "$env:USERPROFILE\.grimoire\grimoire-pkg.key" -KeyId "grimoire-2027-a"
param(
  [Parameter(Mandatory)] [string]$LauncherRepo,
  [Parameter(Mandatory)] [string]$KeyFile,
  [Parameter(Mandatory)] [string]$KeyId
)
$payload = Join-Path $PSScriptRoot "payload.json"
$out = Join-Path $PSScriptRoot "catalog.json"
Push-Location (Join-Path $LauncherRepo "src-tauri")
try { cargo run --quiet --example sign_tool -- sign $KeyFile $KeyId $payload $out } finally { Pop-Location }
Write-Host "catalog.json geschrieben. Jetzt committen und pushen."
