const { execSync } = require('child_process');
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

function copyDir(src, dest) {
    try {
        if (!fs.existsSync(src)) return false;
        if (!fs.existsSync(dest)) {
            fs.mkdirSync(dest, { recursive: true });
        }
        const entries = fs.readdirSync(src, { withFileTypes: true });
        for (const entry of entries) {
            const srcPath = path.join(src, entry.name);
            const destPath = path.join(dest, entry.name);
            if (entry.isDirectory()) {
                copyDir(srcPath, destPath);
            } else {
                fs.copyFileSync(srcPath, destPath);
            }
        }
        return true;
    } catch (e) {
        return false;
    }
}

function main() {
    console.clear();
    log(' ════════════════════════════════════════════════════════════', 'cyan');
    console.log('');
    log('  Claude Code Skills Installer', 'green');
    console.log('');
    log(' ════════════════════════════════════════════════════════════', 'cyan');
    console.log('');

    const agentsPath = path.join(__dirname, 'agents');
    const skillsDest = path.join(__dirname, '.claude', 'skills');

    // 创建目标目录
    if (!fs.existsSync(skillsDest)) {
        fs.mkdirSync(skillsDest, { recursive: true });
        log(' ✓ 创建 .claude/skills 目录', 'green');
    }

    let skillCount = 0;
    let agentCount = 0;

    if (fs.existsSync(agentsPath)) {
        const agentFolders = fs.readdirSync(agentsPath, { withFileTypes: true })
            .filter(d => d.isDirectory());

        for (const folder of agentFolders) {
            const skillsSrc = path.join(agentsPath, folder.name, 'skills');
            if (fs.existsSync(skillsSrc)) {
                agentCount++;
                log(` ↳ 从 ${folder.name} 复制 skills...`, 'gray');

                const entries = fs.readdirSync(skillsSrc, { withFileTypes: true });
                for (const entry of entries) {
                    const srcPath = path.join(skillsSrc, entry.name);
                    const destPath = path.join(skillsDest, entry.name);

                    if (entry.isDirectory()) {
                        if (copyDir(srcPath, destPath)) {
                            skillCount++;
                        }
                    } else {
                        fs.copyFileSync(srcPath, destPath);
                        skillCount++;
                    }
                }
                log(`   ✓ ${folder.name} skills 复制完成`, 'green');
            }
        }
    }

    console.log('');
    log(' ════════════════════════════════════════════════════════════', 'cyan');
    console.log('');
    log(' ███ 安装完成！', 'green');
    console.log('');
    log(`   从 ${agentCount} 个 Agent 复制了 ${skillCount} 个 skills`, 'yellow');
    console.log('');
    log(' ════════════════════════════════════════════════════════════', 'cyan');
}

main();
