const { execSync, spawn } = require('child_process');
const fs = require('fs');
const path = require('path');
const os = require('os');

// ===== 工具函数 =====
function printLine() {
    console.log(' ════════════════════════════════════════════════════════════');
}

function centerText(text, width) {
    const textLen = [...text].length;
    const padding = width - textLen;
    const leftPad = Math.floor(padding / 2);
    return ' '.repeat(leftPad) + text + ' '.repeat(padding - leftPad);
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
        const readline = require('readline');
        const rl = readline.createInterface({ input: process.stdin, output: process.stdout });
        rl.question(question, (answer) => {
            rl.close();
            resolve(answer.trim());
        });
    });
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
log(`  │${centerText(`检测到 ${agentCount} 个 Agent 目录`, 57)}│`, 'yellow');
log('  └─────────────────────────────────────────────────────────┘', 'yellow');
    console.log('');

    // ===== 交互提示 =====
    log('  是否将 main agent 作为测试经理？', 'white');
    console.log('');
    log('   Y = 是，将 test_manager 内容复制到 workspace，作为测试经理', 'gray');
    log('   N = 否，为每个 agent 创建独立配置', 'gray');
    console.log('');

    let useMain = await readLine('  请输入选择 (Y/N): ');
    if (useMain.toUpperCase() !== 'Y' && useMain.toUpperCase() !== 'N') {
        console.log('');
        log(' [错误] 输入必须为 Y 或 N', 'red');
        console.log('');
        await readLine('按 Enter 键继续');
        process.exit(1);
    }

    // ===== 开始安装 =====
    console.log('');
    log(' ════════════════════════════════════════════════════════════', 'cyan');
    console.log('');
    log(' ▶ 开始安装 Agent...', 'green');
    console.log('');

    let current = 0;
    let successCount = 0;
    let testMgrCount = 0;

    if (fs.existsSync(agentsPath)) {
        const agentFolders = fs.readdirSync(agentsPath, { withFileTypes: true })
            .filter(d => d.isDirectory());

        for (const folder of agentFolders) {
            current++;
            const folderName = folder.name;
            let skipRest = false;

            // 如果是 test_manager 且 USE_MAIN==Y，先复制到 workspace 作为测试经理
            if (folderName === 'test_manager' && useMain.toUpperCase() === 'Y') {
                log(` ┌[ ${current}/${agentCount} ]──────────────────────────────────`, 'cyan');
                log(` │  ▶ 处理: ${folderName}`, 'white');
                log(` │  ↳ 复制 main agent 到 workspace 作为测试经理...`, 'gray');

                const workspacePath = path.join(getOpenclawPath(), 'workspace');
                if (!fs.existsSync(workspacePath)) {
                    fs.mkdirSync(workspacePath, { recursive: true });
                }

                const srcPath = path.join(agentsPath, folderName);
                const copied = copyDir(srcPath, workspacePath);
                if (copied) {
                    log(' │  ✓ 文件复制完成', 'green');
                    testMgrCount++;
                    log(' │  提示：如果 main agent 会话已创建，请使用 /new 指令加载新的人设和 skills', 'magenta');
                } else {
                    log(' │  ✖ 文件复制失败', 'red');
                }
                log(' └──────────────────────────────────────────────────', 'cyan');
                console.log('');
                skipRest = true;
            }

            if (!skipRest) {
                // 正常创建 agent
                log(` ┌[ ${current}/${agentCount} ]──────────────────────────────────`, 'cyan');
                log(` │  ▶ 创建 Agent: ${folderName}`, 'white');
                log(' │  ↳ 执行 openclaw agents add 命令...', 'gray');

                const agentWorkspacePath = path.join(getOpenclawPath(), 'agents', folderName, 'workspace');
                const addCmd = `openclaw agents add ${folderName} --workspace "${agentWorkspacePath}"`;
                exec(addCmd);

                log(' │  ✓ Agent 创建成功', 'green');
                successCount++;

                // 复制所有文件到 agent 工作目录
                log(' │  ↳ 复制所有文件到 agent 工作目录...', 'gray');
                if (!fs.existsSync(agentWorkspacePath)) {
                    fs.mkdirSync(agentWorkspacePath, { recursive: true });
                }
                copyDir(path.join(agentsPath, folderName), agentWorkspacePath);
                log(' │  ✓ 文件复制完成', 'green');

                // 删除 BOOTSTRAP.md
                const bootstrapPath = path.join(getOpenclawPath(), 'agents', folderName, 'BOOTSTRAP.md');
                if (fs.existsSync(bootstrapPath)) {
                    fs.unlinkSync(bootstrapPath);
                }

                // 拷贝 skills
                const skillsSrc = path.join(agentsPath, folderName, 'skills');
                if (fs.existsSync(skillsSrc)) {
                    log(' │  ↳ 复制 skills 目录...', 'gray');
                    const skillsDest = path.join(agentWorkspacePath, 'skills');
                    if (!fs.existsSync(skillsDest)) {
                        fs.mkdirSync(skillsDest, { recursive: true });
                    }
                    copyDir(skillsSrc, skillsDest);
                    log(' │  ✓ skills 复制完成', 'green');
                }

                log(' └──────────────────────────────────────────────────', 'cyan');
                console.log('');
            }
        }
    }

    // ===== 安装通用 Skills =====
    log(' ════════════════════════════════════════════════════════════', 'cyan');
    console.log('');
    log(' ▶ 安装通用 Skills...', 'green');
    console.log('');

    const skillsSrc = path.join(__dirname, 'skills');
    const skillsDest = path.join(getOpenclawPath(), 'skills');
    const linuxDest = skillsDest.replace(/\\/g, '/');

    log(' ↳ 配置 skills 目录...', 'gray');
    exec(`openclaw config set skills.load.extraDirs ["${linuxDest}"] --strict-json`);

    if (!fs.existsSync(skillsDest)) {
        fs.mkdirSync(skillsDest, { recursive: true });
    }

    if (fs.existsSync(skillsSrc)) {
        copyDir(skillsSrc, skillsDest);
    }
    log(' ✓ 通用 skills 安装完成', 'green');
    console.log('');

    // ===== 配置 pip 源 =====
    log(' ▶ 配置 pip 镜像源...', 'green');
    console.log('');
    exec('python -m pip config set global.index-url https://mirrors.aliyun.com/pypi/simple/');
    exec('python -m pip config set install.trusted-host mirrors.aliyun.com');
    log(' ✓ pip 镜像配置完成', 'green');
    console.log('');

    // ===== 重启 Gateway =====
    log(' ▶ 重启 Gateway...', 'green');
    console.log('');
    exec('openclaw gateway restart');
    log(' ✓ Gateway 重启完成', 'green');
    console.log('');

    // ===== 完成总结 =====
    log(' ════════════════════════════════════════════════════════════', 'cyan');
    console.log('');
    log(' ███ 安装完成！', 'green');
    console.log('');
    log('   ┌─────────────────────────────────────┐', 'yellow');
    log('   │         安装统计                    │', 'yellow');
    log('   ├─────────────────────────────────────┤', 'yellow');
    log(`   │  总计 Agent:    ${agentCount} 个             │`, 'yellow');
    log(`   │  创建成功:      ${successCount} 个             │`, 'yellow');
    if (testMgrCount > 0) {
        log('   │  测试经理(main): 已配置                  │', 'yellow');
    }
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
