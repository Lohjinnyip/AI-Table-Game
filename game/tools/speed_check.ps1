<#
Speed check on the real table: is play smooth (57 fps, no hitches)?

It builds a copy of the game with tools\speed_probe.gd added, installs it on the table (old copy uninstalled first),
lets the probe open each world with each player count and play along (a card dragged every 1.2 s), prints a table,
then puts the real game back (builds\ai-table-game.apk, if there is one). The real game folder is not changed.

From the AI-Table-Game folder:
  powershell -ExecutionPolicy Bypass -File game\tools\speed_check.ps1                       # every world, 1 and 4 players (~10 min)
  powershell -ExecutionPolicy Bypass -File game\tools\speed_check.ps1 -Worlds next,make     # just these worlds (ids in scripts\menu.gd)
  powershell -ExecutionPolicy Bypass -File game\tools\speed_check.ps1 -Worlds next -Players 1,2,3,4 -Level 3
  powershell -ExecutionPolicy Bypass -File game\tools\speed_check.ps1 -Worlds free -Play pour -Seconds 22
      # the sand tray's heaviest water: a long groove, the can pouring along it, the other kids drawing

Reading the table: "held" is while a card is being dragged, "idle" the rest, "demo" while the "How to play" demo makes
kids' touches wait (the ghost hand plays; each case still measures the full time of kids' play after it). 57 fps is
the most the screen shows.
"slow" counts frames that missed a refresh (over 26 ms). The first 3 s of each case and 2 s after a stage change are
not counted (the user's rule: a hitch is fine while loading or changing stage, never during play). A case is "ok" at
56.5 fps or more (held, idle and demo) with at most 3 slow frames in all. For each slow frame the full log says how many new pictures were made
and how long the game's code took (script_ms): high script_ms points at game code or drawing, a low one at the GPU.
Why not the PC: GDScript runs about 12x slower on the table, and its GPU is far weaker.
#>
param(
    [string[]]$Worlds = @(),
    [string[]]$Players = @("1", "4"),
    [int]$Level = 1,
    [int]$Seconds = 16,
    [string]$Play = "",
    [string]$Table = "192.168.100.213:5555",
    [switch]$KeepProbeInstalled
)
$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "table_common.ps1")
$game = Split-Path -Parent $PSScriptRoot
$root = Split-Path -Parent $game
$Worlds = @($Worlds | ForEach-Object { $_ -split "," } | Where-Object { $_ -ne "" })
$Players = @($Players | ForEach-Object { "$_" -split "," } | Where-Object { $_ -ne "" } | ForEach-Object { [int]$_ })

# The world ids, from the menu.
$known = @([regex]::Matches([IO.File]::ReadAllText((Join-Path $game "scripts\menu.gd")), '\{"id": "([a-z0-9_]+)", "scene"') |
    ForEach-Object { $_.Groups[1].Value }) + @("menu_ai", "menu_jawi")   # the menu itself (only when named)
foreach ($w in $Worlds) {
    if ($known -notcontains $w) { Write-Host "No world '$w'. Worlds: $($known -join ', ')" -ForegroundColor Red; exit 1 }
}
$menuCount = @($Worlds | Where-Object { $_ -like "menu_*" }).Count   # a menu is measured once (1 player)
$worldCount = if ($Worlds.Count -gt 0) { $Worlds.Count - $menuCount } else { $known.Count - 2 }
$cases = $worldCount * $Players.Count + $menuCount

