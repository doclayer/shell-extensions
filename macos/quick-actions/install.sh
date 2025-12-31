#!/bin/bash
# Doclayer macOS Quick Actions Installer
#
# This script installs Finder Quick Actions (Services) for Doclayer.
# Quick Actions appear in the right-click context menu in Finder.
#
# Requirements:
# - macOS 10.14+ (Mojave or later)
# - Doclayer CLI installed and in PATH

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SERVICES_DIR="$HOME/Library/Services"
ACTIONS_DIR="$SCRIPT_DIR"

echo "========================================"
echo "  Doclayer Quick Actions Installer"
echo "========================================"
echo

# Check if Doclayer CLI is installed
check_prerequisites() {
    echo "Checking prerequisites..."

    if ! command -v doclayer &> /dev/null; then
        echo "WARNING: 'doclayer' CLI not found in PATH."
        echo "Quick Actions will not work until the CLI is installed."
        echo "Install with: brew install doclayer/tap/doclayer"
        echo
        read -p "Continue anyway? [y/N] " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    else
        echo "Found Doclayer CLI at: $(which doclayer)"
    fi

    echo
}

# Create Automator Quick Action workflow bundle
create_workflow() {
    local name="$1"
    local script="$2"
    local description="$3"
    local workflow_dir="$SERVICES_DIR/$name.workflow"

    echo "Creating: $name..."

    # Remove existing workflow
    rm -rf "$workflow_dir"

    # Create workflow structure
    mkdir -p "$workflow_dir/Contents"

    # Create Info.plist
    cat > "$workflow_dir/Contents/Info.plist" << 'PLIST_EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>NSServices</key>
    <array>
        <dict>
            <key>NSMenuItem</key>
            <dict>
                <key>default</key>
PLIST_EOF

    echo "                <string>$name</string>" >> "$workflow_dir/Contents/Info.plist"

    cat >> "$workflow_dir/Contents/Info.plist" << 'PLIST_EOF'
            </dict>
            <key>NSMessage</key>
            <string>runWorkflowAsService</string>
            <key>NSSendFileTypes</key>
            <array>
                <string>public.item</string>
            </array>
        </dict>
    </array>
</dict>
</plist>
PLIST_EOF

    # Create document.wflow
    local script_path="$ACTIONS_DIR/$script"

    cat > "$workflow_dir/Contents/document.wflow" << WFLOW_EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>AMApplicationBuild</key>
    <string>523</string>
    <key>AMApplicationVersion</key>
    <string>2.10</string>
    <key>AMDocumentVersion</key>
    <string>2</string>
    <key>actions</key>
    <array>
        <dict>
            <key>action</key>
            <dict>
                <key>AMAccepts</key>
                <dict>
                    <key>Container</key>
                    <string>List</string>
                    <key>Optional</key>
                    <false/>
                    <key>Types</key>
                    <array>
                        <string>com.apple.cocoa.path</string>
                    </array>
                </dict>
                <key>AMActionVersion</key>
                <string>2.0.3</string>
                <key>AMApplication</key>
                <array>
                    <string>Automator</string>
                </array>
                <key>AMCategory</key>
                <string>AMCategoryUtilities</string>
                <key>AMIconName</key>
                <string>Automator</string>
                <key>AMName</key>
                <string>Run Shell Script</string>
                <key>AMParameterProperties</key>
                <dict>
                    <key>COMMAND_STRING</key>
                    <dict/>
                    <key>CheckedForUserDefaultShell</key>
                    <dict/>
                    <key>inputMethod</key>
                    <dict/>
                    <key>shell</key>
                    <dict/>
                    <key>source</key>
                    <dict/>
                </dict>
                <key>AMProvides</key>
                <dict>
                    <key>Container</key>
                    <string>List</string>
                    <key>Types</key>
                    <array>
                        <string>com.apple.cocoa.string</string>
                    </array>
                </dict>
                <key>ActionBundlePath</key>
                <string>/System/Library/Automator/Run Shell Script.action</string>
                <key>ActionName</key>
                <string>Run Shell Script</string>
                <key>ActionParameters</key>
                <dict>
                    <key>COMMAND_STRING</key>
                    <string>"$script_path" "\$@"</string>
                    <key>CheckedForUserDefaultShell</key>
                    <true/>
                    <key>inputMethod</key>
                    <integer>1</integer>
                    <key>shell</key>
                    <string>/bin/bash</string>
                    <key>source</key>
                    <string></string>
                </dict>
                <key>BundleIdentifier</key>
                <string>com.apple.Automator.RunShellScript</string>
                <key>CFBundleVersion</key>
                <string>2.0.3</string>
                <key>CanShowSelectedItemsWhenRun</key>
                <false/>
                <key>CanShowWhenRun</key>
                <true/>
                <key>Category</key>
                <array>
                    <string>AMCategoryUtilities</string>
                </array>
                <key>Class Name</key>
                <string>RunShellScriptAction</string>
                <key>InputUUID</key>
                <string>$(uuidgen)</string>
                <key>Keywords</key>
                <array>
                    <string>Shell</string>
                    <string>Script</string>
                    <string>Command</string>
                    <string>Run</string>
                    <string>Unix</string>
                </array>
                <key>OutputUUID</key>
                <string>$(uuidgen)</string>
                <key>UUID</key>
                <string>$(uuidgen)</string>
                <key>UnlocalizedApplications</key>
                <array>
                    <string>Automator</string>
                </array>
                <key>arguments</key>
                <dict>
                    <key>0</key>
                    <dict>
                        <key>default value</key>
                        <integer>0</integer>
                        <key>name</key>
                        <string>inputMethod</string>
                        <key>required</key>
                        <string>0</string>
                        <key>type</key>
                        <string>0</string>
                        <key>uuid</key>
                        <string>0</string>
                    </dict>
                    <key>1</key>
                    <dict>
                        <key>default value</key>
                        <string></string>
                        <key>name</key>
                        <string>source</string>
                        <key>required</key>
                        <string>0</string>
                        <key>type</key>
                        <string>0</string>
                        <key>uuid</key>
                        <string>1</string>
                    </dict>
                    <key>2</key>
                    <dict>
                        <key>default value</key>
                        <false/>
                        <key>name</key>
                        <string>CheckedForUserDefaultShell</string>
                        <key>required</key>
                        <string>0</string>
                        <key>type</key>
                        <string>0</string>
                        <key>uuid</key>
                        <string>2</string>
                    </dict>
                    <key>3</key>
                    <dict>
                        <key>default value</key>
                        <string></string>
                        <key>name</key>
                        <string>COMMAND_STRING</string>
                        <key>required</key>
                        <string>0</string>
                        <key>type</key>
                        <string>0</string>
                        <key>uuid</key>
                        <string>3</string>
                    </dict>
                    <key>4</key>
                    <dict>
                        <key>default value</key>
                        <string>/bin/sh</string>
                        <key>name</key>
                        <string>shell</string>
                        <key>required</key>
                        <string>0</string>
                        <key>type</key>
                        <string>0</string>
                        <key>uuid</key>
                        <string>4</string>
                    </dict>
                </dict>
                <key>isViewVisible</key>
                <integer>1</integer>
                <key>location</key>
                <string>449.000000:253.000000</string>
                <key>nibPath</key>
                <string>/System/Library/Automator/Run Shell Script.action/Contents/Resources/Base.lproj/main.nib</string>
            </dict>
            <key>isViewVisible</key>
            <integer>1</integer>
        </dict>
    </array>
    <key>connectors</key>
    <dict/>
    <key>workflowMetaData</key>
    <dict>
        <key>workflowTypeIdentifier</key>
        <string>com.apple.Automator.servicesMenu</string>
    </dict>
</dict>
</plist>
WFLOW_EOF

    echo "  Created: $workflow_dir"
}

