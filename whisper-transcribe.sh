#!/bin/bash
# Whisper Transcription Script
# Usage: whisper-transcribe.sh <audio-file> [language]

set -e

AUDIO_FILE="$1"
LANGUAGE="${2:-zh}"

# Check if file exists
if [[ ! -f "$AUDIO_FILE" ]]; then
    echo "Error: File not found: $AUDIO_FILE" >&2
    exit 1
fi

# Check file size (25MB limit)
FILE_SIZE=$(stat -f%z "$AUDIO_FILE" 2>/dev/null || stat -c%s "$AUDIO_FILE" 2>/dev/null)
if [[ "$FILE_SIZE" -gt 26214400 ]]; then
    echo "Error: File too large (>25MB)" >&2
    exit 1
fi

# Check API key
if [[ -z "$OPENAI_API_KEY" ]]; then
    echo "Error: OPENAI_API_KEY not set" >&2
    echo "Get your API key from: https://platform.openai.com/api-keys" >&2
    exit 1
fi

# Determine file format from extension
FILENAME=$(basename "$AUDIO_FILE")
EXTENSION="${FILENAME##*.}"

# Map extension to MIME type
case "$EXTENSION" in
    ogg|opus)
        MIME_TYPE="audio/ogg"
        ;;
    mp3)
        MIME_TYPE="audio/mp3"
        ;;
    wav)
        MIME_TYPE="audio/wav"
        ;;
    m4a)
        MIME_TYPE="audio/m4a"
        ;;
    mp4)
        MIME_TYPE="audio/mp4"
        ;;
    webm)
        MIME_TYPE="audio/webm"
        ;;
    *)
        MIME_TYPE="audio/ogg"
        ;;
esac

# Transcribe using Whisper API
echo "🎤 Transcribing..." >&2

RESPONSE=$(curl -s https://api.openai.com/v1/audio/transcriptions \
    -H "Authorization: Bearer $OPENAI_API_KEY" \
    -H "Content-Type: multipart/form-data" \
    -F "file=@$AUDIO_FILE" \
    -F "model=whisper-1" \
    -F "language=$LANGUAGE" \
    -F "response_format=json" 2>/dev/null)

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
    exit 1
fi

# Output result
echo "$TRANSCRIPTION"
