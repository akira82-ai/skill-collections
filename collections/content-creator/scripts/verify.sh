#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SHARED_DIR="$(cd "$SCRIPT_DIR/../../../shared" && pwd)"

# shellcheck source=shared/installer.sh
source "$SHARED_DIR/installer.sh"

SETTINGS_FILE="$HOME/.claude/settings.json"

echo ""
echo "  验证内容创作者技能集合..."
echo ""

ERRORS=0

# 检查必需插件
REQUIRED_PLUGINS=(
    "superpowers@superpowers-marketplace"
    "elements-of-style@superpowers-marketplace"
    "episodic-memory@superpowers-marketplace"
)

echo "  [核心技能]"
for p in "${REQUIRED_PLUGINS[@]}"; do
    if verify_skill "$p"; then
        log "  [OK] $p"
    else
        warn "  [缺失] $p"
        ((ERRORS++))
    fi
done

# 检查市场
echo ""
echo "  [市场]"
if jq -e '.extraKnownMarketplaces["superpowers-marketplace"]' "$SETTINGS_FILE" &>/dev/null; then
    log "  [OK] superpowers-marketplace"
else
    warn "  [缺失] superpowers-marketplace"
    ((ERRORS++))
fi

# 检查 settings.json 是否有效 JSON
echo ""
echo "  [配置文件]"
if jq empty "$SETTINGS_FILE" 2>/dev/null; then
    log "  [OK] settings.json 格式有效"
else
    error "  [失败] settings.json 不是有效 JSON"
fi

echo ""
if [ "$ERRORS" -eq 0 ]; then
    log "验证通过！所有核心技能已正确安装。"
else
    warn "验证完成，发现 $ERRORS 个问题。"
    exit 1
fi
echo ""
