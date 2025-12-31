# Doclayer Windows Shell Extension

## Download

**Pre-built installer available at:** https://github.com/doclayer/shell-extensions/releases

Download `DoclayerSetup-X.Y.Z.exe` and run as Administrator.

---

This directory contains the Windows Shell Extension for Doclayer integration with Windows Explorer.

## Features

- **Context Menu Integration**: Right-click menu with Doclayer actions (Analyze, Ask, Export)
- **Icon Overlays**: Processing status badges on files (processing spinner, completed checkmark, failed warning)
- **Gatekeeper Dialog**: Native confirmation dialog before browser OAuth
- **Menu State Awareness**: Shows different menu items based on authentication state

## Prerequisites

- Visual Studio 2022 with .NET Desktop Development workload
- .NET 8.0 SDK
- Windows 10/11 SDK

## Project Structure

```
windows-shell-extension/
  DoclayerShellExtension/
    DoclayerShellExtension.csproj     # Project file
    ContextMenuHandler.cs              # IContextMenu implementation
    IconOverlayHandler.cs              # IShellIconOverlayIdentifier
    GatekeeperDialog.xaml             # WPF dialog for auth confirmation
    GatekeeperDialog.xaml.cs
    DoclayerLocalClient.cs            # Client for local status DB
    ShellExtensionRegistrar.cs        # COM registration helper
    Properties/
      AssemblyInfo.cs
  Installer/
    DoclayerShellInstaller.iss        # Inno Setup script
  Assets/
    doclayer-icon.ico
    badge-processing.ico
    badge-completed.ico
    badge-failed.ico
```

## Building

```powershell
cd windows-shell-extension/DoclayerShellExtension
dotnet build -c Release
```

## Installation

1. Build the shell extension
2. Register the COM components (run as Administrator):
   ```powershell
   regsvr32 DoclayerShellExtension.dll
   ```
3. Restart Windows Explorer

## Debugging

Shell extensions are loaded by explorer.exe, so debugging requires:
1. Attach Visual Studio to explorer.exe process
2. Or use logging to `%LOCALAPPDATA%\Doclayer\shell-extension.log`

## Uninstallation

```powershell
regsvr32 /u DoclayerShellExtension.dll
```

## Development Notes

- Shell extensions run in the explorer.exe process - crashes affect the system
- Icon overlays are limited to 15 total in Windows - priority matters
- Context menu extensions should be fast (<100ms) to avoid UI lag
- Use local SQLite database for status queries (no network calls in explorer)
