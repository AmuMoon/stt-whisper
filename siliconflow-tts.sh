#!/bin/bash
# SiliconFlow TTS for Jarvis Triage
# Generate voice response using SiliconFlow API
# With auto-cleanup and text preprocessing

set -e

TEXT="$1"
OUTPUT_FILE="${2:-/tmp/jarvis-tts-$(date +%s).mp3}"
VOICE="${SILICONFLOW_TTS_VOICE:-fnlp/MOSS-TTSD-v0.5:anna}"

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ -z "$TEXT" ]]; then
    echo "Usage: siliconflow-tts.sh <text> [output-file]"
    exit 1
fi

# Load config
CONFIG_FILE="$HOME/.openclaw/config.env"
if [[ -f "$CONFIG_FILE" ]]; then
    source "$CONFIG_FILE"
fi

# Also load cleanup config
CLEANUP_CONFIG="$SCRIPT_DIR/cleanup.conf"
if [[ -f "$CLEANUP_CONFIG" ]]; then
    source "$CLEANUP_CONFIG"
fi

if [[ -z "$SILICONFLOW_API_KEY" ]]; then
    echo "Error: SILICONFLOW_API_KEY not set" >&2
    exit 1
fi

# Step 1: Preprocess text for voice (remove URLs, etc.)
if [[ -f "$SCRIPT_DIR/text-preprocess.sh" ]]; then
    PROCESSED_TEXT=$("$SCRIPT_DIR/text-preprocess.sh" "$TEXT" full)
    if [[ -n "$PROCESSED_TEXT" && "$PROCESSED_TEXT" != "$TEXT" ]]; then
        echo "📝 Text preprocessed for voice" >&2
        echo "   Original: ${TEXT:0:50}..." >&2
        echo "   Processed: ${PROCESSED_TEXT:0:50}..." >&2
        TEXT="$PROCESSED_TEXT"
    fi
else
    echo "⚠️  text-preprocess.sh not found, using original text" >&2
fi

echo "🔊 Generating TTS..." >&2
echo "Voice: $VOICE" >&2
echo "Text length: ${#TEXT} chars" >&2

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
    echo "✅ TTS generated: $OUTPUT_FILE ($(stat -f%z "$OUTPUT_FILE" 2>/dev/null || stat -c%s "$OUTPUT_FILE" 2>/dev/null) bytes)" >&2
    
    # Step 2: Auto-cleanup old media files
    if [[ -f "$SCRIPT_DIR/cleanup-media.sh" ]]; then
        # Source to get the post_tts_cleanup function
        source "$SCRIPT_DIR/cleanup-media.sh" 2>/dev/null
        if type post_tts_cleanup &>/dev/null; then
            echo "🧹 Running auto-cleanup..." >&2
            post_tts_cleanup
        fi
    fi
    
    echo "$OUTPUT_FILE"
else
    echo "Error: TTS generation failed" >&2
    cat "$OUTPUT_FILE" >&2
    exit 1
fi
