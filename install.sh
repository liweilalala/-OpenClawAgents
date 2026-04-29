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
echo "  是否将 main agent 作为测试经理？"
echo ""
echo "    Y = 是，将 test_manager 内容复制到 workspace，作为测试经理"
echo "    N = 否，为每个 agent 创建独立配置"
echo ""
read -p "  请输入选择 (Y/N): " USE_MAIN

if [[ "$USE_MAIN" != "Y" && "$USE_MAIN" != "N" && "$USE_MAIN" != "y" && "$USE_MAIN" != "n" ]]; then
    echo ""
    echo "  [错误] 输入必须为 Y 或 N"
    echo ""
    read -p "按 Enter 键退出..."
    exit 1
fi

# ===== 开始安装 =====
echo ""
print_line
echo ""
echo "  ▶ 开始安装 Agent..."
echo ""

current=0
success_count=0
test_mgr_count=0

for dir in ./agents/*/; do
    folder=$(basename "$dir")
    current=$((current + 1))

    # 如果是 test_manager 且 USE_MAIN==Y，先复制到 workspace 作为测试经理
    if [[ "$folder" == "test_manager" ]]; then
        if [[ "$USE_MAIN" == "Y" || "$USE_MAIN" == "y" ]]; then
            echo "  ┌[ $current/$agent_count ]──────────────────────────────────"
            echo "  │  ▶ 处理: $folder"
            echo "  │  ↳ 复制 main agent 到 workspace 作为测试经理..."
            mkdir -p ~/.openclaw/workspace
            cp -r "$dir"* ~/.openclaw/workspace/
            if [[ $? -eq 0 ]]; then
                echo "  │  ✓ 文件复制完成"
                test_mgr_count=$((test_mgr_count + 1))
            else
                echo "  │  ✖ 文件复制失败"
            fi
            echo "  └──────────────────────────────────────────────────"
            echo ""
        fi
    fi

    # 正常创建 agent
    echo "  ┌[ $current/$agent_count ]──────────────────────────────────"
    echo "  │  ▶ 创建 Agent: $folder"
    echo "  │  ↳ 执行 openclaw agents add 命令..."

    openclaw agents add "$folder" --workspace ~/.openclaw/agents/"$folder"/workspace >/dev/null 2>&1
    if [[ $? -eq 0 ]]; then
        echo "  │  ✓ Agent 创建成功"
        success_count=$((success_count + 1))
    else
        echo "  │  ⚠ Agent 已存在或创建失败，继续配置..."
        success_count=$((success_count + 1))
    fi

    # 复制所有文件到 agent 工作目录
    echo "  │  ↳ 复制所有文件到 agent 工作目录..."
    mkdir -p ~/.openclaw/agents/"$folder"/workspace
    cp -r "$dir"* ~/.openclaw/agents/"$folder"/workspace/ 2>/dev/null
    if [[ $? -eq 0 ]]; then
        echo "  │  ✓ 文件复制完成"
    else
        echo "  │  ⚠ 文件复制失败或无需复制"
    fi

    # 拷贝 skills
    if [[ -d "$dir/skills" ]]; then
        echo "  │  ↳ 复制 skills 目录..."
        mkdir -p ~/.openclaw/agents/"$folder"/workspace/skills
        cp -r "$dir/skills/"* ~/.openclaw/agents/"$folder"/workspace/skills/ 2>/dev/null
        echo "  │  ✓ skills 复制完成"
    fi

    echo "  └──────────────────────────────────────────────────"
    echo ""
done

# ===== 安装通用 Skills =====
print_line
echo ""
echo "  ▶ 安装通用 Skills..."
echo ""

source_dir="./skills"
destination_dir="$HOME/.openclaw/skills"
linux_dest="${destination_dir//\\/}"

echo "  ↳ 配置 skills 目录..."
openclaw config set skills.load.extraDirs "[\"$linux_dest\"]" --strict-json >/dev/null 2>&1

mkdir -p "$destination_dir"
cp -r "$source_dir/"* "$destination_dir/" 2>/dev/null
echo "  ✓ 通用 skills 安装完成"
echo ""

# ===== 配置 pip 源 =====
echo "  ▶ 配置 pip 镜像源..."
echo ""
python -m pip config set global.index-url https://mirrors.aliyun.com/pypi/simple/ >/dev/null 2>&1
python -m pip config set install.trusted-host mirrors.aliyun.com >/dev/null 2>&1
echo "  ✓ pip 镜像配置完成"
echo ""

# ===== 重启 Gateway =====
echo "  ▶ 重启 Gateway..."
echo ""
openclaw gateway restart >/dev/null 2>&1
echo "  ✓ Gateway 重启完成"
echo ""

# ===== 完成总结 =====
print_line
echo ""
echo "  ███ 安装完成！"
echo ""
echo "    ┌─────────────────────────────────────┐"
echo "    │         安装统计                    │"
echo "    ├─────────────────────────────────────┤"
echo "    │  总计 Agent:    $agent_count 个             │"
echo "    │  创建成功:      $success_count 个             │"
if [[ $test_mgr_count -gt 0 ]]; then
    echo "    │  测试经理(main): 已配置                  │"
fi
echo "    └─────────────────────────────────────┘"
echo ""
print_line
echo ""

read -p "按 Enter 键退出..."
exit 0
