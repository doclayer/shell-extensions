# Doclayer Quick Actions for macOS Finder

Lightweight Finder integration using macOS Quick Actions (Services). These provide right-click menu options for Doclayer operations without requiring Xcode or code signing.

## Quick Start

```bash
# Make scripts executable
chmod +x *.sh

# Install Quick Actions
./install.sh
```

After installation, right-click any file in Finder and look for "Quick Actions" submenu.

## Available Actions

### Doclayer - Analyze
Analyze document content to extract:
- Document type classification
- Key entities and fields
- Confidence scores

### Doclayer - Ingest
Ingest documents into a Doclayer project:
- Supports PDF, DOCX, TXT, HTML, MD, JSON, XML, XLSX, CSV, PPTX
- Prompts for project ID if not configured
- Shows progress notifications

### Doclayer - Search
Search within documents:
- Interactive query dialog
- Displays results in popup
- Works on single files or project-wide

## Requirements

- macOS 10.14+ (Mojave or later)
- Doclayer CLI installed and in PATH

Install CLI:
```bash
brew install doclayer/tap/doclayer
```

## Configuration

Set these environment variables in your shell profile (`~/.zshrc` or `~/.bashrc`):

```bash
# Default project for ingest operations
export DOCLAYER_PROJECT="proj_abc123"

# Custom CLI path (if not in PATH)
export DOCLAYER_CLI="/usr/local/bin/doclayer"

# API URL (for self-hosted)
export DOCLAYER_API_URL="https://api.doclayer.io"
```

## File Structure

```
quick-actions/
├── README.md                 # This file
├── install.sh               # Installer script
├── doclayer-analyze.sh      # Analyze action script
├── doclayer-ingest.sh       # Ingest action script
└── doclayer-search.sh       # Search action script
```

## Logs

Logs are written to `~/.doclayer/logs/`:
- `analyze.log` - Analysis operations
- `ingest.log` - Ingest operations
- `search.log` - Search operations

## Uninstallation

```bash
# Remove Quick Actions
rm -rf ~/Library/Services/Doclayer*.workflow

# Refresh Finder
killall Finder
```

## Troubleshooting

### Quick Actions not appearing
1. Open System Preferences > Extensions > Finder
2. Enable "Doclayer - Analyze", "Doclayer - Ingest", "Doclayer - Search"
3. Restart Finder: `killall Finder`

### "doclayer: command not found"
Ensure the CLI is installed and in your PATH:
```bash
which doclayer
# If not found, add to PATH or set DOCLAYER_CLI
```

### Permission denied
Make scripts executable:
```bash
chmod +x ~/Library/Services/Doclayer*/Contents/*.sh
```

## Comparison with Native Extension

| Feature | Quick Actions | Native Extension (Xcode) |
|---------|--------------|-------------------------|
| Installation | Simple script | Requires Xcode build |
| Code signing | Not required | Required for distribution |
| Icon badges | No | Yes |
| Menu state | Static | Dynamic |
| XPC communication | No | Yes |
| Gatekeeper dialog | No | Yes |

For advanced features like file badges and dynamic menus, use the native Finder Sync Extension in `DoclayerFinder/`.

## Development

To modify actions:

1. Edit the `.sh` scripts in this directory
2. Re-run `./install.sh` to update workflows
3. Test by right-clicking files in Finder

The workflows call these scripts with selected file paths as arguments.
