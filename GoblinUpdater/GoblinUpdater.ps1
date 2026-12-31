# GoblinUpdater — Zygor-style Desktop Updater & AH Sync for GoblinGPS + GoblinPi
# Zero external dependencies: runs natively on Windows 10/11 PowerShell 5.1+ with WPF GUI.

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.IO.Compression.FileSystem

$AppDir     = Join-Path $env:APPDATA "GoblinUpdater"
$ConfigPath = Join-Path $AppDir "config.json"
if (-not (Test-Path $AppDir)) { New-Item -ItemType Directory -Path $AppDir -Force | Out-Null }

$DefaultConfig = [ordered]@{
    githubRepo   = "therejectedleader-eng/GoblinSuite"
    githubBranch = "main"
    wowAddonsDir = ""
    piServerUrl  = "http://100.127.81.89:8000"
    autoSync     = $false
}

function Load-Config {
    $cfg = @{}
    foreach ($k in $DefaultConfig.Keys) { $cfg[$k] = $DefaultConfig[$k] }
    if (Test-Path $ConfigPath) {
        try {
            $raw = Get-Content -Path $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
            foreach ($p in $raw.PSObject.Properties) { $cfg[$p.Name] = $p.Value }
        } catch {}
    }
    if ([string]::IsNullOrWhiteSpace($cfg["wowAddonsDir"]) -or -not (Test-Path $cfg["wowAddonsDir"])) {
        $candidates = @(
            "J:\World of Warcraft\_forever_\Interface\AddOns",
            "C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns",
            "C:\Program Files\World of Warcraft\_forever_\Interface\AddOns",
            "C:\World of Warcraft\_forever_\Interface\AddOns",
            "D:\World of Warcraft\_forever_\Interface\AddOns",
            "E:\World of Warcraft\_forever_\Interface\AddOns"
        )
        foreach ($c in $candidates) {
            if (Test-Path $c) { $cfg["wowAddonsDir"] = $c; break }
        }
    }
    return $cfg
}

function Save-Config($cfg) {
    $json = $cfg | ConvertTo-Json -Depth 4
    [System.IO.File]::WriteAllText($ConfigPath, $json, [System.Text.Encoding]::UTF8)
}

function Get-TocVersion($addonsDir, $addonName) {
    if ([string]::IsNullOrWhiteSpace($addonsDir)) { return "Not set" }
    $toc = Join-Path (Join-Path $addonsDir $addonName) ($addonName + ".toc")
    if (-not (Test-Path $toc)) { return "Not installed" }
    try {
        $m = Select-String -Path $toc -Pattern "^##\s*Version:\s*(.+)$" | Select-Object -First 1
        if ($m) { return $m.Matches[0].Groups[1].Value.Trim() }
        return "Installed"
    } catch { return "Installed" }
}

function Get-RemoteTocVersion($repo, $branch, $relPath) {
    if ([string]::IsNullOrWhiteSpace($repo)) { return "Set GitHub Repo" }
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $url = "https://raw.githubusercontent.com/$repo/$branch/$relPath"
        $txt = Invoke-RestMethod -Uri $url -TimeoutSec 10 -ErrorAction Stop
        if ($txt -match "(?m)^##\s*Version:\s*(.+)$") { return $Matches[1].Trim() }
        return "Available"
    } catch {
        return "Unavailable"
    }
}

$Config = Load-Config

