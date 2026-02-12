#!/bin/bash
# SiliconFlow STT Integration
# Uses SenseVoice-Small model (free tier available)

set -e

AUDIO_FILE="$1"
LANGUAGE="${STT_LANGUAGE:-zh}"

if [[ ! -f "$AUDIO_FILE" ]]; then
    echo "Error: Audio file not found: $AUDIO_FILE" >&2
    exit 1
fi

if [[ -z "$SILICONFLOW_API_KEY" ]]; then
    echo "Error: SILICONFLOW_API_KEY not set" >&2
    echo "Get your API key from: https://cloud.siliconflow.cn/account/ak" >&2
    exit 1
fi

FILE_SIZE=$(stat -f%z "$AUDIO_FILE" 2>/dev/null || stat -c%s "$AUDIO_FILE" 2>/dev/null)
echo "🎤 Transcribing with SiliconFlow SenseVoice... ($FILE_SIZE bytes)" >&2

# SiliconFlow uses OpenAI-compatible API
RESPONSE=$(curl -s https://api.siliconflow.cn/v1/audio/transcriptions \
    -H "Authorization: Bearer $SILICONFLOW_API_KEY" \
    -F "file=@$AUDIO_FILE" \
    -F "model=FunAudioLLM/SenseVoiceSmall" \
    2>/dev/null)

# Check for errors
if echo "$RESPONSE" | grep -q '"error"'; then
    ERROR_MSG=$(echo "$RESPONSE" | grep -o '"message": "[^"]*"' | head -1)
    echo "Error: API request failed - $ERROR_MSG" >&2
    exit 1
fi

# Extract transcription
TRANSCRIPTION=$(echo "$RESPONSE" | grep -o '"text": "[^"]*"' | sed 's/"text": "//;s/"$//')

if [[ -z "$TRANSCRIPTION" ]]; then
    echo "Error: No transcription returned" >&2
    echo "Response: $RESPONSE" >&2
    exit 1
fi

# Output result
echo "$TRANSCRIPTION"