$work = Join-Path $env:TEMP ("ai-table-speed-check-" + (Get-Date -Format "yyyyMMdd-HHmmss"))
try {
    # 1. A copy of the game with the probe as an autoload, set up from the options.
    Write-Host "Copying the game to $work ..."
    Copy-Item -Recurse -Path $game -Destination $work
    $probe = [IO.File]::ReadAllText((Join-Path $PSScriptRoot "speed_probe.gd"))
    $wl = ($Worlds | ForEach-Object { '"' + $_ + '"' }) -join ", "
    $probe = $probe -replace '(?m)^const WORLDS := \[\]', "const WORLDS := [$wl]"
    $probe = $probe -replace '(?m)^const PLAYERS := \[[^\]]*\]', ("const PLAYERS := [" + ($Players -join ", ") + "]")
    $probe = $probe -replace '(?m)^const LEVEL := \d+', "const LEVEL := $Level"
    $probe = $probe -replace '(?m)^const SECONDS := [\d.]+', "const SECONDS := $Seconds.0"
    $probe = $probe -replace '(?m)^const PLAY := ""', "const PLAY := `"$Play`""
    [IO.File]::WriteAllText((Join-Path $work "speed_probe.gd"), $probe)
    [IO.File]::AppendAllText((Join-Path $work "project.godot"), "`n[autoload]`n`nSpeedProbe=`"*res://speed_probe.gd`"`n")

    # 2. Build it and install it (the old copy is uninstalled first).
    $apk = Join-Path $work "speed-check.apk"
    Build-Release $work $apk (Join-Path $work "logs")
    $adb = Find-Adb
    Install-OnTable $apk $Table
    & $adb -s $Table logcat -c
    Start-Game $Table

    # 3. Wait for the probe to finish.
    $limit = (Get-Date).AddSeconds($cases * ($Seconds + 35) + 120)   # + up to 30 s of demo a case
    Write-Host "Measuring $cases cases ($Seconds s each, about $([math]::Ceiling($cases * ($Seconds + 12) / 60)) min with the demos). Don't touch the table."
    $lines = @()
    while ((Get-Date) -lt $limit) {
        Start-Sleep -Seconds 10
        try { Connect-Table $Table } catch { Write-Host "(table not answering, trying again)"; continue }
        $lines = @(& $adb -s $Table logcat -d -s godot | Where-Object { $_ -match "SPEED |SCRIPT ERROR" })
        $done = @($lines | Where-Object { $_ -match "SPEED RESULT" }).Count
        Write-Host "  $done of $cases done"
        if ($lines -match "SPEED done") { break }
    }
    $lines = @($lines | ForEach-Object { $_ -replace '^.*?(SPEED |SCRIPT ERROR)', '$1' })
    $out = Join-Path $root "builds\speed-check-latest.txt"
    [IO.File]::WriteAllLines($out, [string[]]$lines)

    # 4. The table.
    $rows = foreach ($l in $lines) {
        if ($l -match '^SPEED RESULT (\S+(?: \d+p)?) held_fps=(\S+) idle_fps=(\S+) slow_held=(\d+) slow_idle=(\d+) demo_fps=(\S+) slow_demo=(\d+) stage=(\S+)(?: note=(\S+))?') {
            $h = $Matches[2]; $i = $Matches[3]; $d = $Matches[6]
            $slow = [int]$Matches[4] + [int]$Matches[5] + [int]$Matches[7]
            $fpsOk = (@($h, $i, $d) | Where-Object { $_ -ne "-" -and [double]$_ -lt 56.5 }).Count -eq 0
            [pscustomobject]@{
                case = $Matches[1]; stage = $Matches[8]; held = $h; idle = $i; demo = $d; slow_held = [int]$Matches[4]
                slow_idle = [int]$Matches[5]; slow_demo = [int]$Matches[7]
                result = $(if ($fpsOk -and $slow -le 3) { "ok" } else { "CHECK" }); note = $Matches[9]
            }
        }
    }
    $rows | Format-Table -AutoSize | Out-Host
    $errors = @($lines | Where-Object { $_ -match "SCRIPT ERROR" })
    if ($errors.Count -gt 0) { Write-Warning "$($errors.Count) script errors while playing (see $out)" }
    if (-not ($lines -match "SPEED done")) { Write-Warning "The probe didn't finish in time: results are partial." }
    Write-Host "Full log (every slow frame, stage changes): $out"
} catch {
    Write-Host "Stopped: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "The copy is kept for a look: $work"
    $work = $null
} finally {
    # 5. The real game back on the table.
    if (-not $KeepProbeInstalled) {
        $real = Join-Path $root "builds\ai-table-game.apk"
        if (Test-Path $real) {
            Write-Host "Putting the real game back on the table..."
            try { Install-OnTable $real $Table } catch { Write-Warning "Couldn't put the real game back: $($_.Exception.Message)" }
        } else {
            Write-Warning "No builds\ai-table-game.apk: the speed-check copy stays on the table. Run install_on_table.ps1."
        }
    }
    if ($work -and (Test-Path $work)) { Remove-Item -Recurse -Force $work }
}
