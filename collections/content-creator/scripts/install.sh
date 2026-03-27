#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SHARED_DIR="$(cd "$SCRIPT_DIR/../../../shared" && pwd)"

# shellcheck source=shared/installer.sh
source "$SHARED_DIR/installer.sh"

# --- 集合元数据 ---
COLLECTION_NAME="content-creator"
DISPLAY_NAME="内容创作者"

# 核心技能：plugin-key@marketplace
CORE_PLUGINS=(
    "superpowers@superpowers-marketplace"
    "elements-of-style@superpowers-marketplace"
    "episodic-memory@superpowers-marketplace"
)

# 推荐技能
OPTIONAL_PLUGINS=(
    "double-shot-latte@superpowers-marketplace"
)

# 需要的市场
MARKETPLACES=(
    "superpowers-marketplace:obra/superpowers-marketplace"
)

# --- Banner ---
cat <<'EOF'

  ╔═══════════════════════════════════════════════════════╗
  ║       Claude Code Skill Collection Installer          ║
  ║       内容创作者 / Content Creator Edition             ║
  ╚═══════════════════════════════════════════════════════╝

EOF

echo "  集合: $DISPLAY_NAME ($COLLECTION_NAME)"
echo ""
echo "  核心技能（将安装）:"
for p in "${CORE_PLUGINS[@]}"; do
    echo "    - $p"
done
echo ""
echo "  推荐技能（可选）:"
for p in "${OPTIONAL_PLUGINS[@]}"; do
    echo "    - $p"
done
echo ""

# --- Step 1: 检查依赖 ---
log "Step 1/6: 检查依赖..."
check_dependencies

# --- Step 2: 备份 ---
log "Step 2/6: 备份当前配置..."
backup_settings

# --- Step 3: 确认 ---
echo ""
read -rp "  是否继续安装？[Y/n] " confirm
if [[ "$confirm" =~ ^[Nn] ]]; then
    log "用户取消安装"
    exit 0
fi
echo ""

# --- Step 4: 添加市场 ---
log "Step 4/6: 添加必要的市场..."
for m in "${MARKETPLACES[@]}"; do
    IFS=':' read -r name repo <<< "$m"
    add_marketplace "$name" "$repo"
done

# --- Step 5: 启用插件 ---
log "Step 5/6: 启用核心技能..."
for p in "${CORE_PLUGINS[@]}"; do
    enable_plugin "$p"
done

# --- Step 6: 询问推荐技能 ---
log "Step 6/6: 推荐技能..."
echo ""
echo "  以下为推荐技能，按需安装:"
for p in "${OPTIONAL_PLUGINS[@]}"; do
    read -rp "    安装 $p? [y/N] " opt
    if [[ "$opt" =~ ^[Yy] ]]; then
        enable_plugin "$p"
    fi
done

# --- 完成 ---
echo ""
log "安装完成！"
echo ""
echo "  后续步骤:"
echo "    1. 重启 Claude Code 使配置生效"
echo "    2. 运行验证: bash $SCRIPT_DIR/verify.sh"
echo ""
