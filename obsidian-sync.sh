#!/bin/bash

# Obsidian 自动同步脚本
# 每 3 分钟检查并提交更改，推送到 GitHub
# 支持自动处理多设备同步冲突

# 设置 PATH，确保能找到 git-lfs
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/local/sbin:/usr/sbin:/sbin"

export CI=true
export DEBIAN_FRONTEND=noninteractive
export GIT_TERMINAL_PROMPT=0
export GCM_INTERACTIVE=never
export HOMEBREW_NO_AUTO_UPDATE=1
export GIT_EDITOR=:
export EDITOR=:
export VISUAL=''
export GIT_SEQUENCE_EDITOR=:
export GIT_MERGE_AUTOEDIT=no
export GIT_PAGER=cat
export PAGER=cat
export npm_config_yes=true
export PIP_NO_INPUT=1
export YARN_ENABLE_IMMUTABLE_INSTALLS=false
export GIT_AUTHOR_DATE="$(date '+%Y-%m-%d %H:%M:%S')"
export GIT_COMMITTER_DATE="$(date '+%Y-%m-%d %H:%M:%S')"

# 日志函数
log_info() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

log_error() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] ERROR: $1" >> ~/.obsidian-sync-error.log
}

# ⚠️ 修改这里：设置你的 Obsidian 仓库路径
REPO_DIR="/path/to/your/obsidian/vault"

cd "$REPO_DIR" || exit 1

# 确保 Git LFS 已初始化
git lfs install 2>/dev/null

# 拉取远程最新更改（处理多设备同步）
git fetch origin main 2>&1 | head -3

# 获取本地和远程的提交数量差异
LOCAL_HEAD=$(git rev-parse HEAD)
REMOTE_HEAD=$(git rev-parse origin/main 2>/dev/null)

if [ "$LOCAL_HEAD" != "$REMOTE_HEAD" ]; then
    # 本地和远程有差异，检查谁领先
    LOCAL_COMMITS=$(git rev-list --count HEAD ^origin/main 2>/dev/null || echo 0)
    REMOTE_COMMITS=$(git rev-list --count origin/main ^HEAD 2>/dev/null || echo 0)

    if [ "$REMOTE_COMMITS" -gt 0 ]; then
        log_info "远程有新提交，正在合并..."
        # 用 rebase 合并远程更改，保留本地提交在顶部
        if git rebase origin/main; then
            log_info "合并成功"
        else
            log_error "合并冲突，请手动处理"
            log_info "可运行: git rebase --abort && git pull --rebase origin main"
            exit 1
        fi
    fi
fi

# 检查是否有更改
if [ -n "$(git status --porcelain)" ]; then
    log_info "发现更改，正在提交..."
    git add .
    git commit -m "vault backup: $(date '+%Y-%m-%d %H:%M')"

    # 推送前再次检查远程
    git fetch origin main 2>/dev/null
    LOCAL_HEAD=$(git rev-parse HEAD)
    REMOTE_HEAD=$(git rev-parse origin/main 2>/dev/null)

    if [ "$LOCAL_HEAD" != "$REMOTE_HEAD" ]; then
        log_info "远程有新变化，再次合并..."
        git rebase origin/main
    fi

    if git push origin main; then
        log_info "同步完成"
    else
        log_error "推送失败"
    fi
else
    log_info "无更改"
fi
