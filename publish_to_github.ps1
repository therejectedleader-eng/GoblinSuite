# Syncs latest GoblinGPS, GoblinPi (addon only, NO secrets/PriceData), and GoblinUpdater
# into ForeverSuite\ (GitHub repo: therejectedleader-eng/GoblinSuite) and optionally commits & pushes.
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

# Remove old legacy folder names from repo if present
foreach ($old in @("ForeverGuide", "ForeverUpdater")) {
    $oldPath = Join-Path $Suite $old
    if (Test-Path $oldPath) { Remove-Item -Path $oldPath -Recurse -Force }
}

Mirror-Clean (Join-Path $Root "ForeverGuide\ForeverGuide") (Join-Path $Suite "GoblinGPS") @("ForeverGuide.toc")
Copy-Item -Path (Join-Path $Root "ForeverGuide\ForeverGuide\ForeverGuide.toc") -Destination (Join-Path $Suite "GoblinGPS\GoblinGPS.toc") -Force

Mirror-Clean (Join-Path $Root "GoblinPi\wow-addon\GoblinPi") (Join-Path $Suite "GoblinPi") @("PriceData.lua")

# Copy logos into GoblinUpdater before mirroring
Copy-Item -Path (Join-Path $Suite "assets\goblinpi_logo.jpg") -Destination (Join-Path $Root "GoblinUpdater\goblinpi_logo.jpg") -Force
Copy-Item -Path (Join-Path $Suite "assets\goblingps_logo.jpg") -Destination (Join-Path $Root "GoblinUpdater\goblingps_logo.jpg") -Force
Mirror-Clean (Join-Path $Root "GoblinUpdater") (Join-Path $Suite "GoblinUpdater") @()

Write-Output "Synced GoblinGPS, GoblinPi, and GoblinUpdater -> $Suite"

if ($CommitMessage -ne "" -or $Push) {
    Push-Location $Suite
    try {
        git add -A
        $msg = if ($CommitMessage -ne "") { $CommitMessage } else { "Update GoblinSuite $(Get-Date -Format 'yyyy-MM-dd HH:mm')" }
        git commit -m $msg
        if ($Push) { git push }
    } finally {
        Pop-Location
    }
}
