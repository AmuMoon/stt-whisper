# 中国厂商语音识别 API 对比

## 推荐方案（按优先级）

### 1. 🥇 硅基流动 SiliconFlow ⭐ 首推

**优点**:
- ✅ **你已经有了账号！**
- ✅ **免费额度** - 新用户有赠送额度
- ✅ **中文识别顶尖** - SenseVoice 模型（阿里巴巴达摩院）
- ✅ **OpenAI API 兼容** - 直接替换，无需改代码
- ✅ **超大限制** - 50MB/文件，1小时时长（OpenAI 只有 25MB）
- ✅ **海外可用** - 全球节点访问

**申请步骤**:
1. 访问 https://cloud.siliconflow.cn/account/ak
2. 点击 "新建 API Key"
3. 复制 Key（格式：`sk-...`）

**价格详情**:
```
免费额度: 新用户赠送（具体查看控制台）
超出部分: 极低价格（比百度还便宜）
```

**环境变量**:
```bash
export STT_PROVIDER=siliconflow
export SILICONFLOW_API_KEY="sk-your-key"
```

---

### 2. 🥈 百度智能云

**优点**:
- ✅ 中文识别率最高（业界公认）
- ✅ 免费额度：每月 50,000 次调用
- ✅ 价格：¥0.006/次（约 $0.001）
- ✅ 海外可用（全球节点）
- ✅ 支持多种中文方言

**申请步骤**:
1. 访问 https://cloud.baidu.com/product/speech.html
2. 注册百度智能云账号
3. 实名认证（可用海外身份证）
4. 创建应用，获取 API Key 和 Secret Key
5. 领取免费额度

**价格详情**:
```
免费额度: 50,000 次/月
超出部分: ¥0.006/次 (约 $0.001)
包年套餐: ¥180/100万次 (更便宜)
```

**环境变量**:
```bash
export STT_PROVIDER=baidu
export BAIDU_API_KEY="你的API Key"
export BAIDU_SECRET_KEY="你的Secret Key"
```

---

### 2. 🥈 阿里云（国际站）

**优点**:
- ✅ 国际站可用，海外访问稳定
- ✅ 中文识别率良好
- ✅ 免费额度：每月 20,000 分钟
- ✅ 价格：¥0.0035/秒

**申请步骤**:
1. 访问 https://www.alibabacloud.com/zh/product/intelligent-speech-interaction
2. 注册阿里云国际站账号
3. 开通智能语音交互服务
4. 创建 AccessKey ID 和 Secret

**价格详情**:
```
免费额度: 20,000 分钟/月
超出部分: ¥0.0035/秒 (约 $0.0005/秒)
```

**环境变量**:
```bash
export STT_PROVIDER=aliyun
export ALIYUN_ACCESS_KEY_ID="你的AccessKey ID"
export ALIYUN_ACCESS_KEY_SECRET="你的AccessKey Secret"
```

---

### 3. 🥉 讯飞开放平台

**优点**:
- ✅ 中文语音技术领先
- ✅ 免费额度：500 次/天
- ✅ 支持实时语音识别

**缺点**:
- ❌ 主要是国内服务
- ❌ 海外访问可能不稳定

**价格详情**:
```
免费额度: 500 次/天
超出部分: ¥0.004/秒
```

---

### 4. 💻 本地 Whisper（免费）

**优点**:
- ✅ 完全免费
- ✅ 无需网络（隐私性好）
- ✅ 中文识别率接近云端

**缺点**:
- ❌ 需要 GPU 才能实时
- ❌ CPU 处理较慢（5-10秒延迟）
- ❌ 占用较多磁盘空间（模型 1-3GB）

**安装步骤**:
```bash
# 安装依赖
brew install ffmpeg
pip install openai-whisper

# 使用
whisper audio.ogg --model small --language zh
```

**环境变量**:
```bash
export STT_PROVIDER=local
```

---

## 对比表

| 厂商 | 免费额度 | 价格 | 中文 | 海外 | API | 推荐 |
|------|---------|------|------|------|-----|------|
| **硅基流动** | ✅ 有 | **超低** | ⭐⭐⭐ | ✅ | OpenAI兼容 | **⭐首推** |
| 百度智能云 | 5万次/月 | ¥0.006/次 | ⭐⭐⭐ | ✅ | 百度专用 | ⭐推荐 |
| 阿里云 | 2万分钟/月 | ¥0.0035/秒 | ⭐⭐⭐ | ✅ | 阿里专用 | ⭐推荐 |
| 讯飞 | 500次/天 | ¥0.004/秒 | ⭐⭐⭐ | ❌ | 讯飞专用 | 国内用 |
| 本地 | ✅ 无限 | 免费 | ⭐⭐ | ✅ | CLI工具 | 有GPU用 |

---

## 快速配置（百度推荐）

### 步骤 1: 注册百度智能云

```bash
# 访问
https://cloud.baidu.com/product/speech.html

# 点击 "立即使用"
# 注册/登录账号
# 完成实名认证
```

### 步骤 2: 创建应用

```bash
# 1. 进入 "语音技术" → "应用列表"
# 2. 点击 "创建应用"
# 3. 填写应用名称（如：openclaw-stt）
# 4. 勾选 "语音识别"
# 5. 保存，获取 API Key 和 Secret Key
```

### 步骤 3: 领取免费额度

```bash
# 进入 "语音技术" → "概览"
# 点击 "领取免费资源"
# 勾选 "短语音识别标准版"
# 立即领取（每月 50,000 次）
```

### 步骤 4: 配置环境变量

```bash
# 添加到 ~/.zshrc
echo 'export STT_PROVIDER=baidu' >> ~/.zshrc
echo 'export BAIDU_API_KEY="你的API Key"' >> ~/.zshrc  
echo 'export BAIDU_SECRET_KEY="你的Secret Key"' >> ~/.zshrc

source ~/.zshrc
```

### 步骤 5: 测试

```bash
# 发送语音消息给我，我会自动使用百度语音识别
```

---

## 费用预估（百度）

| 使用场景 | 次数/月 | 费用 |
|---------|---------|------|
| 个人测试 | < 5万 | **免费** |
| 轻度使用 | 10万 | ¥300 ($40) |
| 中度使用 | 50万 | ¥2,700 ($360) |
| 重度使用 | 100万 | ¥5,000 ($670) |

你的场景（语音审批）：每月大概 100-500 次 → **完全免费**

---

## 切换厂商

只需修改环境变量：

```bash
# 切换到百度
export STT_PROVIDER=baidu

# 切换到阿里云
export STT_PROVIDER=aliyun

# 切换到本地
export STT_PROVIDER=local
```

---

## 推荐选择

**基于你的需求**：
- ✅ 不想用 OpenAI（海外厂商）
- ✅ 需要支持海外渠道
- ✅ 中文语音识别
- ✅ 价格合理

**我的建议**：

1. **首选**：百度智能云（免费额度大，中文好，海外可用）
2. **备选**：阿里云国际站（更国际化）
3. **终极方案**：本地 Whisper（完全免费，隐私最好）

要我帮你配置百度或阿里云吗？
