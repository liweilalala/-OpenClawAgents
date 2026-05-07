#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_DEST="$SCRIPT_DIR/.claude/skills"

echo " ════════════════════════════════════════════════════════════"
echo ""
echo "  Claude Code Skills Uninstaller"
echo ""
echo " ════════════════════════════════════════════════════════════"
echo ""

if [ -d "$SKILLS_DEST" ]; then
    rm -rf "$SKILLS_DEST"
    echo " ✓ .claude/skills 目录已删除"
else
    echo " .claude/skills 目录不存在，无需卸载"
fi

echo ""
echo " ════════════════════════════════════════════════════════════"
