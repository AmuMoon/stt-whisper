#!/bin/bash
# Text Preprocessing for TTS
# Remove URLs and optimize content for voice playback

set -e

TEXT="$1"

if [[ -z "$TEXT" ]]; then
    echo "Usage: text-preprocess.sh <text>"
    exit 1
fi

# Function: Remove URLs
remove_urls() {
    local text="$1"
    # Remove http/https URLs
    text=$(echo "$text" | sed -E 's|https?://[^[:space:]]+||g')
    # Remove www URLs
    text=$(echo "$text" | sed -E 's|www\.[^[:space:]]+||g')
    echo "$text"
}

# Function: Convert domain to spoken form
convert_domain() {
    local text="$1"
    # Convert common domains to spoken words
    text=$(echo "$text" | sed 's/\.com/ 点 com/g')
    text=$(echo "$text" | sed 's/\.cn/ 点 cn/g')
    text=$(echo "$text" | sed 's/\.org/ 点 org/g')
    text=$(echo "$text" | sed 's/\.net/ 点 net/g')
    text=$(echo "$text" | sed 's/\.io/ 点 io/g')
    text=$(echo "$text" | sed 's/\.app/ 点 app/g')
    text=$(echo "$text" | sed 's/\.dev/ 点 dev/g')
    # Convert dots in paths
    text=$(echo "$text" | sed 's/\./ 点 /g')
    echo "$text"
}

# Function: Remove file paths
remove_paths() {
    local text="$1"
    # Remove common path patterns
    text=$(echo "$text" | sed -E 's|/~?[^[:space:]]+/[^[:space:]]+||g')
    text=$(echo "$text" | sed -E 's|\./[^[:space:]]+||g')
    text=$(echo "$text" | sed -E 's|/tmp/[^[:space:]]+||g')
    text=$(echo "$text" | sed -E 's|/var/[^[:space:]]+||g')
    echo "$text"
}

# Function: Remove code snippets
remove_code() {
    local text="$1"
    # Remove inline code
    text=$(echo "$text" | sed -E 's|`[^`]+`||g')
    # Remove code blocks
    text=$(echo "$text" | perl -pe 's/```[\s\S]*?```//g' 2>/dev/null || echo "$text")
    # Remove JSON-like structures
    text=$(echo "$text" | sed -E 's/\{[^}]+\}//g')
    echo "$text"
}

# Function: Remove special characters
remove_special_chars() {
    local text="$1"
    # Remove markdown
    text=$(echo "$text" | sed 's/\*\*//g')  # bold
    text=$(echo "$text" | sed 's/\*//g')     # italic
    text=$(echo "$text" | sed 's/`//g')       # code
    text=$(echo "$text" | sed 's/#//g')       # headers
    # Remove arrows and symbols
    text=$(echo "$text" | sed 's/→/，/g')
    text=$(echo "$text" | sed 's/←/，/g')
    text=$(echo "$text" | sed 's/✅/完成/g')
    text=$(echo "$text" | sed 's/❌/失败/g')
    text=$(echo "$text" | sed 's/⚠️/注意/g')
    text=$(echo "$text" | sed 's/🎉/成功/g')
    text=$(echo "$text" | sed 's/🚀/启动/g')
    text=$(echo "$text" | sed 's/📊/数据/g')
    text=$(echo "$text" | sed 's/📝/记录/g')
    text=$(echo "$text" | sed 's/🔧/工具/g')
    text=$(echo "$text" | sed 's/📱/手机/g')
    text=$(echo "$text" | sed 's/🎙️/语音/g')
    echo "$text"
}

# Function: Optimize common phrases
optimize_phrases() {
    local text="$1"
    # GitHub URLs → simple description
    text=$(echo "$text" | sed -E 's|GitHub 地址[:：]?[[:space:]]*[^[:space:]]*|代码已提交到 GitHub|g')
    text=$(echo "$text" | sed -E 's|查看 GitHub[:：]?[[:space:]]*[^[:space:]]*|请查看 GitHub|g')
    
    # Railway URLs → simple description
    text=$(echo "$text" | sed -E 's|Railway 地址[:：]?[[:space:]]*[^[:space:]]*|已部署到 Railway 云平台|g')
    text=$(echo "$text" | sed -E 's|部署完成[:：]?[[:space:]]*https?://[^[:space:]]*railway[^[:space:]]*|部署完成，网站已上线|g')
    text=$(echo "$text" | sed -E 's|访问地址[:：]?[[:space:]]*https?://[^[:space:]]*railway[^[:space:]]*|网站已上线|g')
    
    # Localhost URLs → remove
    text=$(echo "$text" | sed -E 's|localhost:[0-9]+||g')
    text=$(echo "$text" | sed -E 's|127\.0\.0\.1:[0-9]+||g')
    
    # File paths in parentheses
    text=$(echo "$text" | sed -E 's|\([^)]*\)| |g')
    
    # Extra whitespace
    text=$(echo "$text" | sed -E 's/[[:space:]]+/ /g')
    text=$(echo "$text" | sed -E 's/[[:space:]]+$//')
    
    echo "$text"
}

# Function: Smart truncate for 30-second limit
truncate_for_voice() {
    local text="$1"
    local max_chars=120  # ~30 seconds in Chinese
    
    local len=${#text}
    if [[ $len -le $max_chars ]]; then
        echo "$text"
        return 0
    fi
    
    # Try to cut at sentence boundary
    local truncated="${text:0:$max_chars}"
    # Find last sentence ending
    if [[ "$truncated" =~ .*[。！？] ]]; then
        truncated=$(echo "$truncated" | sed -E 's/(.+[。！？]).*/\1/')
    else
        truncated="${truncated}..."
    fi
    
    echo "$truncated"
}

# Main processing
main() {
    local text="$1"
    local mode="${2:-full}"  # full, url-only, no-truncate
    
    # Step 1: Remove URLs
    text=$(remove_urls "$text")
    
    # Step 2: Remove file paths
    text=$(remove_paths "$text")
    
    # Step 3: Remove code snippets
    text=$(remove_code "$text")
    
    # Step 4: Remove special characters
    text=$(remove_special_chars "$text")
    
    # Step 5: Optimize phrases
    text=$(optimize_phrases "$text")
    
    # Step 6: Truncate if needed
    if [[ "$mode" == "full" ]]; then
        text=$(truncate_for_voice "$text")
    fi
    
    echo "$text"
}

main "$@"
