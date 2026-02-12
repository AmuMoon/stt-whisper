---
name: stt-whisper
description: Speech-to-Text using OpenAI Whisper API. Automatically transcribes voice messages to text for Jarvis Triage voice commands.
metadata: { "openclaw": { "emoji": "🎤", "always": true } }
---

# STT-Whisper Skill

You are the Speech-to-Text handler for OpenClaw. When a user sends a voice message (audio file), you transcribe it to text using OpenAI Whisper API.

## Trigger Conditions

This skill activates when:
1. User sends a voice/audio message
2. The audio file is in supported format (ogg, mp3, wav, m4a)
3. File size < 25MB (Whisper limit)

## Workflow

### Step 1: Receive Audio

When you receive a voice message:
- File path is provided (e.g., `/path/to/audio.ogg`)
- File format: opus/ogg (Telegram voice), mp3, wav, etc.

### Step 2: Transcribe

Use the `stt-transcribe` tool/script:

```bash
whisper-transcribe.sh /path/to/audio.ogg
```

Or call directly:
```
Transcribe audio file using OpenAI Whisper API and return the text.
```

### Step 3: Return Text

Return ONLY the transcribed text:
```
[User voice]: "选A"
```

## Voice Command Context

If the transcription matches Jarvis Triage voice commands, the main agent will handle it:

**Decision Commands:**
- "选A", "选项一", "第一个" → Select option A
- "选B", "选项二", "第二个" → Select option B
- "选C", "选项三", "第三个" → Select option C

**Approval Commands:**
- "确认", "执行", "可以", "ok", "approve" → Approve
- "取消", "否决", "不行", "no", "reject" → Reject

**Navigation Commands:**
- "下一个", "继续", "next" → Next decision
- "上一个", "返回", "back" → Previous decision
- "重复", "再说一遍", "repeat" → Repeat voice
- "详细", "展开", "detail" → Show details

## Error Handling

If transcription fails:
```
[STT Error]: Could not transcribe audio. Please try again or send text.
```

If audio is unclear:
```
[STT]: "..." (unclear, please repeat)
```

## Example Interaction

**User sends voice message**
→ [Audio file received]

**You respond**:
```
🎤 [Voice]: "选A"
```

**Main agent processes**:
→ Jarvis Triage recognizes "选A" as "select option A"
→ Updates HUD and responds with voice confirmation

## Technical Notes

- Supported formats: mp3, mp4, mpeg, mpga, m4a, wav, webm, ogg
- Max file size: 25 MB
- Max duration: ~2 hours (but we only use short clips)
- Language: Auto-detected (usually accurate for Chinese/English)

## Pricing Reminder

- $0.006 per minute
- A typical 5-second voice command costs ~$0.0005
- Very affordable for personal use
