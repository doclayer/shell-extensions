# Doclayer Shell Extensions

Native shell extensions for **macOS Finder** and **Windows Explorer** that integrate Doclayer document processing directly into your file manager.

## Download

| Platform | Download | Requirements |
|----------|----------|--------------|
| **macOS** | [DoclayerFinder.dmg](https://github.com/doclayer/shell-extensions/releases/latest) | macOS 13.0+ (Ventura) |
| **Windows** | [DoclayerSetup.exe](https://github.com/doclayer/shell-extensions/releases/latest) | Windows 10/11 |

## Features

- **Right-click Context Menu**: Process documents directly from your file manager
  - Analyze with Doclayer
  - Ask questions about documents
  - Export extractions
- **Status Badges**: Visual indicators on files showing processing status
  - 🔄 Processing (spinner)
  - ✅ Completed (checkmark)
  - ⚠️ Failed (warning)
- **Secure Authentication**: Gatekeeper dialog confirms before opening browser for OAuth
- **Smart Menus**: Different options shown based on authentication state

## Screenshots

### macOS Finder
Right-click any document to see Doclayer options:

```
┌─────────────────────────────┐
│ Open                        │
│ Open With                 ▶ │
├─────────────────────────────┤
│ 📄 Analyze with Doclayer    │
│ 💬 Ask about this document  │
│ 📊 Export extractions       │
├─────────────────────────────┤
│ Move to Trash               │
└─────────────────────────────┘
```

### Windows Explorer
Same integration in Windows Explorer context menu.

## Installation

### macOS

1. Download `DoclayerFinder.dmg` from [Releases](https://github.com/doclayer/shell-extensions/releases)
2. Open the DMG and drag `DoclayerFinder.app` to Applications
3. Launch `DoclayerFinder` once to register the extension
4. Enable in **System Settings > Privacy & Security > Extensions > Finder Extensions**

### Windows

1. Download `DoclayerSetup.exe` from [Releases](https://github.com/doclayer/shell-extensions/releases)
2. Run installer as Administrator
3. Restart Windows Explorer (or log out/in)

## Building from Source

### macOS

```bash
cd macos/DoclayerFinder
xcodebuild -project DoclayerFinder.xcodeproj -scheme DoclayerFinder -configuration Release
```

Requires: Xcode 15+, macOS 13.0+

### Windows

```powershell
cd windows/DoclayerShellExtension
dotnet build -c Release
```

Requires: Visual Studio 2022, .NET 8.0 SDK

## Project Structure

```
shell-extensions/
├── macos/
│   ├── DoclayerFinder/           # Xcode project
│   │   ├── DoclayerFinder/       # Main app
│   │   └── DoclayerFinderSync/   # Finder Sync Extension
│   ├── quick-actions/            # Automator Quick Actions
│   └── README.md
├── windows/
│   ├── DoclayerShellExtension/   # .NET shell extension
│   ├── Installer/                # Inno Setup scripts
│   ├── Assets/                   # Icons
│   └── README.md
└── README.md
```

## How It Works

1. **Local Status Database**: Extensions read from a local SQLite database managed by the Doclayer CLI
2. **CLI Integration**: Actions trigger `doclayer` CLI commands
3. **Browser OAuth**: First-time authentication opens browser for secure login
4. **Background Processing**: Files are processed asynchronously with status updates

## Requirements

- **Doclayer CLI**: Install with `pip install doclayer` or download from [doclayer.io](https://doclayer.io)
- **Doclayer Account**: Free tier available at [doclayer.io](https://doclayer.io)

## Troubleshooting

### macOS

- **Extension not showing**: Check System Settings > Privacy & Security > Extensions > Finder Extensions
- **Check registration**: `pluginkit -m -i com.doclayer.finder.sync`
- **View logs**: Open Console.app and filter by "DoclayerFinder"

### Windows

- **Extension not showing**: Restart Explorer or log out/in
- **View logs**: Check `%LOCALAPPDATA%\Doclayer\shell-extension.log`
- **Re-register**: Run `regsvr32 DoclayerShellExtension.dll` as Administrator

## License

MIT - See [LICENSE](./LICENSE) for details.

## Support

- [Documentation](https://docs.doclayer.io)
- [GitHub Issues](https://github.com/doclayer/shell-extensions/issues)
- [Discord Community](https://discord.gg/doclayer)
