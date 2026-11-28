[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
param()
$ErrorActionPreference = 'Stop'
$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Run this script from an elevated PowerShell window (Run as administrator).'
}
$feature = Get-WindowsOptionalFeature -Online -FeatureName DirectPlay -ErrorAction Stop
if ($feature.State -eq 'Enabled') {
    Write-Host 'Windows DirectPlay legacy component is already enabled.' -ForegroundColor Green
    exit 0
}
if ($PSCmdlet.ShouldProcess('Windows optional feature DirectPlay', 'Enable legacy DirectPlay component')) {
    Enable-WindowsOptionalFeature -Online -FeatureName DirectPlay -All -NoRestart
    Write-Host 'DirectPlay enablement requested. Restart Windows if DISM reports that one is required.' -ForegroundColor Green
}