[xml]$Xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="GoblinSuite Updater - GoblinPi &amp; GoblinGPS"
        Width="680" Height="560" WindowStartupLocation="CenterScreen"
        Background="#12141A" Foreground="#EAEDF4" ResizeMode="CanMinimize">
  <Window.Resources>
    <Style TargetType="Button" x:Key="DarkBtn">
      <Setter Property="Background" Value="#1E222D"/>
      <Setter Property="Foreground" Value="#EAEDF4"/>
      <Setter Property="BorderBrush" Value="#343A4A"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Padding" Value="12,6"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
    </Style>
    <Style TargetType="Button" x:Key="GoldBtn">
      <Setter Property="Background" Value="#F5A623"/>
      <Setter Property="Foreground" Value="#12141A"/>
      <Setter Property="BorderBrush" Value="#F5A623"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Padding" Value="14,7"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="FontWeight" Value="Bold"/>
    </Style>
  </Window.Resources>

  <Grid Margin="18">
    <Grid.RowDefinitions>
      <RowDefinition Height="Auto"/>
      <RowDefinition Height="Auto"/>
      <RowDefinition Height="Auto"/>
      <RowDefinition Height="Auto"/>
      <RowDefinition Height="*"/>
      <RowDefinition Height="Auto"/>
    </Grid.RowDefinitions>

    <!-- Header -->
    <Border Grid.Row="0" Background="#181B24" BorderBrush="#F5A623" BorderThickness="0,0,0,2" Padding="14,10" CornerRadius="4" Margin="0,0,0,12">
      <Grid>
        <Grid.ColumnDefinitions>
          <ColumnDefinition Width="*"/>
          <ColumnDefinition Width="Auto"/>
        </Grid.ColumnDefinitions>
        <StackPanel Grid.Column="0" Margin="0,0,10,0">
          <TextBlock Text="GOBLINSUITE UPDATER" FontSize="19" FontWeight="Bold" Foreground="#F5A623"/>
          <TextBlock Text="GoblinPi (Everyone wants a piece of the Pi) &amp; GoblinGPS - 1-Click Updates + Live AH Sync" FontSize="11" Foreground="#9AA1B2" Margin="0,2,0,0" TextTrimming="CharacterEllipsis"/>
        </StackPanel>
        <Button x:Name="BtnCheck" Grid.Column="1" Content="Check Updates" Style="{StaticResource DarkBtn}" VerticalAlignment="Center"/>
      </Grid>
    </Border>

    <!-- Settings Card -->
    <Border Grid.Row="1" Background="#181B24" BorderBrush="#2B3040" BorderThickness="1" Padding="12" CornerRadius="4" Margin="0,0,0,12">
      <Grid>
        <Grid.RowDefinitions>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <Grid.ColumnDefinitions>
          <ColumnDefinition Width="125"/>
          <ColumnDefinition Width="*"/>
          <ColumnDefinition Width="Auto"/>
        </Grid.ColumnDefinitions>

        <TextBlock Grid.Row="0" Grid.Column="0" Text="WoW AddOns Folder:" VerticalAlignment="Center" Foreground="#C5CAD6" FontSize="12"/>
        <TextBox x:Name="TxtAddonsDir" Grid.Row="0" Grid.Column="1" Background="#101218" Foreground="#EAEDF4" BorderBrush="#343A4A" Padding="6,4" Margin="0,0,8,6"/>
        <Button x:Name="BtnBrowse" Grid.Row="0" Grid.Column="2" Content="Browse..." Style="{StaticResource DarkBtn}" Margin="0,0,0,6"/>

        <TextBlock Grid.Row="1" Grid.Column="0" Text="GitHub Repo:" VerticalAlignment="Center" Foreground="#C5CAD6" FontSize="12"/>
        <TextBox x:Name="TxtRepo" Grid.Row="1" Grid.Column="1" Background="#101218" Foreground="#EAEDF4" BorderBrush="#343A4A" Padding="6,4" Margin="0,0,8,6"/>
        <Button x:Name="BtnSaveCfg" Grid.Row="1" Grid.Column="2" Content="Save" Style="{StaticResource DarkBtn}" Margin="0,0,0,6"/>

        <TextBlock Grid.Row="2" Grid.Column="0" Text="GoblinPi URL:" VerticalAlignment="Center" Foreground="#C5CAD6" FontSize="12"/>
        <TextBox x:Name="TxtPiUrl" Grid.Row="2" Grid.Column="1" Background="#101218" Foreground="#EAEDF4" BorderBrush="#343A4A" Padding="6,4" Margin="0,0,8,0"/>
        <Button x:Name="BtnOpenWeb" Grid.Row="2" Grid.Column="2" Content="Web UI" Style="{StaticResource DarkBtn}"/>
      </Grid>
    </Border>

    <!-- Addon Status Cards -->
    <Grid Grid.Row="2" Margin="0,0,0,12">
      <Grid.ColumnDefinitions>
        <ColumnDefinition Width="*"/>
        <ColumnDefinition Width="12"/>
        <ColumnDefinition Width="*"/>
      </Grid.ColumnDefinitions>

      <Border Grid.Column="0" Background="#181B24" BorderBrush="#2B3040" BorderThickness="1" Padding="12" CornerRadius="4">
        <Grid>
          <Grid.ColumnDefinitions>
            <ColumnDefinition Width="Auto"/>
            <ColumnDefinition Width="*"/>
          </Grid.ColumnDefinitions>
          <Image x:Name="ImgGpsLogo" Grid.Column="0" Width="62" Height="62" Margin="0,0,10,0" VerticalAlignment="Center"/>
          <StackPanel Grid.Column="1" VerticalAlignment="Center">
            <TextBlock Text="GoblinGPS" FontSize="15" FontWeight="Bold" Foreground="#F5A623"/>
            <TextBlock Text="Leveling, Gold, Talents &amp; Arrow" FontSize="11" Foreground="#8F96A8" Margin="0,2,0,6"/>
            <TextBlock x:Name="LblGpsLocal" Text="Installed: -" FontSize="12" Foreground="#EAEDF4"/>
            <TextBlock x:Name="LblGpsRemote" Text="GitHub Latest: -" FontSize="12" Foreground="#38D972" Margin="0,2,0,0"/>
          </StackPanel>
        </Grid>
      </Border>

      <Border Grid.Column="2" Background="#181B24" BorderBrush="#2B3040" BorderThickness="1" Padding="12" CornerRadius="4">
        <Grid>
          <Grid.ColumnDefinitions>
            <ColumnDefinition Width="Auto"/>
            <ColumnDefinition Width="*"/>
          </Grid.ColumnDefinitions>
          <Image x:Name="ImgGpLogo" Grid.Column="0" Width="62" Height="62" Margin="0,0,10,0" VerticalAlignment="Center"/>
          <StackPanel Grid.Column="1" VerticalAlignment="Center">
            <TextBlock Text="GoblinPi" FontSize="15" FontWeight="Bold" Foreground="#F5A623"/>
            <TextBlock Text="Everyone wants a piece of the Pi." FontSize="11" Foreground="#8F96A8" Margin="0,2,0,6"/>
            <TextBlock x:Name="LblGpLocal" Text="Installed: -" FontSize="12" Foreground="#EAEDF4"/>
            <TextBlock x:Name="LblGpRemote" Text="GitHub Latest: -" FontSize="12" Foreground="#38D972" Margin="0,2,0,0"/>
          </StackPanel>
        </Grid>
      </Border>
    </Grid>

    <!-- Primary Action Buttons -->
    <Grid Grid.Row="3" Margin="0,0,0,12">
      <Grid.ColumnDefinitions>
        <ColumnDefinition Width="*"/>
        <ColumnDefinition Width="10"/>
        <ColumnDefinition Width="*"/>
      </Grid.ColumnDefinitions>
      <Button x:Name="BtnUpdateAll" Grid.Column="0" Content="Update Both Addons from GitHub" Style="{StaticResource GoldBtn}" Height="36"/>
      <Button x:Name="BtnSyncAH" Grid.Column="2" Content="Sync Live AH Prices (PriceData.lua)" Style="{StaticResource DarkBtn}" Height="36"/>
    </Grid>

    <!-- Live Log -->
    <Border Grid.Row="4" Background="#0D0F14" BorderBrush="#2B3040" BorderThickness="1" CornerRadius="4" Padding="8">
      <TextBox x:Name="TxtLog" IsReadOnly="True" VerticalScrollBarVisibility="Auto" TextWrapping="Wrap"
               Background="Transparent" Foreground="#C8D0E0" BorderThickness="0" FontFamily="Consolas" FontSize="11.5"/>
    </Border>

    <!-- Footer -->
    <DockPanel Grid.Row="5" Margin="0,10,0,0">
      <CheckBox x:Name="ChkAutoSync" Content="Auto-sync GoblinPi AH prices every 30 min (Windows Task)" Foreground="#C5CAD6" VerticalAlignment="Center"/>
      <TextBlock x:Name="LblStatus" Text="Ready." HorizontalAlignment="Right" Foreground="#8F96A8" VerticalAlignment="Center"/>
    </DockPanel>
  </Grid>
