# optimize.ps1 - CS2 Gaming Zone Optimizer (internal helper, run by the .bat launchers)
# Detects Steam, copies autoexec.cfg, applies power/TCP/GameDVR/Defender tweaks.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File optimize.ps1 [-DisableVBS]
param([switch]$DisableVBS)

$ErrorActionPreference = 'SilentlyContinue'
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$src = Join-Path $scriptDir 'autoexec.cfg'
$script:report = @()

function Add-Report([string]$m) { $script:report += $m; Write-Host $m }

Add-Report '=============================================='
Add-Report ' CS2 GAMING ZONE OPTIMIZER'
Add-Report (" Detected OS: " + (Get-CimInstance Win32_OperatingSystem).Caption)
Add-Report '=============================================='

# ---------- 1) Locate Steam ----------
$steam = $null
foreach ($key in @('HKLM:\SOFTWARE\WOW6432Node\Valve\Steam', 'HKLM:\SOFTWARE\Valve\Steam', 'HKCU:\SOFTWARE\Valve\Steam')) {
    try { $p = (Get-ItemProperty -Path $key -Name InstallPath).InstallPath } catch { $p = $null }
    if ($p -and (Test-Path (Join-Path $p 'steam.exe'))) { $steam = $p; break }
}
if (-not $steam) {
    foreach ($drive in (Get-PSDrive -PSProvider FileSystem)) {
        foreach ($sub in @('Steam', 'Program Files (x86)\Steam', 'SteamLibrary', 'Games\Steam')) {
            $cand = Join-Path $drive.Root $sub
            if (Test-Path (Join-Path $cand 'steam.exe')) { $steam = $cand; break }
        }
        if ($steam) { break }
    }
}
if (-not $steam) { $steam = 'C:\Program Files (x86)\Steam' }
Add-Report (" Steam: " + $steam)

# ---------- 2) Find CS2 cfg folder across all Steam libraries ----------
$cs2Cfg = $null
$libs = @($steam)
$lf = Join-Path $steam 'steamapps\libraryfolders.vdf'
if (Test-Path $lf) {
    Get-Content $lf | ForEach-Object {
        $m = [regex]::Match($_, '"path"\s+"([^"]+)"')
        if ($m.Success) { $libs += $m.Groups[1].Value }
    }
}
foreach ($lib in $libs) {
    $cand = Join-Path $lib 'steamapps\common\Counter-Strike Global Offensive\game\csgo\cfg'
    if (Test-Path $cand) { $cs2Cfg = $cand; break }
}

# ---------- 3) Copy autoexec into the game cfg folder ----------
if ($cs2Cfg -and (Test-Path $src)) {
    Copy-Item $src (Join-Path $cs2Cfg 'autoexec.cfg') -Force
    Add-Report (" autoexec -> game cfg: " + $cs2Cfg)
} elseif ($cs2Cfg) {
    Add-Report ' WARNING: autoexec.cfg missing next to this script.'
} else {
    Add-Report ' WARNING: CS2 game folder not found. Steam may be installed elsewhere.'
}

# ---------- 4) Copy autoexec into cloud-synced per-account folders ----------
$ud = Join-Path $steam 'userdata'
if (Test-Path $ud) {
    Get-ChildItem $ud -Directory | ForEach-Object {
        $cfg = Join-Path $_.FullName '730\local\cfg'
        if ((Test-Path $cfg) -and (Test-Path $src)) {
            Copy-Item $src (Join-Path $cfg 'autoexec.cfg') -Force
            Add-Report (" autoexec -> cloud-sync: " + $cfg)
        }
    }
}

# ---------- 5) Set +exec autoexec.cfg launch option (Steam must be closed) ----------
if (Get-Process steam -ErrorAction SilentlyContinue) {
    Add-Report ' Steam is RUNNING - skipped launch option. Close Steam and rerun to set +exec.'
} elseif (Test-Path $ud) {
    $set = 0
    Get-ChildItem $ud -Directory | ForEach-Object {
        $vdf = Join-Path $_.FullName 'config\localconfig.vdf'
        if (-not (Test-Path $vdf)) { return }
        $lines = [System.IO.File]::ReadAllLines($vdf)
        $appsIdx = -1
        for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -match '"apps"\s*$') { $appsIdx = $i; break } }
        if ($appsIdx -lt 0) { return }
        $b730 = -1
        for ($i = $appsIdx; $i -lt $lines.Count; $i++) { if ($lines[$i] -match '"730"\s*$') { $b730 = $i; break } }
        if ($b730 -lt 0) { return }
        $depth = 0; $endIdx = -1
        for ($i = $b730; $i -lt $lines.Count; $i++) {
            $l = $lines[$i]
            $depth += ([regex]::Matches($l, '\{')).Count - ([regex]::Matches($l, '\}')).Count
            if ($depth -le 0) { $endIdx = $i; break }
        }
        if ($endIdx -lt 0) { return }
        $block = $lines[$b730..$endIdx] -join "`n"
        if ($block -notmatch '"LaunchOptions"') {
            $out = New-Object System.Collections.Generic.List[string]
            for ($i = 0; $i -le $b730; $i++) { $out.Add($lines[$i]) }
            $out.Add("`t`t`t`t`t`"LaunchOptions`" `"+exec autoexec.cfg`"")
            for ($i = $b730 + 1; $i -lt $lines.Count; $i++) { $out.Add($lines[$i]) }
            [System.IO.File]::WriteAllLines($vdf, $out)
            Add-Report (" +exec launch option set: " + $vdf)
            $set++
        }
    }
    if ($set -eq 0) { Add-Report ' Launch option: already set or no CS2 entry found.' }
} else {
    Add-Report ' userdata folder not found - launch option skipped.'
}

