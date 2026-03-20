# 🦞 OpenClaw Media Skills

让 OpenClaw 成为你的 NAS 影视库管家。

一套 OpenClaw Skills，通过 API 管理 Sonarr、Radarr、Bazarr、Jellyfin——不碰文件，只调接口。

## 包含的 Skills

| Skill | 用途 | 支持操作 |
|-------|------|----------|
| **sonarr** | 电视剧管理 | 查找 / 添加 / 搜索 / 队列 / 缺失集 / 日历 |
| **radarr** | 电影管理 | 查找 / 添加 / 搜索 / 队列 / 缺失片 / 日历 |
| **bazarr** | 字幕管理 | 缺失检测 / 搜索下载 / 历史 / 语言配置 |
| **jellyfin** | 媒体库管理 | 库浏览 / 扫描 / 搜索 / 播放状态 / 用户 |

## 依赖

- [Sonarr](https://sonarr.tv/) v3+ / v4
- [Radarr](https://radarr.video/) v3+ / v4
- [Bazarr](https://www.bazarr.media/) v1+
- [Jellyfin](https://jellyfin.org/) v10.8+
- `bash`、`curl`、`jq`、`python3`（NAS 上一般都有）

## 安装

### 方式一：手动复制

```bash
# 克隆仓库
git clone https://github.com/YOUR_USERNAME/openclaw-media-skills.git

# 复制到 OpenClaw skills 目录
cp -r openclaw-media-skills/{sonarr,radarr,bazarr,jellyfin} ~/.openclaw/skills/
```

### 方式二：ClawHub（推荐）

> 等上架 ClawHub 后可以用一行命令安装：
> ```bash
> openclaw skills install sonarr radarr bazarr jellyfin
> ```

## 配置

在你的 shell 配置（`~/.bashrc` 或 `~/.zshrc`）中添加环境变量：

```bash
# Sonarr
export SONARR_URL="http://your-nas:8989"
export SONARR_API_KEY="your-sonarr-api-key"

# Radarr
export RADARR_URL="http://your-nas:7878"
export RADARR_API_KEY="your-radarr-api-key"

# Bazarr
export BAZARR_URL="http://your-nas:6767"
export BAZARR_API_KEY="your-bazarr-api-key"

# Jellyfin
export JELLYFIN_URL="http://your-nas:8096"
export JELLYFIN_API_KEY="your-jellyfin-api-key"
```

**API Key 获取位置：**
- Sonarr / Radarr → Settings → General → Security → API Key
- Bazarr → Settings → General → Security → API Key
- Jellyfin → Dashboard → API Keys → New API Key

## 使用方式

### 直接调用脚本

```bash
# 列出所有电视剧
bash ~/.openclaw/skills/sonarr/scripts/sonarr.sh series list

# 搜索电影
bash ~/.openclaw/skills/radarr/scripts/radarr.sh movie lookup "Inception"

# 检查缺失字幕
bash ~/.openclaw/skills/bazarr/scripts/bazarr.sh movies missing

# 触发 Jellyfin 媒体库扫描
bash ~/.openclaw/skills/jellyfin/scripts/jellyfin.sh library scan
```

### 通过 OpenClaw 对话

安装后，你可以直接跟 OpenClaw 说：

- *"看看 Sonarr 里有哪些剧"*
- *"帮我找一下《星际穿越》然后添加到 Radarr"*
- *"Bazarr 里哪些电影缺中文字幕？"*
- *"Jellyfin 刷一下媒体库"*
- *"最近有什么剧要更新了？"*（Sonarr 日历）

## 自动化流程示例

```
Sonarr/Radarr 下载完成
    → Bazarr 自动匹配字幕
    → Jellyfin library scan 刷新
    → OpenClaw 通知你："xxx 已就绪，可观看"
```

可以配合 OpenClaw 的 cron 功能定时检查：
- 每天早上检查新增内容
- 每周检查字幕缺失情况
- 下载出错时即时通知

## 安全设计

- ✅ **纯 API 调用**：不直接操作文件系统，不重命名、不移动
- ✅ **环境变量存储密钥**：无硬编码凭据
- ✅ **只读默认**：列表、查询、搜索是安全操作
- ✅ **写操作需确认**：添加内容会提示确认
- ❌ **禁止删除**：不会删除任何文件

## 目录结构

```
openclaw-media-skills/
├── README.md
├── LICENSE
├── sonarr/
│   ├── SKILL.md
│   └── scripts/sonarr.sh
├── radarr/
│   ├── SKILL.md
│   └── scripts/radarr.sh
├── bazarr/
│   ├── SKILL.md
│   └── scripts/bazarr.sh
└── jellyfin/
    ├── SKILL.md
    └── scripts/jellyfin.sh
```

## 贡献

欢迎 PR！特别是：

- 支持更多 API 端点
- 增加 Emby 支持
- Prowlarr / Overseerr 集成
- 更多自动化 workflow 模板

## License

[MIT](LICENSE)
