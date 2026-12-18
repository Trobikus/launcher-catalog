# Signiert ein Release-Asset eines Spiels und lädt <asset>.manifest.json ins selbe Release hoch.
# Läuft NUR auf deinem Rechner (braucht den privaten Schlüssel und eine angemeldete `gh` CLI).
# Beispiel:
#   .\sign-release.ps1 -Repo Trobikus/archiv-des-vergessens-2 -AssetName archiv-des-vergessens-2.zip `
#     -LauncherRepo D:\Dev\Projects\grimoire-launcher-src `
#     -KeyFile "$env:USERPROFILE\.grimoire\grimoire-pkg.key" -KeyId grimoire-2027-a
# Das Manifest bindet an den Hash der Datei: nach JEDEM neuen Release erneut ausführen.
param(
  [Parameter(Mandatory)] [string]$Repo,        # owner/name
  [Parameter(Mandatory)] [string]$AssetName,   # exakter Name des Windows-Assets im Release
  [Parameter(Mandatory)] [string]$LauncherRepo,
  [Parameter(Mandatory)] [string]$KeyFile,
  [Parameter(Mandatory)] [string]$KeyId,
  [string]$Tag = "",                           # leer = neuestes Release
  [string]$Platform = "windows",
  [string]$PublisherId = "grimoire-interactive",
  [switch]$NoUpload
)
$ErrorActionPreference = "Stop"
if (-not $Tag) { $Tag = (gh release view --repo $Repo --json tagName --jq .tagName) }
$work = Join-Path ([IO.Path]::GetTempPath()) ("sign-" + [guid]::NewGuid())
New-Item -ItemType Directory $work | Out-Null
try {
  gh release download $Tag --repo $Repo --pattern $AssetName --dir $work
  $file = Join-Path $work $AssetName
  $payload = Join-Path $work "payload.json"
  $out = Join-Path $work "$AssetName.manifest.json"
  $name = $Repo.Split("/")[1]
  Push-Location (Join-Path $LauncherRepo "src-tauri")
  try {
    cargo run --quiet --example sign_tool -- manifest $file "$name-$Tag" $Repo $PublisherId $Tag $Platform $payload
    cargo run --quiet --example sign_tool -- sign $KeyFile $KeyId $payload $out
  } finally { Pop-Location }
  if ($NoUpload) { Copy-Item $out . ; Write-Host "Manifest lokal: $AssetName.manifest.json" }
  else {
    gh release upload $Tag $out --repo $Repo --clobber
    Write-Host "Hochgeladen: $AssetName.manifest.json -> $Repo $Tag"
  }
} finally { Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue }
