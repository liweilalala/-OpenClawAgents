const { execSync } = require('child_process');
const fs = require('fs');
const path = require('path');
const os = require('os');

// ===== 工具函数 =====
function printLine() {
    console.log(' ════════════════════════════════════════════════════════════');
}

function log(msg, color = 'white') {
    const colors = {
        green: '\x1b[32m',
        yellow: '\x1b[33m',
        red: '\x1b[31m',
        cyan: '\x1b[36m',
        magenta: '\x1b[35m',
        white: '\x1b[37m',
        gray: '\x1b[90m',
        reset: '\x1b[0m'
    };
    console.log(`${colors[color] || ''}${msg}${colors.reset}`);
}

function exec(cmd, silent = true) {
    try {
        execSync(cmd, { stdio: silent ? 'pipe' : 'inherit', shell: true });
        return true;
    } catch (e) {
        return false;
    }
}

function readLine(question) {
    return new Promise((resolve) => {
        const { Readline } = require('readline');
        const rl = Readline.createInterface({ input: process.stdin, output: process.stdout });
        rl.question(question, (answer) => {
            rl.close();
            resolve(answer.trim());
        });
    });
}

function removeDir(dir) {
    try {
        if (fs.existsSync(dir)) {
            fs.rmSync(dir, { recursive: true, force: true });
        }
        return true;
    } catch (e) {
        return false;
    }
}

function getOpenclawPath() {
    return path.join(os.homedir(), '.openclaw');
}

// ===== 主函数 =====
async function main() {
    console.clear();

    log(' ════════════════════════════════════════════════════════════', 'cyan');
    console.log('');
    log(' ████████ ███████ ███████ ████████ ', 'green');
    log('    ██    ██      ██         ██    ', 'green');
    log('    ██    █████   ███████    ██    ', 'green');
    log('    ██    ██           ██    ██    ', 'green');
    log('    ██    ███████ ███████    ██    ', 'green');
    console.log('');
    console.log('');
    log(' ██████  ██  ██████  ██ ████████  █████  ██      ', 'green');
    log(' ██   ██ ██ ██       ██    ██    ██   ██ ██      ', 'green');
    log(' ██   ██ ██ ██   ███ ██    ██    ███████ ██      ', 'green');
    log(' ██   ██ ██ ██    ██ ██    ██    ██   ██ ██      ', 'green');
    log(' ██████  ██  ██████  ██    ██    ██   ██ ███████ ', 'green');
    console.log('');
    console.log('');
    log(' ██   ██ ██    ██ ███    ███  █████  ███    ██ ', 'green');
    log(' ██   ██ ██    ██ ████  ████ ██   ██ ████   ██ ', 'green');
    log(' ███████ ██    ██ ██ ████ ██ ███████ ██ ██  ██ ', 'green');
    log(' ██   ██ ██    ██ ██  ██  ██ ██   ██ ██  ██ ██ ', 'green');
    log(' ██   ██  ██████  ██      ██ ██   ██ ██   ████ ', 'green');
    console.log('');
    log(' ════════════════════════════════════════════════════════════', 'cyan');
    console.log('');

    // ===== 统计信息 =====
    const agentsPath = path.join(__dirname, 'agents');
    let agentCount = 0;
    if (fs.existsSync(agentsPath)) {
        agentCount = fs.readdirSync(agentsPath, { withFileTypes: true })
            .filter(d => d.isDirectory()).length;
    }

    log('  ┌─────────────────────────────────────────────────────────┐', 'yellow');
    log(`  │                   检测到 ${agentCount} 个 Agent 目录                   │`, 'yellow');
    log('  └─────────────────────────────────────────────────────────┘', 'yellow');
    console.log('');

    // ===== 交互提示 =====
    log(' ⚠ 警告：此操作将删除所有 agent 并清理相关文件夹！', 'red');
    console.log('');

    let continueAction = await readLine('  确认卸载 (Y/N): ');
    if (continueAction.toUpperCase() !== 'Y') {
        console.log('');
        log(' [取消] 卸载已取消', 'yellow');
        console.log('');
        await readLine('按 Enter 键继续');
        process.exit(0);
    }

    // ===== 开始卸载 =====
    console.log('');
    log(' ════════════════════════════════════════════════════════════', 'cyan');
    console.log('');
    log(' ▶ 开始卸载 Agent...', 'green');
    console.log('');

    let current = 0;
    let successCount = 0;
    let failCount = 0;

    if (fs.existsSync(agentsPath)) {
        const agentFolders = fs.readdirSync(agentsPath, { withFileTypes: true })
            .filter(d => d.isDirectory());

        for (const folder of agentFolders) {
            current++;
            const folderName = folder.name;

            log(` ┌[ ${current}/${agentCount} ]──────────────────────────────────`, 'cyan');
            log(` │  ▶ 卸载 Agent: ${folderName}`, 'white');

            // 删除 agent
            const deleted = exec(`openclaw agents delete ${folderName} --force`);
            if (deleted) {
                log(' │  ✓ Agent 删除成功', 'green');
                successCount++;
            } else {
                log(' │  ⚠ Agent 不存在或删除失败', 'yellow');
                failCount++;
            }

            // 清理文件夹
            const agentPath = path.join(getOpenclawPath(), 'agents', folderName);
            if (fs.existsSync(agentPath)) {
                log(' │  ↳ 删除文件夹...', 'gray');
                if (removeDir(agentPath)) {
                    log(' │  ✓ 文件夹已删除', 'green');
                } else {
                    log(' │  ⚠ 文件夹删除失败', 'red');
                }
            } else {
                log(' │  ↳ 文件夹不存在，跳过', 'gray');
            }

            log(' └──────────────────────────────────────────────────', 'cyan');
            console.log('');
        }
    }

    // ===== 重启 Gateway =====
    log(' ▶ 重启 Gateway...', 'green');
    exec('openclaw gateway restart');
    log(' ✓ Gateway 重启完成', 'green');
    console.log('');

    // ===== 完成总结 =====
    log(' ════════════════════════════════════════════════════════════', 'cyan');
    console.log('');
    log(' ███ 卸载完成！', 'green');
    console.log('');
    log('   ┌─────────────────────────────────────┐', 'yellow');
    log('   │         卸载统计                    │', 'yellow');
    log('   ├─────────────────────────────────────┤', 'yellow');
    log(`   │  总计 Agent:    ${agentCount} 个             │`, 'yellow');
    log(`   │  删除成功:      ${successCount} 个             │`, 'yellow');
    log(`   │  删除失败:      ${failCount} 个               │`, 'yellow');
    log('   └─────────────────────────────────────┘', 'yellow');
    console.log('');
    log(' ════════════════════════════════════════════════════════════', 'cyan');
    console.log('');

    await readLine('按 Enter 键继续');
    process.exit(0);
}

main().catch(e => {
    console.error(e);
    process.exit(1);
});
