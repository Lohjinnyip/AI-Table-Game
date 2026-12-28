# Shared by install_on_table.ps1 and speed_check.ps1: find Godot and adb, build a release APK, install it on the table.
# Not run on its own (it is dot-sourced). Windows PowerShell 5.1.

$Pkg = "com.aitablegame.game"

function Find-Godot {
    if ($env:GODOT -and (Test-Path $env:GODOT)) { return $env:GODOT }
    $guess = Join-Path $env:USERPROFILE "Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe"
    if (Test-Path $guess) { return $guess }
    $cmd = Get-Command godot -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    throw "Can't find Godot 4.8. Set GODOT to the path of Godot_v4.8-stable_win64_console.exe and try again."
}

function Find-Adb {
    $guess = Join-Path $env:LOCALAPPDATA "Android\Sdk\platform-tools\adb.exe"
    if (Test-Path $guess) { return $guess }
    $cmd = Get-Command adb -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    throw "Can't find adb (Android SDK platform-tools)."
}

# Runs a program, its output into a log file; returns its exit code.
function Invoke-Logged([string]$Exe, [string[]]$ArgList, [string]$Log) {
    $quoted = $ArgList | ForEach-Object { if ($_ -match '\s') { '"' + $_ + '"' } else { $_ } }
    $p = Start-Process -FilePath $Exe -ArgumentList $quoted -NoNewWindow -Wait -PassThru `
        -RedirectStandardOutput $Log -RedirectStandardError "$Log.err"
    return $p.ExitCode
}

function Connect-Table([string]$Table) {
    $adb = Find-Adb
    for ($i = 0; $i -lt 3; $i++) {
        & $adb connect $Table | Out-Null   # (its "cannot connect" message also says "connected": check the list)
        $list = & $adb devices | Out-String
        if ($list -match ([regex]::Escape($Table) + "\s+device")) { return }
        Start-Sleep -Seconds 3
    }
    throw "Can't reach the table at $Table. Is wireless debugging on, and is this PC on the same Wi-Fi?"
}

# Exports the project in $ProjectDir as a signed release APK to $OutApk (an old APK there is replaced only if the
# export works). The key comes from game\.godot\export_credentials.cfg (see README, "Building for the table").
function Build-Release([string]$ProjectDir, [string]$OutApk, [string]$LogDir) {
    $godot = Find-Godot
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $OutApk) | Out-Null
    New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
    $tmp = [IO.Path]::ChangeExtension($OutApk, ".new.apk")
    if (Test-Path $tmp) { Remove-Item -Force $tmp }
    Write-Host "Building (release)... about a minute"
    Invoke-Logged $godot @("--headless", "--path", $ProjectDir, "--import") (Join-Path $LogDir "import.log") | Out-Null
    $log = Join-Path $LogDir "export.log"
    Invoke-Logged $godot @("--headless", "--path", $ProjectDir, "--export-release", "Android", $tmp) $log | Out-Null
    if (-not (Test-Path $tmp)) { throw "The build failed: see $log (and $log.err)" }
    $errs = Select-String -Path $log, "$log.err" -Pattern "SCRIPT ERROR|Parse Error|SHADER ERROR" -ErrorAction SilentlyContinue
    if ($errs) { Write-Warning "The build reported errors (see $log):"; $errs | Select-Object -First 5 | ForEach-Object { Write-Warning $_.Line } }
    Move-Item -Force $tmp $OutApk
    $idsig = "$tmp.idsig"
    if (Test-Path $idsig) { Move-Item -Force $idsig "$OutApk.idsig" }
    Write-Host "Built $OutApk"
}

# The user's standing rule: uninstall the old copy first, then install the new one. Then the home-screen icon is put
# back (uninstalling removes it) and the game is started.
function Install-OnTable([string]$Apk, [string]$Table) {
    $adb = Find-Adb
    if (-not (Test-Path $Apk)) { throw "No APK at $Apk" }
    Connect-Table $Table
    Write-Host "Uninstalling the old copy..."
    & $adb -s $Table uninstall $Pkg | Out-Host
    $ok = $false
    for ($i = 0; $i -lt 3; $i++) {   # the connection sometimes drops while the file copies: connect and try again
        Connect-Table $Table
        Write-Host "Installing $Apk ..."
        # --no-incremental: the incremental install failed 3 times in a row over Wi-Fi (28 Dec 2026); plain works.
        & $adb -s $Table install --no-incremental $Apk | Out-Host
        if ($LASTEXITCODE -eq 0) { $ok = $true; break }
        Start-Sleep -Seconds 3
    }
    if (-not $ok) { throw "Install failed three times." }
    # The icon script needs plain line endings on Android (git may have given it Windows ones).
    $sh = [IO.File]::ReadAllText((Join-Path $PSScriptRoot "home_icon.sh")) -replace "`r`n", "`n"
    $tmpSh = Join-Path $env:TEMP "ai_table_home_icon.sh"
    [IO.File]::WriteAllText($tmpSh, $sh)
    & $adb -s $Table push $tmpSh /data/local/tmp/home_icon.sh | Out-Null
    & $adb -s $Table shell sh /data/local/tmp/home_icon.sh $Pkg | Out-Host
    & $adb -s $Table shell input keyevent KEYCODE_HOME | Out-Null
    Start-Sleep -Seconds 2
}

function Start-Game([string]$Table) {
    $adb = Find-Adb
    & $adb -s $Table shell am start -n "$Pkg/com.godot.game.GodotAppLauncher" | Out-Null
    Write-Host "Started the game on the table."
}
