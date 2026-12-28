<#
Builds the game as a release APK (builds\ai-table-game.apk) and installs it on the table: uninstalls the old copy
first, installs the new one, puts the home-screen icon back and starts the game.

From the AI-Table-Game folder:
  powershell -ExecutionPolicy Bypass -File game\tools\install_on_table.ps1
  powershell -ExecutionPolicy Bypass -File game\tools\install_on_table.ps1 -NoBuild    # install the APK as it is
The table's address can be changed with -Table 192.168.x.x:5555 (wireless debugging must be on).
#>
param(
    [switch]$NoBuild,
    [string]$Table = "192.168.100.213:5555"
)
$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "table_common.ps1")
$game = Split-Path -Parent $PSScriptRoot
$root = Split-Path -Parent $game
$apk = Join-Path $root "builds\ai-table-game.apk"
try {
    if (-not $NoBuild) { Build-Release $game $apk (Join-Path $env:TEMP "ai-table-build-logs") }
    Install-OnTable $apk $Table
    Start-Game $Table
    Write-Host "Done."
} catch {
    Write-Host "Stopped: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
