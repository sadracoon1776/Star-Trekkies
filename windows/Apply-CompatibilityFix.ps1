[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
param([string]$GamePath)

$ErrorActionPreference = 'Stop'

function Resolve-GameDirectory {
    param([string]$Hint)
    if (-not $Hint) { $Hint = 'C:\GOG Games\Star Trek - Starfleet Command' }
    if (Test-Path -LiteralPath $Hint -PathType Leaf) {
        return (Split-Path -Parent (Resolve-Path -LiteralPath $Hint).Path)
    }
    if (Test-Path -LiteralPath $Hint -PathType Container) {
        return (Resolve-Path -LiteralPath $Hint).Path
    }
    throw "Game folder not found: $Hint"
}

function Get-TextEncoding {
    param([byte[]]$Bytes)
    if ($Bytes.Length -ge 3 -and $Bytes[0] -eq 0xEF -and $Bytes[1] -eq 0xBB -and $Bytes[2] -eq 0xBF) {
        return New-Object System.Text.UTF8Encoding($true)
    }
    if ($Bytes.Length -ge 2 -and $Bytes[0] -eq 0xFF -and $Bytes[1] -eq 0xFE) { return [System.Text.Encoding]::Unicode }
    if ($Bytes.Length -ge 2 -and $Bytes[0] -eq 0xFE -and $Bytes[1] -eq 0xFF) { return [System.Text.Encoding]::BigEndianUnicode }
    return [System.Text.Encoding]::Default
}

function Set-IniValue {
    param([string]$Text, [string]$Section, [string]$Key, [string]$Value)
    $lines = New-Object 'System.Collections.Generic.List[string]'
    foreach ($line in ($Text -split "\r?\n")) { [void]$lines.Add($line) }
    $sectionStart = -1
    $sectionEnd = $lines.Count
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match '^\s*\[([^\]]+)\]\s*(?:[;#].*)?$') {
            if ($sectionStart -ge 0) { $sectionEnd = $i; break }
            if ($Matches[1].Trim() -ieq $Section) { $sectionStart = $i }
        }
    }
    if ($sectionStart -lt 0) {
        if ($lines.Count -gt 0 -and $lines[$lines.Count - 1] -ne '') { [void]$lines.Add('') }
        [void]$lines.Add("[$Section]")
        [void]$lines.Add("$Key=$Value")
    } else {
        $keyIndex = -1
        for ($i = $sectionStart + 1; $i -lt $sectionEnd; $i++) {
            if ($lines[$i] -match ("^\s*" + [regex]::Escape($Key) + "\s*=")) { $keyIndex = $i; break }
        }
        if ($keyIndex -ge 0) { $lines[$keyIndex] = "$Key=$Value" }
        else { $lines.Insert($sectionEnd, "$Key=$Value") }
    }
    return ($lines -join [Environment]::NewLine)
}

$gameDir = Resolve-GameDirectory -Hint $GamePath
$iniPath = Join-Path $gameDir 'sfc.ini'
if (-not (Test-Path -LiteralPath $iniPath -PathType Leaf)) { throw "sfc.ini was not found in $gameDir. No files were changed." }

$originalBytes = [System.IO.File]::ReadAllBytes($iniPath)
$encoding = Get-TextEncoding -Bytes $originalBytes
$originalText = [System.IO.File]::ReadAllText($iniPath, $encoding)
$updatedText = Set-IniValue -Text $originalText -Section 'Mouse' -Key 'async' -Value '0'
$updatedText = Set-IniValue -Text $updatedText -Section 'Mouse' -Key 'hwblit' -Value '1'

if ($updatedText -ceq $originalText) {
    Write-Host 'Compatibility settings are already applied. No changes needed.' -ForegroundColor Green
    exit 0
}

$backupPath = "$iniPath.backup-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
if ($PSCmdlet.ShouldProcess($iniPath, 'Back up and set [Mouse] async=0, hwblit=1')) {
    [System.IO.File]::Copy($iniPath, $backupPath, $false)
    $writeEncoding = $encoding
    if ($encoding -is [System.Text.UTF8Encoding]) { $writeEncoding = New-Object System.Text.UTF8Encoding($false) }
    [System.IO.File]::WriteAllText($iniPath, $updatedText, $writeEncoding)
    Write-Host "Updated: $iniPath" -ForegroundColor Green
    Write-Host "Backup:  $backupPath"
    Write-Host 'Applied documented Windows 10+ mouse compatibility settings: async=0 and hwblit=1.'
}
