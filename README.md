# STT-Whisper Skill

OpenAI Whisper API integration for OpenClaw - Convert voice messages to text.

## Overview

This skill enables OpenClaw to understand voice messages by transcribing them to text using OpenAI's Whisper API.

## Installation

1. Get OpenAI API key from https://platform.openai.com/api-keys
2. Set environment variable: `export OPENAI_API_KEY=your_key`
3. Install the skill

## Usage

When a voice message is received, this skill automatically:
1. Downloads the audio file
2. Sends to Whisper API for transcription
3. Returns text to the main agent

## Configuration

```bash
# Required
export OPENAI_API_KEY="sk-..."

# Optional (defaults shown)
export WHISPER_MODEL="whisper-1"  # or "gpt-4o-transcribe"
export WHISPER_LANGUAGE="zh"      # auto-detect if not set
```

## API Pricing

- **$0.006 per minute** (rounded to nearest second)
- Example: 5-second voice command = $0.0005
- Free tier: No, but very cheap

## Supported Languages

- Chinese (Mandarin) ✅
- English ✅
- 96+ languages total

## Files

- `whisper-transcribe.sh` - Main transcription script
- `SKILL.md` - Skill documentation
- `README.md` - This file
