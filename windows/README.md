# Windows 10/11 compatibility and LAN modernization

This work targets the GOG Gold Edition identified by the repository shortcut. All changes are isolated on the `windows-modernization` branch; the original `main` branch is left untouched.

## Important discovery: native LAN already exists

The original Starfleet Command manual documents **Direct TCP/IP multiplayer** using DirectPlay 6.1a over UDP. It supports up to six players, host-created sessions, LAN discovery without manually entering a host IP on a correctly configured LAN, and these UDP ports:

- UDP 47624 — session enumeration/discovery
- UDP 2300–2400 — inbound/outbound game traffic

The manual separately documents IPX Local. The retired MPlayer.com service is a different connection option; it is not required for the documented Direct TCP/IP LAN mode. Therefore the first LAN goal is to restore the game's native DirectPlay path, not invent a replacement server or rewrite multiplayer.

## Scripts

- `Launch-StarfleetCommand.ps1` — locates and launches `sfc.exe` with the game directory as working directory.
- `Diagnose-StarfleetCommand.ps1` — records Windows, executable, version, selected DLL, and environment details. Read-only.
- `Apply-CompatibilityFix.ps1` — backs up `sfc.ini` and applies the documented Windows 10+ mouse settings `[Mouse] async=0` and `hwblit=1`. Supports `-WhatIf`.
- `Enable-LegacyDirectPlay.ps1` — opt-in enablement of the Windows DirectPlay optional component. Requires elevated PowerShell.
- `Configure-LanFirewall.ps1` — opt-in inbound UDP firewall rule for ports 47624 and 2300–2400 on the **Private** profile only. Requires elevated PowerShell. Supports `-Remove`.

## Use

Run from this folder in PowerShell:

```powershell
.\Diagnose-StarfleetCommand.ps1 -GamePath "C:\GOG Games\Star Trek - Starfleet Command"
.\Apply-CompatibilityFix.ps1 -GamePath "C:\GOG Games\Star Trek - Starfleet Command"
```

For LAN troubleshooting, on each Windows PC:

```powershell
.\Enable-LegacyDirectPlay.ps1
.\Configure-LanFirewall.ps1
```

Then use the game's Multiplayer > Direct TCP/IP option. One player hosts; the others join the discovered session. Keep Windows network profile set to **Private** on the trusted home LAN. Do not enable the rule on Public networks.

To remove the firewall rule:

```powershell
.\Configure-LanFirewall.ps1 -Remove
```

## Evidence and limits

The repository contains a Windows shortcut and manuals, but not the actual game executable, full game folder, or proprietary runtime DLLs. The shortcut identifies `sfc.exe` and `goggame-1429172763.dll`; it does not contain those files.

These changes are groundwork based on documented game behavior. They have not yet been runtime-tested against the installed game or across two Windows PCs. We must inspect the actual install, verify the game version and DirectPlay components, and run a host/join test before calling LAN playable. Do not infer success from a script completing.

## Preservation policy

- Keep the original game files intact; make backups before configuration changes.
- Do not overwrite or patch the original game during diagnosis.
- Keep experiments in a separate copy.
- Do not commit commercial game executables, proprietary DLLs, music, art, or other copyrighted assets to this public repository.
- Commit original scripts, documentation, configuration templates, and legally distributable patches/tools only.

## Next test data

Run diagnostics against the installed GOG folder and share the generated report. For deeper compatibility and multiplayer analysis, the installed game's file listing, `sfc.ini`, crash logs, and selected DLL version details are needed. A private copy of the install can be inspected in the conversation; copyrighted game binaries should not be published in this repository.
