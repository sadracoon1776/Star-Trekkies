[CmdletBinding()]
param([string]$GamePath)
$ErrorActionPreference = 'Continue'
$exeName = 'sfc.exe'
$report = New-Object System.Collections.Generic.List[string]
function Add-Report([string]$Line) { $report.Add($Line); Write-Host $Line }
Add-Report 'Starfleet Command - Windows diagnostic report'
Add-Report ('Generated: ' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz'))
$os = Get-CimInstance Win32_OperatingSystem
Add-Report ('OS: ' + $os.Caption)
Add-Report ('Version: ' + [Environment]::OSVersion.VersionString)
Add-Report ('Architecture: ' + $os.OSArchitecture)
Add-Report ('PowerShell: ' + $PSVersionTable.PSVersion)
$candidates = @()
if ($GamePath) {
    if (Test-Path -LiteralPath $GamePath -PathType Leaf) { $candidates += (Resolve-Path -LiteralPath $GamePath).Path }
    else { $candidates += (Join-Path $GamePath $exeName) }
}
$candidates += @(
    (Join-Path $env:ProgramFiles 'GOG Games\Star Trek - Starfleet Command\sfc.exe'),
    (Join-Path ${env:ProgramFiles(x86)} 'GOG Games\Star Trek - Starfleet Command\sfc.exe')
)
$exe = $candidates | Where-Object { $_ -and (Test-Path -LiteralPath $_ -PathType Leaf) } | Select-Object -First 1
if ($exe) {
    $item = Get-Item -LiteralPath $exe
    Add-Report ('Executable: ' + $item.FullName)
    Add-Report ('Size: ' + $item.Length + ' bytes')
    Add-Report ('Modified: ' + $item.LastWriteTime)
    Add-Report ('File version: ' + $item.VersionInfo.FileVersion)
    Add-Report ('Product version: ' + $item.VersionInfo.ProductVersion)
    $dir = Split-Path -Parent $exe
    Add-Report ('Working directory: ' + $dir)
    foreach ($name in @('sfc.exe', 'Starfleet.exe', 'sfc.ini', 'goggame-1429172763.dll', 'ddraw.dll', 'd3d8.dll', 'd3d9.dll', 'dinput.dll', 'winmm.dll', 'dplay.dll', 'dpnet.dll')) {
        $path = Join-Path $dir $name
        $state = if (Test-Path -LiteralPath $path) { 'present' } else { 'not found' }
        Add-Report ($name + ': ' + $state)
    }
} else { Add-Report 'Executable sfc.exe: NOT FOUND in supplied/common GOG locations' }
try {
    $directPlay = Get-WindowsOptionalFeature -Online -FeatureName DirectPlay -ErrorAction Stop
    Add-Report ('Windows DirectPlay feature: ' + $directPlay.State)
} catch {
    Add-Report ('Windows DirectPlay feature: unable to query (' + $_.Exception.Message + ')')
}
try {
    foreach ($profile in (Get-NetConnectionProfile -ErrorAction Stop)) {
        Add-Report ('Network profile: ' + $profile.Name + ' / ' + $profile.NetworkCategory)
    }
} catch { Add-Report 'Network profiles: unable to query' }
Add-Report 'Documented DirectPlay UDP ports: 47624 and 2300-2400'
Add-Report ''
Add-Report 'This report is read-only. No compatibility flags or game files were changed.'
$outDir = Join-Path $PSScriptRoot 'reports'
New-Item -ItemType Directory -Path $outDir -Force | Out-Null
$outFile = Join-Path $outDir ('diagnostic-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '.txt')
$report | Set-Content -LiteralPath $outFile -Encoding UTF8
Write-Host ('Report saved to: ' + $outFile) -ForegroundColor Green
