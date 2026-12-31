# Syncs latest ForeverGuide, GoblinPi (addon only, NO secrets/PriceData), and ForeverUpdater
# into ForeverSuite\ and optionally commits & pushes to GitHub.
param(
    [string]$CommitMessage = "",
    [switch]$Push
)

$ErrorActionPreference = "Stop"
$Root = "c:\Users\Carl\.gemini\antigravity-ide\scratch\Gaming"
$Suite = Join-Path $Root "ForeverSuite"

function Mirror-Clean($src, $dst, $excludeFiles) {
    if (-not (Test-Path $dst)) { New-Item -ItemType Directory -Path $dst -Force | Out-Null }
    Get-ChildItem -Path $dst -Force | Remove-Item -Recurse -Force
    Get-ChildItem -Path $src -File | ForEach-Object {
        if ($excludeFiles -notcontains $_.Name) {
            Copy-Item -Path $_.FullName -Destination (Join-Path $dst $_.Name) -Force
        }
    }
}

Mirror-Clean (Join-Path $Root "ForeverGuide\ForeverGuide") (Join-Path $Suite "ForeverGuide") @()
Mirror-Clean (Join-Path $Root "GoblinPi\wow-addon\GoblinPi") (Join-Path $Suite "GoblinPi") @("PriceData.lua")
Mirror-Clean (Join-Path $Root "ForeverUpdater") (Join-Path $Suite "ForeverUpdater") @()

# Provide a tiny placeholder PriceData.lua so fresh installs load cleanly before first sync
$stub = Join-Path $Suite "GoblinPi\PriceData.lua"
if (-not (Test-Path $stub)) {
    Set-Content -Path $stub -Value "GoblinPi_PriceData = GoblinPi_PriceData or { meta = { realm = 'Not Synced Yet', itemCount = 0 }, factions = {}, crossFaction = {}, watchlist = {}, itemNames = {} }" -Encoding UTF8
}

Write-Output "Synced ForeverGuide, GoblinPi, and ForeverUpdater -> $Suite"

if ($CommitMessage -ne "" -or $Push) {
    Push-Location $Suite
    try {
        git add -A
        $msg = if ($CommitMessage -ne "") { $CommitMessage } else { "Update ForeverSuite $(Get-Date -Format 'yyyy-MM-dd HH:mm')" }
        git commit -m $msg
        if ($Push) { git push }
    } finally {
        Pop-Location
    }
}
