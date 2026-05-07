#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AGENTS_DIR="$SCRIPT_DIR/agents"
SKILLS_DEST="$SCRIPT_DIR/.claude/skills"

echo " ════════════════════════════════════════════════════════════"
echo ""
echo "  Claude Code Skills Installer"
echo ""
echo " ════════════════════════════════════════════════════════════"
echo ""

# 创建目标目录
if [ ! -d "$SKILLS_DEST" ]; then
    mkdir -p "$SKILLS_DEST"
    echo " ✓ 创建 .claude/skills 目录"
fi

skillCount=0
agentCount=0

if [ -d "$AGENTS_DIR" ]; then
    for agent_dir in "$AGENTS_DIR"/*/; do
        if [ -d "$agent_dir" ]; then
            agent_name=$(basename "$agent_dir")
            skills_src="$agent_dir/skills"

            if [ -d "$skills_src" ]; then
                agentCount=$((agentCount + 1))
                echo " ↳ 从 $agent_name 复制 skills..."

                for item in "$skills_src"/*; do
                    if [ -e "$item" ]; then
                        item_name=$(basename "$item")
                        cp -r "$item" "$SKILLS_DEST/"
                        skillCount=$((skillCount + 1))
                    fi
                done

                echo "   ✓ $agent_name skills 复制完成"
            fi
        fi
    done
fi

echo ""
echo " ════════════════════════════════════════════════════════════"
echo ""
echo " ███ 安装完成！"
echo ""
echo "   从 $agentCount 个 Agent 复制了 $skillCount 个 skills"
echo ""
echo " ════════════════════════════════════════════════════════════"
