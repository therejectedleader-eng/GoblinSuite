# Syncs latest GoblinGPS, GoblinPi (addon only, NO secrets/PriceData), and GoblinUpdater
# into ForeverSuite\ (GitHub repo: therejectedleader-eng/GoblinSuite), optionally commits, pushes,
# and posts a changelog embed to Discord using a local-only webhook stored in %APPDATA%\GoblinSuite\discord_webhook.txt.
param(
    [string]$CommitMessage = "",
    [string]$Changelog = "",
    [switch]$Push,
    [switch]$NotifyDiscord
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

function Get-LocalTocVersion($tocPath) {
    if (-not (Test-Path $tocPath)) { return "?" }
    $m = Select-String -Path $tocPath -Pattern "^##\s*Version:\s*(.+)$" | Select-Object -First 1
    if ($m) { return $m.Matches[0].Groups[1].Value.Trim() }
    return "?"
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

$gpsVer = Get-LocalTocVersion (Join-Path $Suite "GoblinGPS\GoblinGPS.toc")
$gpVer  = Get-LocalTocVersion (Join-Path $Suite "GoblinPi\GoblinPi.toc")
Write-Output "Synced GoblinGPS v$gpsVer, GoblinPi v$gpVer, and GoblinUpdater -> $Suite"

$didPush = $false
if ($CommitMessage -ne "" -or $Push) {
    Push-Location $Suite
    try {
        git add -A
        $msg = if ($CommitMessage -ne "") { $CommitMessage } else { "Update GoblinSuite $(Get-Date -Format 'yyyy-MM-dd HH:mm')" }
        $status = git status --porcelain
        if ($status) {
            git commit -m $msg
        }
        if ($Push) {
            git push
            $didPush = $true
        }
    } finally {
        Pop-Location
    }
}

# Post changelog embed to Discord if webhook file exists locally (NEVER committed to Git!)
if ($NotifyDiscord -or $didPush) {
    $hookFile = Join-Path (Join-Path $env:APPDATA "GoblinSuite") "discord_webhook.txt"
    if (Test-Path $hookFile) {
        $hookUrl = [System.IO.File]::ReadAllText($hookFile, [System.Text.Encoding]::UTF8).Trim()
        if ($hookUrl -match "^https://discord\.com/api/webhooks/") {
            $notes = if ($Changelog -ne "") { $Changelog } elseif ($CommitMessage -ne "") { $CommitMessage } else { "New GoblinSuite update pushed to GitHub!" }
            $payload = @{
                username = "GoblinSuite Updates"
                avatar_url = "https://raw.githubusercontent.com/therejectedleader-eng/GoblinSuite/main/assets/goblinpi_logo.jpg"
                embeds = @(
                    @{
                        title = "GoblinSuite Update Available!"
                        url = "https://github.com/therejectedleader-eng/GoblinSuite"
                        description = $notes
                        color = 16098851
                        thumbnail = @{ url = "https://raw.githubusercontent.com/therejectedleader-eng/GoblinSuite/main/assets/goblingps_logo.jpg" }
                        fields = @(
                            @{ name = "GoblinGPS"; value = "v$gpsVer"; inline = $true },
                            @{ name = "GoblinPi"; value = "v$gpVer"; inline = $true },
                            @{ name = "How to Update"; value = "Open **GoblinUpdater.bat** -> click **Update Both Addons from GitHub**, then `/reload` in WoW."; inline = $false }
                        )
                        footer = @{ text = "GoblinPi - Everyone wants a piece of the Pi." }
                    }
                )
            } | ConvertTo-Json -Depth 6
            try {
                [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
                $bytes = [System.Text.Encoding]::UTF8.GetBytes($payload)
                Invoke-RestMethod -Uri $hookUrl -Method Post -Body $bytes -ContentType "application/json; charset=utf-8" | Out-Null
                Write-Output "DISCORD_NOTIFIED_OK"
            } catch {
                Write-Warning "Discord notification failed: $($_.Exception.Message)"
            }
        }
    }
}