</Window>
"@

$Reader = New-Object System.Xml.XmlNodeReader $Xaml
$Window = [Windows.Markup.XamlReader]::Load($Reader)

$TxtAddonsDir = $Window.FindName("TxtAddonsDir")
$TxtRepo      = $Window.FindName("TxtRepo")
$TxtPiUrl     = $Window.FindName("TxtPiUrl")
$LblGpsLocal  = $Window.FindName("LblGpsLocal")
$LblGpsRemote = $Window.FindName("LblGpsRemote")
$LblGpLocal   = $Window.FindName("LblGpLocal")
$LblGpRemote  = $Window.FindName("LblGpRemote")
$TxtLog       = $Window.FindName("TxtLog")
$LblStatus    = $Window.FindName("LblStatus")
$ChkAutoSync  = $Window.FindName("ChkAutoSync")

$TxtAddonsDir.Text = $Config["wowAddonsDir"]
$TxtRepo.Text      = $Config["githubRepo"]
$TxtPiUrl.Text     = $Config["piServerUrl"]
$ChkAutoSync.IsChecked = [bool]$Config["autoSync"]

function Set-CardLogo($imgCtrl, $fileName) {
    $p = Join-Path $PSScriptRoot $fileName
    if (Test-Path $p) {
        try {
            $bmp = New-Object System.Windows.Media.Imaging.BitmapImage
            $bmp.BeginInit()
            $bmp.UriSource = New-Object System.Uri($p)
            $bmp.CacheOption = [System.Windows.Media.Imaging.BitmapCacheOption]::OnLoad
            $bmp.EndInit()
            $imgCtrl.Source = $bmp
        } catch {}
    }
}
Set-CardLogo ($Window.FindName("ImgGpsLogo")) "goblingps_logo.jpg"
Set-CardLogo ($Window.FindName("ImgGpLogo")) "goblinpi_logo.jpg"

