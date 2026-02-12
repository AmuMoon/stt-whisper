#!/bin/bash
# Test STT integration with user voice
# Usage: test-stt.sh <audio-file>

set -e

AUDIO_FILE="$1"

if [[ -z "$AUDIO_FILE" ]]; then
    echo "Usage: test-stt.sh <audio-file>"
    exit 1
fi

if [[ ! -f "$AUDIO_FILE" ]]; then
    echo "Error: File not found: $AUDIO_FILE"
    exit 1
fi

# Load config
CONFIG_FILE="$HOME/.openclaw/config.env"
if [[ -f "$CONFIG_FILE" ]]; then
    source "$CONFIG_FILE"
fi

echo "🎤 STT Integration Test"
echo "======================="
echo "Provider: ${STT_PROVIDER:-siliconflow}"
echo "File: $AUDIO_FILE"
echo "Size: $(stat -f%z "$AUDIO_FILE" 2>/dev/null || stat -c%s "$AUDIO_FILE") bytes"
echo ""

# Transcribe
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TRANSCRIPTION=$("$SCRIPT_DIR/stt-handler.sh" "$AUDIO_FILE" 2>&1)

echo "📝 Transcription Result:"
echo "$TRANSCRIPTION"
echo ""

# Check if it looks like a command
if echo "$TRANSCRIPTION" | grep -qiE "(选[ABC]|选项[一二三]|确认|取消|下一个|继续|详细)"; then
    echo "✅ Detected Jarvis Triage command!"
else
    echo "ℹ️  Regular text message"
fi
