---
name: stt-whisper
description: Speech-to-Text & Text-to-Speech using SiliconFlow API. Full voice loop for Jarvis Triage - transcribe input and generate voice responses.
metadata: { "openclaw": { "emoji": "🎤", "always": true } }
---

# STT-Whisper Skill

You are the Speech-to-Text and Text-to-Speech handler for OpenClaw. This skill enables complete voice interaction with Jarvis Triage.

**Features**:
- **STT** (Speech-to-Text): Convert user voice messages to text using SiliconFlow SenseVoice
- **TTS** (Text-to-Speech): Generate voice responses using SiliconFlow MOSS-TTSD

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

### Step 2: Transcribe (STT)

Use SiliconFlow SenseVoice for transcription:

```bash
siliconflow-stt.sh /path/to/audio.ogg
```

**Model**: `FunAudioLLM/SenseVoiceSmall` (Alibaba Damo Academy)
**Language**: Auto-detected (excellent for Chinese)

### Step 3: Process Command

Return transcribed text:
```
🎤 [Voice]: "选A"
```

Main agent (Jarvis Triage) processes the command.

### Step 4: Generate Response (TTS)

When voice response is needed:

```bash
siliconflow-tts.sh "已选择选项A，开始执行" /tmp/response.mp3
```

**Model**: `fnlp/MOSS-TTSD-v0.5`
**Voice Options**:
- `fnlp/MOSS-TTSD-v0.5:anna` (female, default)
- `fnlp/MOSS-TTSD-v0.5:alex` (male)
- `fnlp/MOSS-TTSD-v0.5:bella`, `benjamin`, `charles`, `claire`, `david`, `diana`

### Step 5: Send Voice Response

Use message tool to send the generated MP3:
```
message(media="/tmp/response.mp3", caption="✅ 已选择A")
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