function Write-Log($msg) {
    $ts = (Get-Date).ToString("HH:mm:ss")
    $TxtLog.AppendText("[$ts] $msg`r`n")
    $TxtLog.ScrollToEnd()
    $LblStatus.Text = $msg
    [System.Windows.Forms.Application]::DoEvents()
}

function Refresh-Versions($checkRemote) {
    $addons = $TxtAddonsDir.Text.Trim()
    $gpsLoc = Get-TocVersion $addons "GoblinGPS"
    $gpLoc  = Get-TocVersion $addons "GoblinPi"
    $LblGpsLocal.Text = "Installed: $gpsLoc"
    $LblGpLocal.Text  = "Installed: $gpLoc"
    if ($checkRemote) {
        $repo = $TxtRepo.Text.Trim()
        $branch = $Config["githubBranch"]
        Write-Log "Checking latest versions on GitHub ($repo)..."
        $gpsRem = Get-RemoteTocVersion $repo $branch "GoblinGPS/GoblinGPS.toc"
        $gpRem  = Get-RemoteTocVersion $repo $branch "GoblinPi/GoblinPi.toc"
        $LblGpsRemote.Text = "GitHub Latest: $gpsRem"
        $LblGpRemote.Text  = "GitHub Latest: $gpRem"
        Write-Log "GoblinGPS: $gpsLoc -> $gpsRem | GoblinPi: $gpLoc -> $gpRem"
    }
}