# Make scripts executable
prepare_scripts() {
    echo "Preparing scripts..."
    chmod +x "$ACTIONS_DIR"/*.sh
    echo
}

# Install all workflows
install_workflows() {
    echo "Installing Quick Actions to $SERVICES_DIR..."
    echo

    # Ensure Services directory exists
    mkdir -p "$SERVICES_DIR"

    create_workflow "Doclayer - Analyze" "doclayer-analyze.sh" "Analyze documents with Doclayer"
    create_workflow "Doclayer - Ingest" "doclayer-ingest.sh" "Ingest documents into Doclayer project"
    create_workflow "Doclayer - Search" "doclayer-search.sh" "Search within documents"

    echo
}

# Refresh Services menu
refresh_services() {
    echo "Refreshing Services menu..."
    /System/Library/CoreServices/pbs -flush 2>/dev/null || true
    killall Finder 2>/dev/null || true
    echo "Services menu refreshed."
    echo
}

# Print completion message
print_completion() {
    echo "========================================"
    echo "  Installation Complete!"
    echo "========================================"
    echo
    echo "Quick Actions installed:"
    echo "  - Doclayer - Analyze"
    echo "  - Doclayer - Ingest"
    echo "  - Doclayer - Search"
    echo
    echo "Usage:"
    echo "  1. Right-click on files in Finder"
    echo "  2. Select 'Quick Actions' submenu"
    echo "  3. Choose a Doclayer action"
    echo
    echo "Configuration:"
    echo "  - DOCLAYER_PROJECT: Default project ID for ingest"
    echo "  - DOCLAYER_CLI: Path to CLI (default: 'doclayer')"
    echo
    echo "Logs: ~/.doclayer/logs/"
    echo
}

# Main installation
main() {
    check_prerequisites
    prepare_scripts
    install_workflows
    refresh_services
    print_completion
}

main "$@"