# ---------- 6) Power plan ----------
Add-Report '-- Power --'
$hp = '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c'
powercfg /setactive $hp 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) {
    $dup = (powercfg /duplicatescheme $hp 2>&1) | Select-String -Pattern '([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})'
    if ($dup) { powercfg /setactive $dup.Matches[0].Value 2>&1 | Out-Null }
}
powercfg /setacvalueindex SCHEME_CURRENT 54533251-82be-4824-96c1-47b60b740d00 893dee8e-2bef-41e0-89c6-b55d0929964c 100 2>&1 | Out-Null
powercfg /setacvalueindex SCHEME_CURRENT 54533251-82be-4824-96c1-47b60b740d00 bc5038f7-23e0-4960-96da-33abaf5935ec 100 2>&1 | Out-Null
powercfg /setactive SCHEME_CURRENT 2>&1 | Out-Null
Add-Report ' High Performance plan + CPU min/max 100%.'

# ---------- 7) TCP tuning (Nagle + delayed ACK off) on every interface ----------
$base = 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces'
$n = 0
Get-ChildItem $base | ForEach-Object {
    New-ItemProperty -Path $_.PSPath -Name TcpAckFrequency -PropertyType DWord -Value 1 -Force | Out-Null
    New-ItemProperty -Path $_.PSPath -Name TCPNoDelay -PropertyType DWord -Value 1 -Force | Out-Null
    New-ItemProperty -Path $_.PSPath -Name TcpDelAckTicks -PropertyType DWord -Value 0 -Force | Out-Null
    New-ItemProperty -Path $_.PSPath -Name TcpInitialRTT -PropertyType DWord -Value 1 -Force | Out-Null
    $n++
}
Add-Report (" TCP on $n interface(s): Nagle OFF, delayed ACK OFF (full effect after reboot).")

# ---------- 8) Game DVR / background recording off ----------
New-Item -Path 'HKCU:\System\GameConfigStore' -Force | Out-Null
Set-ItemProperty -Path 'HKCU:\System\GameConfigStore' -Name GameDVR_Enabled -Value 0 -Type DWord
Set-ItemProperty -Path 'HKCU:\System\GameConfigStore' -Name GameDVR_FSEBehaviorMode -Value 2 -Type DWord
New-Item -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR' -Force | Out-Null
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR' -Name AppCaptureEnabled -Value 0 -Type DWord
New-Item -Path 'HKCU:\Software\Microsoft\GameBar' -Force | Out-Null
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\GameBar' -Name AutoGameModeEnabled -Value 0 -Type DWord
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\GameBar' -Name AllowAutoGameMode -Value 0 -Type DWord
Add-Report ' Game DVR / background recording: OFF.'

# ---------- 9) Defender exclusions for Steam + CS2 ----------
if ($cs2Cfg) {
    $cs2root = Split-Path (Split-Path (Split-Path $cs2Cfg))
    foreach ($p in @($steam, $cs2root)) {
        if (Test-Path $p) { Add-MpPreference -ExclusionPath $p -ErrorAction SilentlyContinue }
    }
    Add-Report ' Defender exclusions: Steam + CS2 added.'
}

# ---------- 10) VBS / Memory Integrity off (Win11 script only) ----------
if ($DisableVBS) {
    Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard' -Name EnableVirtualizationBasedSecurity -Value 0 -Type DWord
    $hvci = 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity'
    New-Item -Path $hvci -Force | Out-Null
    Set-ItemProperty -Path $hvci -Name Enabled -Value 0 -Type DWord
    Add-Report ' VBS / Memory Integrity: DISABLED (reboot required).'
}

Add-Report '=============================================='
Add-Report ' DONE. Reboot recommended for full effect.'
Add-Report ' If CS2 settings do not apply in-game, open console'
Add-Report ' and type:  exec autoexec.cfg'
Add-Report '=============================================='
