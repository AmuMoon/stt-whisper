# 硅基流动 STT 快速配置

## 🎉 好消息

硅基流动提供 **SenseVoice-Small** 语音识别 API，而且：
- ✅ **免费额度**（新用户有赠送）
- ✅ **中文顶尖**（阿里巴巴达摩院模型）
- ✅ **兼容 OpenAI API**（直接替换）
- ✅ **更大限制**（50MB/1小时，比OpenAI大一倍）

## 🔧 配置步骤

### 步骤 1：获取 API Key

你已经有账号了！直接获取 Key：

1. 访问 https://cloud.siliconflow.cn/account/ak
2. 点击 "新建 API Key"
3. 复制 Key（格式：`sk-...`）

### 步骤 2：设置环境变量

```bash
# 添加到 ~/.zshrc
echo 'export STT_PROVIDER=siliconflow' >> ~/.zshrc
echo 'export SILICONFLOW_API_KEY="sk-your-key"' >> ~/.zshrc

source ~/.zshrc
```

### 步骤 3：测试

```bash
# 直接测试
export SILICONFLOW_API_KEY="sk-your-key"
~/.openclaw/skills/stt-whisper/siliconflow-stt.sh /path/to/audio.ogg
```

## 📊 与其他厂商对比

| 厂商 | 免费额度 | 中文 | 价格 | 特点 |
|------|---------|------|------|------|
| **硅基流动** ⭐ | 有 | ⭐⭐⭐ | **超低** | 默认推荐 |
| 百度 | 5万次/月 | ⭐⭐⭐ | ¥0.006/次 | 备选 |
| 阿里云 | 2万分钟/月 | ⭐⭐⭐ | ¥0.0035/秒 | 备选 |
| OpenAI | 无 | ⭐⭐ | $0.006/分钟 | 海外 |

## 🚀 现在就可以用！

配置好后，给我发语音消息说：
> **"选A"**

我会：
1. 接收语音文件
2. 调用硅基流动 API
3. 显示：`🎤 [Voice]: "选A"`
4. Jarvis Triage 语音回复

## 支持的模型

- `FunAudioLLM/SenseVoiceSmall` - 默认，免费
- `TeleAI/TeleSpeechASR` - 备选

## API 文档

- https://docs.siliconflow.cn/cn/api-reference/audio/create-audio-transcriptions
