#!/usr/bin/env bash
set -euo pipefail

# Claude Code Skill Collections - 一键安装入口
#
# 用法:
#   curl -sSL https://raw.githubusercontent.com/<user>/skill-collections/main/install.sh | bash -s -- content-creator
#   curl -sSL https://raw.githubusercontent.com/<user>/skill-collections/main/install.sh | bash
#   bash install.sh content-creator
#   bash install.sh

REPO_BASE="https://raw.githubusercontent.com/akira82-ai/skill-collections/main"

show_help() {
    cat <<'EOF'

Claude Code Skill Collections - 一键安装

用法:
  curl -sSL <this-url> | bash -s -- <collection>
  bash install.sh <collection>

可用集合:
  content-creator    内容创作者 / Content Creator

示例:
  curl -sSL https://raw.githubusercontent.com/agiray/skill-collections/main/install.sh | bash -s -- content-creator

EOF
}

# 本地模式：直接执行目录中的脚本
run_local() {
    local collection="$1"
    local script="./collections/$collection/scripts/install.sh"

    if [ ! -f "$script" ]; then
        error "集合 '$collection' 不存在: $script"
    fi

    bash "$script"
}

# 远程模式：下载并执行
run_remote() {
    local collection="$1"
    local url="$REPO_BASE/collections/$collection/scripts/install.sh"
    local tmp
    tmp=$(mktemp)
    trap 'rm -f "$tmp"' EXIT

    log "正在下载 $collection 安装脚本..."
    if ! curl -fsSL "$url" -o "$tmp"; then
        error "下载失败: $url"
    fi

    bash "$tmp"
}

# --- 入口 ---
if [ $# -eq 0 ]; then
    show_help
    exit 0
fi

COLLECTION="$1"

if [ "$COLLECTION" = "-h" ] || [ "$COLLECTION" = "--help" ]; then
    show_help
    exit 0
fi

# 判断是本地还是远程执行
if [ -f "./collections/$COLLECTION/scripts/install.sh" ]; then
    run_local "$COLLECTION"
else
    run_remote "$COLLECTION"
fi
