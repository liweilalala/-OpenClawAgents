#!/bin/bash

# ===== 打印装饰线 =====
print_line() {
    echo "════════════════════════════════════════════════════════════"
}

# ===== 清除屏幕 =====
clear

# ===== 主程序 =====
print_line
echo ""
echo " _____         _     ____  _       _ _        _ "
echo "|_   _|__  ___| |_  |  _ \\(_) __ _(_) |_ __ _| |"
echo "  | |/ _ \\/ __| __| | | | | |/ _\` | | __/ _\` | |"
echo "  | |  __/\\__ \\ |_  | |_| | | (_| | | || (_| | |"
echo "  |_|\\___||___/\\__| |____/|_|\\__, |_|\\__\\__,_|_|"
echo "                             |___/              "
echo " _   _                             "
echo "| | | |_   _ _ __ ___   __ _ _ __  "
echo "| |_| | | | | '_ \` _ \\ / _\` | '_ \\ "
echo "|  _  | |_| | | | | | | (_| | | | |"
echo "|_| |_|\\__,_|_| |_| |_|\\__,_|_| |_|"
echo ""
print_line
echo ""

# ===== 统计信息 =====
agent_count=$(find "./agents" -maxdepth 1 -type d | tail -n +2 | wc -l)

echo "  ┌─────────────────────────────────────────────────────────┐"
echo "  │                   检测到 $agent_count 个 Agent 目录                   │"
echo "  └─────────────────────────────────────────────────────────┘"
echo ""

# ===== 交互提示 =====
echo "  ⚠ 警告：此操作将删除所有 agent 并清理相关文件夹！"
echo ""
read -p "  确认卸载 (Y/N): " CONTINUE

if [[ "$CONTINUE" != "Y" && "$CONTINUE" != "y" ]]; then
    echo ""
    echo "  [取消] 卸载已取消"
    echo ""
    read -p "按 Enter 键退出..."
    exit 0
fi

# ===== 开始卸载 =====
echo ""
print_line
echo ""
echo "  ▶ 开始卸载 Agent..."
echo ""

current=0
success_count=0
fail_count=0

for dir in ./agents/*/; do
    folder=$(basename "$dir")
    current=$((current + 1))

    echo "  ┌[ $current/$agent_count ]──────────────────────────────────"
    echo "  │  ▶ 卸载 Agent: $folder"

    # 删除 agent
    openclaw agents delete "$folder" --force >/dev/null 2>&1
    if [[ $? -eq 0 ]]; then
        echo "  │  ✓ Agent 删除成功"
        success_count=$((success_count + 1))
    else
        echo "  │  ⚠ Agent 不存在或删除失败"
        fail_count=$((fail_count + 1))
    fi

    # 清理文件夹
    if [[ -d "$HOME/.openclaw/agents/$folder" ]]; then
        echo "  │  ↳ 删除文件夹..."
        rm -rf "$HOME/.openclaw/agents/$folder" 2>/dev/null
        if [[ -d "$HOME/.openclaw/agents/$folder" ]]; then
            echo "  │  ⚠ 文件夹删除失败"
        else
            echo "  │  ✓ 文件夹已删除"
        fi
    else
        echo "  │  ↳ 文件夹不存在，跳过"
    fi

    echo "  └──────────────────────────────────────────────────"
    echo ""
done

# ===== 重启 Gateway =====
echo "  ▶ 重启 Gateway..."
openclaw gateway restart >/dev/null 2>&1
echo "  ✓ Gateway 重启完成"
echo ""

# ===== 完成总结 =====
print_line
echo ""
echo "  ███ 卸载完成！"
echo ""
echo "    ┌─────────────────────────────────────┐"
echo "    │         卸载统计                    │"
echo "    ├─────────────────────────────────────┤"
echo "    │  总计 Agent:    $agent_count 个             │"
echo "    │  删除成功:      $success_count 个             │"
echo "    │  删除失败:      $fail_count 个               │"
echo "    └─────────────────────────────────────┘"
echo ""
print_line
echo ""

read -p "按 Enter 键退出..."
exit 0