$Window.FindName("BtnBrowse").Add_Click({
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = "Select your WoW _forever_\Interface\AddOns folder"
    if (Test-Path $TxtAddonsDir.Text) { $dlg.SelectedPath = $TxtAddonsDir.Text }
    if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $TxtAddonsDir.Text = $dlg.SelectedPath
        $Config["wowAddonsDir"] = $dlg.SelectedPath
        Save-Config $Config
        Refresh-Versions $false
        Write-Log "Saved AddOns folder: $($dlg.SelectedPath)"
    }
})

$Window.FindName("BtnSaveCfg").Add_Click({
    $Config["wowAddonsDir"] = $TxtAddonsDir.Text.Trim()
    $Config["githubRepo"]   = $TxtRepo.Text.Trim()
    $Config["piServerUrl"]  = $TxtPiUrl.Text.Trim().TrimEnd("/")
    Save-Config $Config
    Refresh-Versions $false
    Write-Log "Settings saved."
})

$Window.FindName("BtnOpenWeb").Add_Click({
    $url = $TxtPiUrl.Text.Trim()
    if ($url -match "^https?://") { Start-Process $url }
})

$Window.FindName("BtnCheck").Add_Click({
    Refresh-Versions $true
})

$Window.FindName("BtnUpdateAll").Add_Click({
    $addonsDir = $TxtAddonsDir.Text.Trim()
    $repo = $TxtRepo.Text.Trim()
    $branch = $Config["githubBranch"]
    if ([string]::IsNullOrWhiteSpace($addonsDir) -or -not (Test-Path $addonsDir)) {
        Write-Log "ERROR: Please select a valid WoW AddOns folder first."
        return
    }
    $Config["wowAddonsDir"] = $addonsDir
    $Config["githubRepo"]   = $repo
    Save-Config $Config

    $tmpDir = Join-Path $env:TEMP ("GoblinUpdater_" + [Guid]::NewGuid().ToString("N"))
    $zipPath = Join-Path $tmpDir "repo.zip"
    try {
        New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $zipUrl = "https://github.com/$repo/archive/refs/heads/$branch.zip"
        Write-Log "Downloading $zipUrl ..."
        Invoke-WebRequest -Uri $zipUrl -OutFile $zipPath -UseBasicParsing -TimeoutSec 60

        Write-Log "Extracting archive..."
        [System.IO.Compression.ZipFile]::ExtractToDirectory($zipPath, $tmpDir)
        $rootDir = Get-ChildItem -Path $tmpDir -Directory | Select-Object -First 1
        if (-not $rootDir) { throw "Archive extracted empty." }

        # Clean up legacy ForeverGuide folder if migrating to GoblinGPS (SavedVariables stay intact)
        $legacyFg = Join-Path $addonsDir "ForeverGuide"
        if (Test-Path $legacyFg) {
            Remove-Item -Path $legacyFg -Recurse -Force -ErrorAction SilentlyContinue
            Write-Log "Cleaned up legacy ForeverGuide folder (migrated to GoblinGPS)."
        }

        foreach ($addon in @("GoblinGPS", "GoblinPi")) {
            $src = Join-Path $rootDir.FullName $addon
            if (Test-Path $src) {
                $dst = Join-Path $addonsDir $addon
                $savedPriceData = $null
                if ($addon -eq "GoblinPi") {
                    $pd = Join-Path $dst "PriceData.lua"
                    if (Test-Path $pd) {
                        $savedPriceData = Join-Path $tmpDir "PriceData_backup.lua"
                        Copy-Item -Path $pd -Destination $savedPriceData -Force
                    }
                }
                if (-not (Test-Path $dst)) { New-Item -ItemType Directory -Path $dst -Force | Out-Null }
                Copy-Item -Path (Join-Path $src "*") -Destination $dst -Recurse -Force
                if ($savedPriceData -and (Test-Path $savedPriceData)) {
                    Copy-Item -Path $savedPriceData -Destination (Join-Path $dst "PriceData.lua") -Force
                }
                Write-Log "Updated $addon -> $dst"
            }
        }
        Refresh-Versions $true
        Write-Log "Done! Run /reload (or restart WoW if new files were added)."
    } catch {
        Write-Log "UPDATE FAILED: $($_.Exception.Message)"
    } finally {
        if (Test-Path $tmpDir) { Remove-Item -Path $tmpDir -Recurse -Force -ErrorAction SilentlyContinue }
    }
})

