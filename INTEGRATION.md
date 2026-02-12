# Jarvis Triage + Voice Input Integration

This guide explains how to integrate speech-to-text with Jarvis Triage for complete voice interaction.

## Architecture

```
User Voice → Telegram → OpenClaw → STT-Whisper → Text
                                              ↓
User ← [Voice Response] ← Jarvis Triage ← Command
```

## Setup Steps

### Step 1: Get OpenAI API Key

1. Visit https://platform.openai.com/api-keys
2. Sign up / Log in to OpenAI account
3. Click "Create new secret key"
4. Copy the key (starts with `sk-`)
5. **Add payment method** (required, but usage is very cheap)

**Cost Estimate**:
- 5-second voice command: ~$0.0005
- 100 voice commands/month: ~$0.05
- Very affordable for personal use

### Step 2: Configure Environment

Add to your shell profile (`~/.zshrc` or `~/.bashrc`):

```bash
# OpenAI Whisper API
export OPENAI_API_KEY="sk-your-key-here"

# Optional: Default language
export WHISPER_LANGUAGE="zh"  # Chinese
```

Then reload:
```bash
source ~/.zshrc
```

### Step 3: Install STT-Whisper Skill

```bash
# Link to OpenClaw skills
cd ~/Projects/stt-whisper
ln -sf "$(pwd)" ~/.openclaw/skills/stt-whisper

# Verify
cd ~/.openclaw/skills/stt-whisper
./whisper-transcribe.sh --help
```

### Step 4: Update Jarvis Triage

Jarvis Triage already supports voice commands. Once STT is enabled, the flow is:

1. You send voice message
2. STT-Whisper transcribes to text
3. Jarvis Triage processes the command
4. You receive voice + text response

## Usage Examples

### Example 1: Complete Voice Approval

**You**: [Voice] "审批这个plan"

**System**:
```
🎤 [STT]: "审批这个plan"
🔧 [Triage]: "认证迁移，分7步。两个决策..."
🔊 [Voice]: (plays audio)
```

**You**: [Voice] "选A"

**System**:
```
🎤 [STT]: "选A"
✅ [Triage]: "已选择 Cookie"
🔊 [Voice]: (plays confirmation)
```

**You**: [Voice] "确认执行"

**System**:
```
🎤 [STT]: "确认执行"
🚀 [Triage]: "Plan已批准，开始执行"
🔊 [Voice]: (plays execution start)
```

### Example 2: Voice Command Reference

All these voice commands work:

| Say | Meaning |
|-----|---------|
| "选A" / "选项一" | Select option A |
| "选B" / "选项二" | Select option B |
| "确认" / "执行" | Approve |
| "取消" / "否决" | Reject |
| "下一个" / "继续" | Next decision |
| "重复" / "再说一遍" | Repeat voice |
| "详细" / "展开" | Show details |

## Testing

### Test STT Alone

```bash
# Record a test audio (macOS)
ffmpeg -f avfoundation -i ":0" -t 5 test.wav

# Transcribe
export OPENAI_API_KEY="sk-..."
~/.openclaw/skills/stt-whisper/whisper-transcribe.sh test.wav
```

### Test Full Flow

1. Send voice message to OpenClaw: "选A"
2. Should receive: "🎤 [Voice]: 选A"
3. Then Jarvis Triage responds with voice confirmation

## Troubleshooting

### "Error: OPENAI_API_KEY not set"

**Solution**: Set the environment variable
```bash
export OPENAI_API_KEY="sk-..."
```

### "Error: API request failed"

**Possible causes**:
1. Invalid API key → Check key at https://platform.openai.com/api-keys
2. No payment method → Add card at https://platform.openai.com/settings/organization/billing/overview
3. Rate limit → Wait a moment and retry

### Transcription is wrong

**Tips**:
- Speak clearly and at normal speed
- Use simple commands ("选A" not "我觉得选A比较好")
- Avoid background noise
- For Chinese, set `WHISPER_LANGUAGE=zh`

## Privacy Note

- Audio files are sent to OpenAI's API for transcription
- OpenAI retains data according to their policy: https://openai.com/privacy
- For sensitive content, use text commands instead

## Alternative: Local Whisper

If you prefer not using cloud API, you can run Whisper locally:

```bash
# Requires Python and ffmpeg
pip install openai-whisper
whisper audio.ogg --model small --language zh
```

**Pros**: Free, no internet required, private  
**Cons**: Requires GPU for speed, more setup

## Integration Status

| Component | Status |
|-----------|--------|
| Jarvis Triage (voice output) | ✅ Ready |
| STT-Whisper (voice input) | ✅ Ready |
| Full voice loop | 🔄 Ready to test |

## Next Steps

1. ✅ Get OpenAI API key
2. ✅ Set OPENAI_API_KEY environment variable
3. ✅ Install stt-whisper skill
4. 🔄 Test voice message → text → response
5. 🔄 Test full Jarvis Triage workflow with voice

Ready to test?
