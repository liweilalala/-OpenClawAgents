const fs = require('fs');
const path = require('path');

function log(msg, color = 'white') {
    const colors = {
        green: '\x1b[32m',
        yellow: '\x1b[33m',
        red: '\x1b[31m',
        cyan: '\x1b[36m',
        gray: '\x1b[90m',
        white: '\x1b[37m',
        reset: '\x1b[0m'
    };
    console.log(`${colors[color] || ''}${msg}${colors.reset}`);
}

function removeDir(dir) {
    try {
        if (fs.existsSync(dir)) {
            fs.rmSync(dir, { recursive: true, force: true });
            return true;
        }
        return false;
    } catch (e) {
        return false;
    }
}

function main() {
    console.clear();
    log(' ════════════════════════════════════════════════════════════', 'cyan');
    console.log('');
    log('  Claude Code Skills Uninstaller', 'red');
    console.log('');
    log(' ════════════════════════════════════════════════════════════', 'cyan');
    console.log('');

    const skillsDest = path.join(__dirname, '.claude', 'skills');

    if (fs.existsSync(skillsDest)) {
        if (removeDir(skillsDest)) {
            log(' ✓ .claude/skills 目录已删除', 'green');
        } else {
            log(' ✖ 删除失败', 'red');
        }
    } else {
        log(' .claude/skills 目录不存在，无需卸载', 'gray');
    }

    console.log('');
    log(' ════════════════════════════════════════════════════════════', 'cyan');
    console.log('');
}

main();
