# Doclayer macOS Finder Extension

This directory contains the macOS Finder Sync Extension for Doclayer integration.

## Download

**Pre-built DMG available at:** https://github.com/doclayer/shell-extensions/releases

Download `DoclayerFinder-X.Y.Z.dmg`, open it, and drag to Applications.

---

## Features

- **Context Menu Integration**: Right-click menu with Doclayer actions (Analyze, Ask, Export)
- **Icon Badges**: Processing status badges on files (spinning, checkmark, warning)
- **Gatekeeper Dialog**: Native confirmation dialog before browser OAuth
- **Menu State Awareness**: Shows different menu items based on authentication state

## Prerequisites

- Xcode 15+ with Command Line Tools
- macOS 13.0+ (Ventura or later)
- Apple Developer Account (for code signing)

## Project Structure

```
macos-finder-extension/
  DoclayerFinder/
    DoclayerFinder.xcodeproj/
    DoclayerFinder/
      AppDelegate.swift           # Main app (container for extension)
      DoclayerFinderSync/
        FinderSync.swift          # Finder Sync Extension
        Info.plist
      DoclayerLocalClient.swift   # SQLite client for status
      GatekeeperDialog.swift      # Confirmation dialog
    Assets.xcassets/
      AppIcon.appiconset/
      badge-processing.imageset/
      badge-completed.imageset/
      badge-failed.imageset/
```

## Building

```bash
cd macos-finder-extension/DoclayerFinder
xcodebuild -project DoclayerFinder.xcodeproj -scheme DoclayerFinder -configuration Release
```

Or open in Xcode:
```bash
open DoclayerFinder.xcodeproj
```

## Installation

1. Build the app in Xcode (Release configuration)
2. Copy `DoclayerFinder.app` to `/Applications`
3. Launch the app once to register the extension
4. Enable in System Preferences > Extensions > Finder Extensions

## Development Notes

- Finder Sync Extensions run in a sandboxed environment
- The extension communicates with the main app via XPC (or shared SQLite database)
- Use `pluginkit -m -i com.doclayer.finder.sync` to check if extension is registered
- Logs available via Console.app (filter by "DoclayerFinder")

## Debugging

1. In Xcode, select the extension scheme
2. Product > Run
3. Choose Finder.app as the host application
4. Set breakpoints in FinderSync.swift

## Uninstallation

1. Remove from `/Applications`
2. Or: `pluginkit -r com.doclayer.finder.sync`
