#!/bin/bash
# STT Handler for OpenClaw
# Usage: stt-handler.sh <audio-file>

AUDIO_FILE="$1"

if [[ ! -f "$AUDIO_FILE" ]]; then
    echo "Error: Audio file not found: $AUDIO_FILE" >&2
    exit 1
fi

# Load config from OpenClaw config
CONFIG_FILE="$HOME/.openclaw/config.env"
if [[ -f "$CONFIG_FILE" ]]; then
    source "$CONFIG_FILE"
fi

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Transcribe using multi-provider script
"$SCRIPT_DIR/stt-multi.sh" "$AUDIO_FILE"
