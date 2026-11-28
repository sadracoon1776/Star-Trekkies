[CmdletBinding()]
param(
    [string]$GamePath,
    [switch]$DiagnoseOnly
)
$ErrorActionPreference = 'Stop'
$exeName = 'sfc.exe'
function Find-GameExecutable {
    param([string]$Hint)
    $candidates = @()
    if ($Hint) {
        if (Test-Path -LiteralPath $Hint -PathType Leaf) { return (Resolve-Path -LiteralPath $Hint).Path }
        $candidates += (Join-Path $Hint $exeName)
    }
    $candidates += @(
        (Join-Path $PSScriptRoot '..\Star Trek Starfleet Command Gold Edition\sfc.exe'),
        (Join-Path $env:ProgramFiles 'GOG Games\Star Trek - Starfleet Command\sfc.exe'),
        (Join-Path \${env:ProgramFiles(x86)} 'GOG Games\Star Trek - Starfleet Command\sfc.exe'),
        (Join-Path $env:ProgramFiles 'Star Trek - Starfleet Command\sfc.exe'),
        (Join-Path \${env:ProgramFiles(x86)} 'Star Trek - Starfleet Command\sfc.exe'),
        (Join-Path $env:LOCALAPPDATA 'GOG.com\Games\Star Trek - Starfleet Command\sfc.exe')
    )
    foreach ($candidate in ($candidates | Select-Object -Unique)) {
        if ($candidate -and (Test-Path -LiteralPath $candidate -PathType Leaf)) { return (Resolve-Path -LiteralPath $candidate).Path }
    }
    $roots = @($env:ProgramFiles, \${env:ProgramFiles(x86)}, $env:LOCALAPPDATA) | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -Unique
    foreach ($root in $roots) {
        $found = Get-ChildItem -LiteralPath $root -Filter $exeName -File -Recurse -ErrorAction SilentlyContinue |
            Where-Object { $_.FullName -match 'Star Trek.*Starfleet Command|Starfleet Command' } | Select-Object -First 1
        if ($found) { return $found.FullName }
    }
    return $null
}
$exe = Find-GameExecutable -Hint $GamePath
if (-not $exe) {
    Write-Host ''
    Write-Host 'Starfleet Command executable (sfc.exe) was not found.' -ForegroundColor Yellow
    Write-Host 'Install the game, or pass its installation folder:'
    Write-Host '  .\Launch-StarfleetCommand.ps1 -GamePath "C:\GOG Games\Star Trek - Starfleet Command"'
    exit 2
}
$gameDir = Split-Path -Parent $exe
Write-Host "Game executable: $exe"
Write-Host "Working folder:  $gameDir"
if ($DiagnoseOnly) { Write-Host 'Diagnostic-only mode: game was not launched.'; exit 0 }
try {
    Start-Process -FilePath $exe -WorkingDirectory $gameDir
    Write-Host 'Launch request sent.'
} catch {
    Write-Error ("Windows could not start the game: " + $_.Exception.Message)
    exit 1
}
