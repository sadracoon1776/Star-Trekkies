# Windows 10/11 compatibility work

These scripts are a non-invasive first step for the GOG release of Star Trek: Starfleet Command.

## Current contents
- `Launch-StarfleetCommand.ps1` locates `sfc.exe` in common GOG/Windows install locations and launches it with the game folder as its working directory.
- `Diagnose-StarfleetCommand.ps1` records Windows, executable, version, and selected DLL information. It does not change the game.

## Use
Run diagnostics from PowerShell:
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\Diagnose-StarfleetCommand.ps1 -GamePath "C:\GOG Games\Star Trek - Starfleet Command"
```
Launch:
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\Launch-StarfleetCommand.ps1 -GamePath "C:\GOG Games\Star Trek - Starfleet Command"
```
The parameter may be the installation directory or full path to `sfc.exe`.

## Important limits
The repository currently contains a Windows shortcut and reference manuals, but no game executable, game DLL collection, source code, or network implementation. The shortcut identifies `sfc.exe` and the GOG support library `goggame-1429172763.dll`.

A launcher does not repair graphics, audio, timing, or multiplayer. LAN support cannot responsibly be implemented until the original multiplayer protocol and dependencies are identified.

## Preservation policy
- Do not overwrite or patch the original game during diagnosis.
- Keep compatibility experiments in a separate copy.
- Do not commit commercial game executables, proprietary DLLs, music, art, or other copyrighted assets to this public repository.
- Commit original scripts, documentation, configuration templates, and legally distributable patches/tools only.

## Next evidence needed
Run the diagnostic script against the installed GOG folder and share the generated report. For deeper compatibility and multiplayer analysis, provide a ZIP of the installed game folder privately in the conversation, or at minimum its file listing and relevant crash logs.
