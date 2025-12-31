#!/bin/bash
# Doclayer - Ingest Documents
# Quick Action for macOS Finder
#
# Usage: This script is called by Automator Quick Action with selected files
# It ingests documents into a Doclayer project

set -e

# Configuration
DOCLAYER_CLI="${DOCLAYER_CLI:-doclayer}"
DOCLAYER_PROJECT="${DOCLAYER_PROJECT:-}"
LOG_FILE="$HOME/.doclayer/logs/ingest.log"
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

# Prompt for project if not set
get_project() {
    if [ -z "$DOCLAYER_PROJECT" ]; then
        # Try to get from CLI config
        local config_project
        config_project=$("$DOCLAYER_CLI" config get project 2>/dev/null | xargs) || true

        if [ -n "$config_project" ]; then
            DOCLAYER_PROJECT="$config_project"
            return 0
        fi

        # Prompt user via dialog
        DOCLAYER_PROJECT=$(osascript -e 'text returned of (display dialog "Enter Doclayer project ID:" default answer "" with title "Doclayer Ingest")' 2>/dev/null) || {
            log "ERROR: No project specified"
            notify "$NOTIFICATION_TITLE" "No project specified. Set DOCLAYER_PROJECT or configure default."
            exit 1
        }
    fi
}

# Ingest a single file
ingest_file() {
    local file="$1"
    local filename=$(basename "$file")

    log "Ingesting: $file into project $DOCLAYER_PROJECT"
    notify "$NOTIFICATION_TITLE" "Ingesting $filename..."

    # Run ingest
    local output
    output=$("$DOCLAYER_CLI" ingest "$file" --project "$DOCLAYER_PROJECT" 2>&1) || {
        log "ERROR: Ingest failed for $file: $output"
        notify "$NOTIFICATION_TITLE" "Ingest failed for $filename" "Basso"
        return 1
    }

    log "SUCCESS: Ingested $file"
    log "Output: $output"

    # Extract document ID from output
    local doc_id=$(echo "$output" | grep -o 'document_id: [a-f0-9-]*' | cut -d: -f2 | xargs)

    if [ -n "$doc_id" ]; then
        notify "$NOTIFICATION_TITLE" "Ingested $filename (ID: ${doc_id:0:8}...)" "Glass"
    else
        notify "$NOTIFICATION_TITLE" "Ingested $filename" "Glass"
    fi

    return 0
}

# Main execution
main() {
    log "=== Starting ingest ==="
    log "Files received: $#"

    check_cli
    get_project

    log "Using project: $DOCLAYER_PROJECT"

    local success_count=0
    local fail_count=0

    for file in "$@"; do
        if [ -f "$file" ]; then
            # Check file type
            local ext="${file##*.}"
            case "$ext" in
                pdf|docx|doc|txt|html|htm|md|json|xml|xlsx|xls|csv|pptx|ppt)
                    if ingest_file "$file"; then
                        ((success_count++))
                    else
                        ((fail_count++))
                    fi
                    ;;
                *)
                    log "WARN: Unsupported file type: $ext (skipping $file)"
                    notify "$NOTIFICATION_TITLE" "Skipped unsupported type: $ext"
                    ;;
            esac
        else
            log "WARN: Skipping non-file: $file"
        fi
    done

    log "=== Ingest complete: $success_count succeeded, $fail_count failed ==="

    # Final summary notification for batch
    if [ $# -gt 1 ]; then
        notify "$NOTIFICATION_TITLE" "Batch ingest complete: $success_count/$# files" "Glass"
    fi
}

main "$@"
