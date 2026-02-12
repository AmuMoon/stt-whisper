#!/bin/bash
# STT Handler for OpenClaw
# Usage: stt-handler.sh <audio-file>

AUDIO_FILE="$1"

if [[ ! -f "$AUDIO_FILE" ]]; then
    echo "Error: Audio file not found: $AUDIO_FILE" >&2
    exit 1
fi

# Set API key from environment or config
export OPENAI_API_KEY="${OPENAI_API_KEY:-${WHISPER_API_KEY}}"

if [[ -z "$OPENAI_API_KEY" ]]; then
    echo "Error: OPENAI_API_KEY not set" >&2
    exit 1
fi

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Transcribe
"$SCRIPT_DIR/whisper-transcribe.sh" "$AUDIO_FILE" "zh"
