#!/bin/bash
# Doclayer - Analyze Documents
# Quick Action for macOS Finder
#
# Usage: This script is called by Automator Quick Action with selected files
# It analyzes documents using the Doclayer CLI

set -e

# Configuration
DOCLAYER_CLI="${DOCLAYER_CLI:-doclayer}"
DOCLAYER_API_URL="${DOCLAYER_API_URL:-https://api.doclayer.io}"
LOG_FILE="$HOME/.doclayer/logs/analyze.log"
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

# Analyze a single file
analyze_file() {
    local file="$1"
    local filename=$(basename "$file")

    log "Analyzing: $file"
    notify "$NOTIFICATION_TITLE" "Analyzing $filename..."

    # Run analysis
    local output
    output=$("$DOCLAYER_CLI" analyze "$file" 2>&1) || {
        log "ERROR: Analysis failed for $file: $output"
        notify "$NOTIFICATION_TITLE" "Analysis failed for $filename" "Basso"
        return 1
    }

    log "SUCCESS: Analyzed $file"
    log "Output: $output"

    # Extract key results for notification
    local doc_type=$(echo "$output" | grep -o 'document_type: [^,]*' | cut -d: -f2 | xargs)
    local confidence=$(echo "$output" | grep -o 'confidence: [0-9.]*' | cut -d: -f2 | xargs)

    if [ -n "$doc_type" ]; then
        notify "$NOTIFICATION_TITLE" "Analyzed $filename: $doc_type (${confidence:-N/A})" "Glass"
    else
        notify "$NOTIFICATION_TITLE" "Analysis complete for $filename" "Glass"
    fi

    return 0
}

# Main execution
main() {
    log "=== Starting analysis ==="
    log "Files received: $#"

    check_cli

    local success_count=0
    local fail_count=0

    for file in "$@"; do
        if [ -f "$file" ]; then
            if analyze_file "$file"; then
                ((success_count++))
            else
                ((fail_count++))
            fi
        else
            log "WARN: Skipping non-file: $file"
        fi
    done

    log "=== Analysis complete: $success_count succeeded, $fail_count failed ==="

    # Final summary notification for batch
    if [ $# -gt 1 ]; then
        notify "$NOTIFICATION_TITLE" "Batch analysis complete: $success_count/$# files" "Glass"
    fi
}

main "$@"
