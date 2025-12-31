#!/bin/bash
# Doclayer - Search in Document
# Quick Action for macOS Finder
#
# Usage: This script is called by Automator Quick Action with selected files
# It opens a search interface for querying document contents

set -e

# Configuration
DOCLAYER_CLI="${DOCLAYER_CLI:-doclayer}"
DOCLAYER_PROJECT="${DOCLAYER_PROJECT:-}"
LOG_FILE="$HOME/.doclayer/logs/search.log"
NOTIFICATION_TITLE="Doclayer"

# Ensure log directory exists
mkdir -p "$(dirname "$LOG_FILE")"

# Logging function
log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') $*" >> "$LOG_FILE"
}

# Show macOS notification
notify() {
    local title="$1"
    local message="$2"
    local sound="${3:-default}"
    osascript -e "display notification \"$message\" with title \"$title\" sound name \"$sound\""
}

# Check if CLI is installed
check_cli() {
    if ! command -v "$DOCLAYER_CLI" &> /dev/null; then
        notify "$NOTIFICATION_TITLE" "Doclayer CLI not found. Please install it first."
        log "ERROR: Doclayer CLI not found at $DOCLAYER_CLI"
        exit 1
    fi
}

# Get search query from user
get_query() {
    local default_query="${1:-}"
    osascript -e "text returned of (display dialog \"Enter search query:\" default answer \"$default_query\" with title \"Doclayer Search\" buttons {\"Cancel\", \"Search\"} default button \"Search\")" 2>/dev/null
}

# Search a document
search_document() {
    local file="$1"
    local query="$2"
    local filename=$(basename "$file")

    log "Searching '$query' in: $file"
    notify "$NOTIFICATION_TITLE" "Searching in $filename..."

    # Run search
    local output
    output=$("$DOCLAYER_CLI" search "$file" --query "$query" 2>&1) || {
        log "ERROR: Search failed for $file: $output"
        notify "$NOTIFICATION_TITLE" "Search failed for $filename" "Basso"
        return 1
    }

    log "SUCCESS: Search complete for $file"
    log "Output: $output"

    # Count results
    local result_count=$(echo "$output" | grep -c 'match' || echo "0")

    # Show results in a dialog
    local display_output
    if [ ${#output} -gt 1000 ]; then
        display_output="${output:0:1000}... (truncated)"
    else
        display_output="$output"
    fi

    # Display results
    osascript <<EOF
    display dialog "$display_output" with title "Search Results: $filename" buttons {"OK"} default button "OK"
EOF

    return 0
}

# Search across project
search_project() {
    local query="$1"

    log "Searching '$query' in project: $DOCLAYER_PROJECT"
    notify "$NOTIFICATION_TITLE" "Searching project..."

    # Run search
    local output
    output=$("$DOCLAYER_CLI" search --project "$DOCLAYER_PROJECT" --query "$query" 2>&1) || {
        log "ERROR: Project search failed: $output"
        notify "$NOTIFICATION_TITLE" "Search failed" "Basso"
        return 1
    }

    log "SUCCESS: Project search complete"
    log "Output: $output"

    # Show results in a dialog
    local display_output
    if [ ${#output} -gt 2000 ]; then
        display_output="${output:0:2000}... (truncated)"
    else
        display_output="$output"
    fi

    # Display results
    osascript <<EOF
    set theOutput to "$display_output"
    display dialog theOutput with title "Search Results" buttons {"OK"} default button "OK"
EOF

    return 0
}

# Main execution
main() {
    log "=== Starting search ==="
    log "Files received: $#"

    check_cli

    # Get search query
    local query
    query=$(get_query) || {
        log "Search cancelled by user"
        exit 0
    }

    if [ -z "$query" ]; then
        log "Empty query, exiting"
        exit 0
    fi

    log "Query: $query"

    if [ $# -eq 0 ]; then
        # No files selected - search entire project
        if [ -z "$DOCLAYER_PROJECT" ]; then
            DOCLAYER_PROJECT=$("$DOCLAYER_CLI" config get project 2>/dev/null | xargs) || true
        fi

        if [ -z "$DOCLAYER_PROJECT" ]; then
            notify "$NOTIFICATION_TITLE" "No project configured for project-wide search"
            exit 1
        fi

        search_project "$query"
    else
        # Search in selected files
        for file in "$@"; do
            if [ -f "$file" ]; then
                search_document "$file" "$query"
            fi
        done
    fi

    log "=== Search complete ==="
}

main "$@"
