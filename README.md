# STT-Whisper Skill

Multi-provider Speech-to-Text for OpenClaw - Convert voice messages to text.

Supports: 硅基流动, OpenAI Whisper, 百度智能云, 阿里云, Local Whisper

## Quick Start

```bash
# 1. Choose your provider (recommended: 硅基流动)
export STT_PROVIDER=siliconflow

# 2. Set credentials
export SILICONFLOW_API_KEY="sk-your-key"

# 3. Done! Send voice messages to OpenClaw
```

## Supported Providers

| Provider | Free Tier | Price | Chinese | API Format |
|----------|-----------|-------|---------|------------|
| **硅基流动** ⭐ | ✅ 有 | **免费/超低** | ⭐⭐⭐ | OpenAI兼容 |
| 百度智能云 | 50,000/月 | ¥0.006/次 | ⭐⭐⭐ | 百度专用 |
| 阿里云 | 20,000分钟/月 | ¥0.0035/秒 | ⭐⭐⭐ | 阿里专用 |
| OpenAI | ❌ 无 | $0.006/min | ⭐⭐ | OpenAI标准 |
| Local | ✅ 无限 | 免费 | ⭐⭐ | CLI工具 |

## Provider Setup

### 硅基流动 SiliconFlow ⭐ 推荐

**Why**: You already have an account! Free tier, best Chinese recognition, OpenAI-compatible API.

```bash
# 1. Get API Key from https://cloud.siliconflow.cn/account/ak
# 2. Set environment variable

export STT_PROVIDER=siliconflow
export SILICONFLOW_API_KEY="sk-your-key"

# Done! Start sending voice messages.
```

**Model**: `FunAudioLLM/SenseVoiceSmall` (阿里巴巴达摩院)

### 百度智能云

**Why**: Best Chinese recognition, large free tier, international access

```bash
# 1. Register at https://cloud.baidu.com/product/speech.html
# 2. Create app, get API Key & Secret Key
# 3. Claim free tier (50,000 calls/month)

export STT_PROVIDER=baidu
export BAIDU_API_KEY="your-api-key"
export BAIDU_SECRET_KEY="your-secret-key"
```

### 阿里云

```bash
export STT_PROVIDER=aliyun
export ALIYUN_ACCESS_KEY_ID="your-id"
export ALIYUN_ACCESS_KEY_SECRET="your-secret"
```

### OpenAI Whisper

```bash
export STT_PROVIDER=openai
export OPENAI_API_KEY="sk-..."
```

### Local Whisper

```bash
# Install first: pip install openai-whisper
export STT_PROVIDER=local
```

## Files

### Core Scripts
- `siliconflow-stt.sh` - SiliconFlow STT (recommended)
- `stt-multi.sh` - Multi-provider script (default: siliconflow)
- `whisper-transcribe.sh` - OpenAI Whisper only

### TTS & Voice (NEW)
- `siliconflow-tts.sh` - SiliconFlow TTS with auto-cleanup & text optimization
- `text-preprocess.sh` - Remove URLs/paths for better voice output
- `cleanup-media.sh` - Auto-clean old media files
- `VOICE-CONTENT-GUIDE.md` - TTS content optimization guide

### Documentation
- `PROVIDERS.md` - Detailed provider comparison
- `SILICONFLOW.md` - SiliconFlow quick start
- `INTEGRATION.md` - Jarvis Triage integration
- `SKILL.md` - OpenClaw skill definition

## 🎙️ TTS Features (New)

### Automatic Media Cleanup

Prevent disk space issues on Mac mini:

```bash
# View cleanup config
cat cleanup.conf

# Dry-run to see what would be deleted
./cleanup-media.sh --dry-run

# Clean up now
./cleanup-media.sh

# Emergency: delete all
./cleanup-media.sh --all
```

Default settings (retain 20 files, 7 days max, auto-cleanup after TTS).

### TTS Content Optimization

URLs and file paths are useless in voice output. Automatic preprocessing:

```bash
# Before: "部署完成: https://example.com"
# After:  "部署完成，网站已上线"

./text-preprocess.sh "Your text with URLs"
```

See `VOICE-CONTENT-GUIDE.md` for optimization principles.

## Documentation

- See `SILICONFLOW.md` for SiliconFlow quick start (you already have an account!)
- See `PROVIDERS.md` for detailed provider comparison
- See `INTEGRATION.md` for Jarvis Triage integration
- See `VOICE-CONTENT-GUIDE.md` for TTS content optimization
