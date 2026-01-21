# Obsidian Sync Launchd

使用 macOS launchd 实现 Obsidian 笔记仓库的自动同步，支持多设备冲突自动处理。

## 功能特性

- 🔄 自动检测更改并提交
- 📱 支持多设备同步，自动处理冲突
- ⏰ 每 3 分钟自动执行
- 📝 详细的日志记录
- 🔒 系统级定时任务，稳定可靠

## 快速开始

### 1. 克隆仓库

```bash
git clone https://github.com/twischen-dot/obsidian-sync-launchd.git
cd obsidian-sync-launchd
```

### 2. 配置路径

编辑 `obsidian-sync.sh`，修改 `REPO_DIR` 为你的 Obsidian 仓库路径：

```bash
REPO_DIR="/path/to/your/obsidian/vault"
```

### 3. 安装同步脚本

```bash
# 复制脚本到 home 目录
cp obsidian-sync.sh ~/.obsidian-sync.sh
chmod +x ~/.obsidian-sync.sh
```

### 4. 配置 launchd 定时任务

```bash
# 复制 plist 配置
mkdir -p ~/Library/LaunchAgents
cp com.example.obsidian-sync.plist ~/Library/LaunchAgents/

# 加载定时任务
launchctl load ~/Library/LaunchAgents/com.example.obsidian-sync.plist

# 验证是否运行
launchctl list | grep obsidian-sync
```

### 5. 测试同步

```bash
~/.obsidian-sync.sh
```

## 文件说明

| 文件 | 说明 |
|------|------|
| `obsidian-sync.sh` | 同步脚本 |
| `com.example.obsidian-sync.plist` | launchd 配置 |
| `README.md` | 说明文档 |

## 日志查看

```bash
# 同步日志
tail -f ~/.obsidian-sync.log

# 错误日志
tail -f ~/.obsidian-sync-error.log
```

## 手动命令

```bash
# 手动执行同步
~/.obsidian-sync.sh

# 重启定时任务
launchctl unload ~/Library/LaunchAgents/com.example.obsidian-sync.plist
launchctl load ~/Library/LaunchAgents/com.example.obsidian-sync.plist

# 查看定时任务状态
launchctl list | grep obsidian-sync
```

## 工作原理

```
┌─────────────────┐
│ launchd 定时任务 │
│   每 3 分钟     │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ 执行同步脚本     │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ 1. fetch 远程   │ ← 检查远程是否有更新
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ 2. 检查冲突     │ ← 对比本地和远程
└────────┬────────┘
         │
    ┌────┴────┐
    │         │
   有冲突    无冲突
    │         │
    ▼         ▼
┌───────┐   ┌───────┐
│ rebase│   │ add   │
├── commit     ├── commit
├── push    └── push
└───────┘
```

## 故障排除

**推送失败，提示 "git-lfs command not found"**

```bash
git lfs install
```

**同步日志显示 "error: failed to push"**

可能是网络问题，下一次定时任务会自动重试。

**冲突无法自动解决**

手动处理冲突后重试：

```bash
cd /path/to/obsidian/vault
git rebase --abort
git pull --rebase origin main
~/.obsidian-sync.sh
```

## 许可证

MIT License
