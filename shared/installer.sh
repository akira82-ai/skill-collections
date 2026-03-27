# 共享安装函数库
# 被 install.sh 和 verify.sh source 引用

SETTINGS_FILE="$HOME/.claude/settings.json"
BACKUP_FILE="$HOME/.claude/settings.json.backup.$(date +%Y%m%d_%H%M%S)"

log() {
    echo "[$(date '+%H:%M:%S')] $*"
}

warn() {
    echo "[$(date '+%H:%M:%S')] WARNING: $*" >&2
}

error() {
    echo "[$(date '+%H:%M:%S')] ERROR: $*" >&2
    exit 1
}

check_dependencies() {
    local missing=()
    for cmd in git curl jq; do
        if ! command -v "$cmd" &>/dev/null; then
            missing+=("$cmd")
        fi
    done
    if [ ${#missing[@]} -gt 0 ]; then
        error "缺少依赖: ${missing[*]}。请先安装后再试。"
    fi
    log "依赖检查通过"
}

backup_settings() {
    if [ -f "$SETTINGS_FILE" ]; then
        cp "$SETTINGS_FILE" "$BACKUP_FILE"
        log "已备份 settings.json -> $(basename "$BACKUP_FILE")"
    else
        mkdir -p "$(dirname "$SETTINGS_FILE")"
        echo '{}' > "$SETTINGS_FILE"
        log "创建新的 settings.json"
    fi
}

# 向 settings.json 的 enabledPlugins 添加条目
enable_plugin() {
    local plugin_key="$1"
    local current
    current=$(jq -r '.enabledPlugins // {}' "$SETTINGS_FILE")

    if echo "$current" | jq -e --arg k "$plugin_key" '.[$k] == true' &>/dev/null; then
        log "  [跳过] $plugin_key 已启用"
        return 0
    fi

    local tmp
    tmp=$(jq --arg k "$plugin_key" '.enabledPlugins[$k] = true' "$SETTINGS_FILE")
    echo "$tmp" > "$SETTINGS_FILE"
    log "  [已启用] $plugin_key"
}

# 向 settings.json 的 extraKnownMarketplaces 添加市场
add_marketplace() {
    local name="$1"
    local repo="$2"

    local current
    current=$(jq -r '.extraKnownMarketplaces // {}' "$SETTINGS_FILE")

    if echo "$current" | jq -e --arg n "$name" 'has($n)' &>/dev/null; then
        log "  [跳过] 市场 $name 已存在"
        return 0
    fi

    local tmp
    tmp=$(jq --arg n "$name" --arg r "$repo" \
        '.extraKnownMarketplaces[$n] = {"source": {"source": "github", "repo": $r}}' \
        "$SETTINGS_FILE")
    echo "$tmp" > "$SETTINGS_FILE"
    log "  [已添加] 市场 $name"
}

# 验证单个技能是否可用
verify_skill() {
    local plugin_key="$1"
    if jq -e --arg k "$plugin_key" '.enabledPlugins[$k] == true' "$SETTINGS_FILE" &>/dev/null; then
        return 0
    else
        return 1
    fi
}