$Window.FindName("BtnSyncAH").Add_Click({
    $addonsDir = $TxtAddonsDir.Text.Trim()
    $piUrl = $TxtPiUrl.Text.Trim().TrimEnd("/")
    if ([string]::IsNullOrWhiteSpace($addonsDir) -or -not (Test-Path $addonsDir)) {
        Write-Log "ERROR: Please select a valid WoW AddOns folder first."
        return
    }
    $Config["piServerUrl"] = $piUrl
    Save-Config $Config

    $gpDir = Join-Path $addonsDir "GoblinPi"
    if (-not (Test-Path $gpDir)) { New-Item -ItemType Directory -Path $gpDir -Force | Out-Null }
    $outFile = Join-Path $gpDir "PriceData.lua"
    try {
        Write-Log "Downloading live PriceData.lua from $piUrl ..."
        Invoke-WebRequest -Uri "$piUrl/api/export/PriceData.lua" -OutFile $outFile -UseBasicParsing -TimeoutSec 30
        $kb = [math]::Round(((Get-Item $outFile).Length / 1024), 1)
        Write-Log "Synced PriceData.lua ($kb KB) -> $outFile (run /reload in WoW!)"
    } catch {
        Write-Log "SYNC FAILED: $($_.Exception.Message) - Is Tailscale connected?"
    }
})

$ChkAutoSync.Add_Click({
    $enabled = [bool]$ChkAutoSync.IsChecked
    $Config["autoSync"] = $enabled
    Save-Config $Config
    $taskName = "GoblinSuite_GoblinPi_Sync"
    if ($enabled) {
        $piUrl = $TxtPiUrl.Text.Trim().TrimEnd("/")
        $outFile = Join-Path (Join-Path $TxtAddonsDir.Text.Trim() "GoblinPi") "PriceData.lua"
        $syncScript = Join-Path $AppDir "sync_task.ps1"
        $scriptBody = "Invoke-WebRequest -Uri '$piUrl/api/export/PriceData.lua' -OutFile '$outFile' -UseBasicParsing -TimeoutSec 30"
        [System.IO.File]::WriteAllText($syncScript, $scriptBody, [System.Text.Encoding]::ASCII)
        $tr = "powershell.exe -WindowStyle Hidden -NoProfile -ExecutionPolicy Bypass -File `"$syncScript`""
        & schtasks.exe /Create /TN $taskName /TR $tr /SC MINUTE /MO 30 /F | Out-Null
        Write-Log "Enabled 30-minute background AH auto-sync."
    } else {
        & schtasks.exe /Delete /TN $taskName /F 2>$null | Out-Null
        Write-Log "Disabled background AH auto-sync."
    }
})

Refresh-Versions $false
Write-Log "GoblinSuite Updater ready. Click 'Update Both Addons' or 'Sync Live AH Prices'."
$Window.ShowDialog() | Out-Null
