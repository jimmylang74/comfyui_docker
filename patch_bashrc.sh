#!/usr/bin/bash

apply_patch_bashrc() {
    local PATCH_FILE="${1:-patch_bashrc.txt}"
    local BASHRC_FILE="${2:-$HOME/.bashrc}"

    [ -f "$PATCH_FILE" ] || { echo "❌ Patch file not found"; return 1; }
    [ -f "$BASHRC_FILE" ] || touch "$BASHRC_FILE"

    # 提取 marker（忽略空行）
    local START_MARK END_MARK
    START_MARK="$(grep 'START >>>' "$PATCH_FILE" | head -n 1 | tr -d '\r')"
    END_MARK="$(grep 'END <<<' "$PATCH_FILE" | tail -n 1 | tr -d '\r')"

    [ -n "$START_MARK" ] || { echo "❌ START marker not found"; return 1; }
    [ -n "$END_MARK" ] || { echo "❌ END marker not found"; return 1; }

    local TMP_FILE
    TMP_FILE=$(mktemp)

    # 1️⃣ 删除旧 block + 压缩多余空行
    awk -v start="$START_MARK" -v end="$END_MARK" '
    BEGIN {in_block=0; blank=0}
    $0 == start {in_block=1; next}
    $0 == end   {in_block=0; next}

    !in_block {
        if ($0 ~ /^[[:space:]]*$/) {
            if (blank == 0) print "";  # 只保留一个空行
            blank=1
        } else {
            print
            blank=0
        }
    }
    ' "$BASHRC_FILE" > "$TMP_FILE"

    # 2️⃣ 确保文件结尾最多一个空行
    sed -i ':a;/^\n*$/{$d;N;ba' -e '}' "$TMP_FILE" 2>/dev/null || true

    # 3️⃣ 追加 patch（只加一个空行）
    {
        echo ""
        cat "$PATCH_FILE"
    } >> "$TMP_FILE"

    mv "$TMP_FILE" "$BASHRC_FILE"

    echo "✅ Patch applied from $PATCH_FILE → $BASHRC_FILE"
    if [[ $- == *i* ]]; then
      echo "source ~/.bashrc"
      source "$BASHRC_FILE"
    fi

}

apply_patch_bashrc $@
