#!/bin/bash
# Multi-Provider STT Handler
# Supports: OpenAI, Baidu, Alibaba Cloud, Local Whisper

set -e

AUDIO_FILE="$1"
PROVIDER="${STT_PROVIDER:-siliconflow}"  # siliconflow | openai | baidu | aliyun | local
LANGUAGE="${STT_LANGUAGE:-zh}"

if [[ ! -f "$AUDIO_FILE" ]]; then
    echo "Error: Audio file not found: $AUDIO_FILE" >&2
    exit 1
fi

# Get file info
FILE_SIZE=$(stat -f%z "$AUDIO_FILE" 2>/dev/null || stat -c%s "$AUDIO_FILE" 2>/dev/null)
FILENAME=$(basename "$AUDIO_FILE")

echo "🎤 Transcribing with $PROVIDER... ($FILE_SIZE bytes)" >&2

case "$PROVIDER" in
    siliconflow)
        transcribe_siliconflow "$AUDIO_FILE"
        ;;
    openai)
        transcribe_openai "$AUDIO_FILE"
        ;;
    baidu)
        transcribe_baidu "$AUDIO_FILE"
        ;;
    aliyun)
        transcribe_aliyun "$AUDIO_FILE"
        ;;
    local)
        transcribe_local "$AUDIO_FILE"
        ;;
    *)
        echo "Error: Unknown provider: $PROVIDER" >&2
        echo "Supported: siliconflow, openai, baidu, aliyun, local" >&2
        exit 1
        ;;
esac

# SiliconFlow (SenseVoice)
transcribe_siliconflow() {
    local file="$1"
    
    if [[ -z "$SILICONFLOW_API_KEY" ]]; then
        echo "Error: SILICONFLOW_API_KEY not set" >&2
        exit 1
    fi
    
    local response=$(curl -s https://api.siliconflow.cn/v1/audio/transcriptions \
        -H "Authorization: Bearer $SILICONFLOW_API_KEY" \
        -F "file=@$file" \
        -F "model=FunAudioLLM/SenseVoiceSmall")
    
    if echo "$response" | grep -q '"error"'; then
        echo "Error: $(echo "$response" | grep -o '"message": "[^"]*"' | head -1)" >&2
        exit 1
    fi
    
    echo "$response" | grep -o '"text": "[^"]*"' | sed 's/"text": "//;s/"$//'
}

# OpenAI Whisper
transcribe_openai() {
    local file="$1"
    
    if [[ -z "$OPENAI_API_KEY" ]]; then
        echo "Error: OPENAI_API_KEY not set" >&2
        exit 1
    fi
    
    local response=$(curl -s https://api.openai.com/v1/audio/transcriptions \
        -H "Authorization: Bearer $OPENAI_API_KEY" \
        -F "file=@$file" \
        -F "model=whisper-1" \
        -F "language=$LANGUAGE")
    
    echo "$response" | grep -o '"text": "[^"]*"' | sed 's/"text": "//;s/"$//'
}

# 百度智能云语音识别
transcribe_baidu() {
    local file="$1"
    
    if [[ -z "$BAIDU_API_KEY" ]] || [[ -z "$BAIDU_SECRET_KEY" ]]; then
        echo "Error: BAIDU_API_KEY or BAIDU_SECRET_KEY not set" >&2
        exit 1
    fi
    
    # 1. Get access token
    local token_response=$(curl -s "https://aip.baidubce.com/oauth/2.0/token?grant_type=client_credentials&client_id=$BAIDU_API_KEY&client_secret=$BAIDU_SECRET_KEY")
    local access_token=$(echo "$token_response" | grep -o '"access_token":"[^"]*"' | sed 's/"access_token":"//;s/"$//')
    
    if [[ -z "$access_token" ]]; then
        echo "Error: Failed to get Baidu access token" >&2
        exit 1
    fi
    
    # 2. Convert to base64
    local speech_base64=$(base64 -i "$file" 2>/dev/null || base64 "$file")
    
    # 3. Call API
    local response=$(curl -s "https://vop.baidu.com/server_api?dev_pid=1537&cuid=openclaw&token=$access_token" \
        -H "Content-Type: application/json" \
        -d "{\"format\":\"pcm\",\"rate\":16000,\"channel\":1,\"cuid\":\"openclaw\",\"token\":\"$access_token\",\"speech\":\"$speech_base64\",\"len\":$FILE_SIZE}")
    
    # 4. Extract result
    echo "$response" | grep -o '"result":\["[^"]*"\]' | sed 's/"result":\["//;s/"\]//'
}

# 阿里云智能语音交互
transcribe_aliyun() {
    local file="$1"
    
    if [[ -z "$ALIYUN_ACCESS_KEY_ID" ]] || [[ -z "$ALIYUN_ACCESS_KEY_SECRET" ]]; then
        echo "Error: ALIYUN_ACCESS_KEY_ID or ALIYUN_ACCESS_KEY_SECRET not set" >&2
        exit 1
    fi
    
    # 需要安装 aliyun-cli 或使用签名算法
    # 这里使用文件上传方式
    echo "Error: Alibaba Cloud transcription requires aliyun-cli setup" >&2
    echo "Please install: brew install aliyun-cli" >&2
    exit 1
}

# 本地 Whisper (需要提前安装)
transcribe_local() {
    local file="$1"
    
    if ! command -v whisper &> /dev/null; then
        echo "Error: Local whisper not installed" >&2
        echo "Install with: pip install openai-whisper" >&2
        exit 1
    fi
    
    # 使用 whisper CLI
    whisper "$file" --model small --language "$LANGUAGE" --output_format txt --output_dir /tmp 2>/dev/null
    
    local txt_file="/tmp/$(basename "$file" | sed 's/\.[^.]*$//').txt"
    if [[ -f "$txt_file" ]]; then
        cat "$txt_file"
        rm -f "$txt_file"
    else
        echo "Error: Transcription failed" >&2
        exit 1
    fi
}
