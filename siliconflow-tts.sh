#!/bin/bash
# SiliconFlow TTS for Jarvis Triage
# Generate voice response using SiliconFlow API

set -e

TEXT="$1"
OUTPUT_FILE="${2:-/tmp/jarvis-tts-$(date +%s).mp3}"
VOICE="${SILICONFLOW_TTS_VOICE:-fnlp/MOSS-TTSD-v0.5:anna}"

if [[ -z "$TEXT" ]]; then
    echo "Usage: siliconflow-tts.sh <text> [output-file]"
    exit 1
fi

# Load config
CONFIG_FILE="$HOME/.openclaw/config.env"
if [[ -f "$CONFIG_FILE" ]]; then
    source "$CONFIG_FILE"
fi

if [[ -z "$SILICONFLOW_API_KEY" ]]; then
    echo "Error: SILICONFLOW_API_KEY not set" >&2
    exit 1
fi

echo "🔊 Generating TTS..." >&2
echo "Text: $TEXT" >&2
echo "Voice: $VOICE" >&2

# Call SiliconFlow TTS API
# Using MOSS-TTSD model with voice parameter
curl -s https://api.siliconflow.cn/v1/audio/speech \
    -H "Authorization: Bearer $SILICONFLOW_API_KEY" \
    -H "Content-Type: application/json" \
    -d "{
        \"model\": \"fnlp/MOSS-TTSD-v0.5\",
        \"input\": \"$TEXT\",
        \"voice\": \"$VOICE\",
        \"response_format\": \"mp3\"
    }" \
    --output "$OUTPUT_FILE"

if [[ -f "$OUTPUT_FILE" ]] && [[ -s "$OUTPUT_FILE" ]]; then
    echo "✅ TTS generated: $OUTPUT_FILE ($(stat -f%z "$OUTPUT_FILE" 2>/dev/null || stat -c%s "$OUTPUT_FILE") bytes)" >&2
    echo "$OUTPUT_FILE"
else
    echo "Error: TTS generation failed" >&2
    cat "$OUTPUT_FILE" >&2
    exit 1
fi
