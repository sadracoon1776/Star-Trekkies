[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
param(
    [switch]$Remove
)
$ErrorActionPreference = 'Stop'
$ruleName = 'Starfleet Command - Legacy DirectPlay LAN (Private)'
if (-not ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Run this script from an elevated PowerShell window (Run as administrator).'
}
if ($Remove) {
    $existing = Get-NetFirewallRule -DisplayName $ruleName -ErrorAction SilentlyContinue
    if ($existing -and $PSCmdlet.ShouldProcess($ruleName, 'Remove firewall rule')) {
        $existing | Remove-NetFirewallRule
        Write-Host 'LAN firewall rule removed.' -ForegroundColor Green
    } else {
        Write-Host 'No matching LAN firewall rule exists.'
    }
    exit 0
}
$existing = Get-NetFirewallRule -DisplayName $ruleName -ErrorAction SilentlyContinue
if ($existing) {
    Write-Host 'The Starfleet Command LAN firewall rule already exists.' -ForegroundColor Green
    exit 0
}
$ports = '47624,2300-2400'
if ($PSCmdlet.ShouldProcess($ruleName, "Allow inbound UDP $ports on Private networks only")) {
    New-NetFirewallRule -DisplayName $ruleName -Direction Inbound -Action Allow -Protocol UDP -LocalPort $ports -Profile Private -Enabled True | Out-Null
    Write-Host 'Created a Private-profile-only inbound UDP rule for DirectPlay discovery/game traffic.' -ForegroundColor Green
    Write-Host 'No Public-profile access was enabled. Remove it with: .\Configure-LanFirewall.ps1 -Remove'
}
