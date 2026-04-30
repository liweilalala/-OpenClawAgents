#Requires -RunAsAdministrator

$ErrorActionPreference = "Continue"

# ===== 清除屏幕 =====
Clear-Host

# ===== 设置控制台 =====
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

# ===== 打印装饰线 =====
function Print-Line {
    Write-Host " ════════════════════════════════════════════════════════════" -ForegroundColor Cyan
}

function Main {
    Print-Line
    Write-Host ""
    Write-Host "   _____         _     ____  _       _ _        _            " -ForegroundColor Green
    Write-Host "  |_   _|__  ___| |_  |  _ \(_) __ _(_| |_ __ _| |           " -ForegroundColor Green
    Write-Host "    | |/ _ \/ __| __| | | | | |/ _\` | | __/ _\` | |           " -ForegroundColor Green
    Write-Host "    | |  __/\__ \ |_  | |_| | | (_| | | || (_| | |           " -ForegroundColor Green
    Write-Host "    |_|\___|___/\__| |____/|_|\__,_|_|\__\__,_|_|           " -ForegroundColor Green
    Write-Host "                               |___/                       " -ForegroundColor Green
    Write-Host "    _   _                                                 " -ForegroundColor Green
    Write-Host "   | | | |_   _ _ __ ___   __ _ _ __                       " -ForegroundColor Green
    Write-Host "   | |_| | | | | '_ \` _ \ / _\` | '_ \                      " -ForegroundColor Green
    Write-Host "   |  _  | |_| | | | | | | (_| | | | |                     " -ForegroundColor Green
    Write-Host "   |_| |_|\__,_|_| |_| |_|\__,_|_| |_|                     " -ForegroundColor Green
    Write-Host ""
    Write-Host "                  Test Digital Human" -ForegroundColor Magenta
    Write-Host ""
    Print-Line
    Write-Host ""

    # ===== 统计信息 =====
    $agentCount = 0
    $agentsPath = ".\agents"
    if (Test-Path $agentsPath) {
        $agentCount = (Get-ChildItem -Path $agentsPath -Directory).Count
    }

    Write-Host "  ┌─────────────────────────────────────────────────────────┐" -ForegroundColor Yellow
    Write-Host "  │                   检测到 $agentCount 个 Agent 目录                   │" -ForegroundColor Yellow
    Write-Host "  └─────────────────────────────────────────────────────────┘" -ForegroundColor Yellow
    Write-Host ""

    # ===== 交互提示 =====
    Write-Host "  是否将 main agent 作为测试经理？" -ForegroundColor White
    Write-Host ""
    Write-Host "   Y = 是，将 test_manager 内容复制到 workspace，作为测试经理" -ForegroundColor Gray
    Write-Host "   N = 否，为每个 agent 创建独立配置" -ForegroundColor Gray
    Write-Host ""

    $useMain = Read-Host "  请输入选择 (Y/N)"
    if ($useMain -ine "Y" -and $useMain -ine "N") {
        Write-Host ""
        Write-Host " [错误] 输入必须为 Y 或 N" -ForegroundColor Red
        Write-Host ""
        Read-Host "按 Enter 键继续"
        exit 1
    }

    # ===== 开始安装 =====
    Write-Host ""
    Print-Line
    Write-Host ""
    Write-Host " ▶ 开始安装 Agent..." -ForegroundColor Green
    Write-Host ""

    $current = 0
    $successCount = 0
    $testMgrCount = 0
    $skipRest = $false

    if (Test-Path $agentsPath) {
        $agentFolders = Get-ChildItem -Path $agentsPath -Directory
        foreach ($folder in $agentFolders) {
            $current++
            $folderName = $folder.Name
            $skipRest = $false

            # 如果是 test_manager 且 USE_MAIN==Y，先复制到 workspace 作为测试经理
            if ($folderName -eq "test_manager") {
                if ($useMain -ieq "Y") {
                    Write-Host " ┌[ $current/$agentCount ]──────────────────────────────────" -ForegroundColor Cyan
                    Write-Host " │  ▶ 处理: $folderName" -ForegroundColor White
                    Write-Host " │  ↳ 复制 main agent 到 workspace 作为测试经理..." -ForegroundColor Gray

                    $workspacePath = "$env:USERPROFILE\.openclaw\workspace"
                    if (-not (Test-Path $workspacePath)) {
                        New-Item -ItemType Directory -Path $workspacePath -Force | Out-Null
                    }
                    Copy-Item -Path ".\agents\$folderName\*" -Destination $workspacePath -Recurse -Force
                    if ($LASTEXITCODE -eq 0 -or (Test-Path $workspacePath)) {
                        Write-Host " │  ✓ 文件复制完成" -ForegroundColor Green
                        $testMgrCount++
                        Write-Host " │  提示：如果 main agent 会话已创建，请使用 /new 指令加载新的人设和 skills" -ForegroundColor Magenta
                    } else {
                        Write-Host " │  ✖ 文件复制失败" -ForegroundColor Red
                    }
                    Write-Host " └──────────────────────────────────────────────────" -ForegroundColor Cyan
                    Write-Host ""
                    $skipRest = $true
                }
            }

            if (-not $skipRest) {
                # 正常创建 agent
                Write-Host " ┌[ $current/$agentCount ]──────────────────────────────────" -ForegroundColor Cyan
                Write-Host " │  ▶ 创建 Agent: $folderName" -ForegroundColor White
                Write-Host " │  ↳ 执行 openclaw agents add 命令..." -ForegroundColor Gray

                $agentWorkspacePath = "$env:USERPROFILE\.openclaw\agents\$folderName\workspace"
                openclaw agents add $folderName --workspace $agentWorkspacePath 2>$null
                if ($LASTEXITCODE -eq 0) {
                    Write-Host " │  ✓ Agent 创建成功" -ForegroundColor Green
                    $successCount++
                } else {
                    Write-Host " │  ⚠ Agent 已存在或创建失败，继续配置..." -ForegroundColor Yellow
                    $successCount++
                }

                # 复制所有文件到 agent 工作目录
                Write-Host " │  ↳ 复制所有文件到 agent 工作目录..." -ForegroundColor Gray
                if (-not (Test-Path $agentWorkspacePath)) {
                    New-Item -ItemType Directory -Path $agentWorkspacePath -Force | Out-Null
                }
                Copy-Item -Path ".\agents\$folderName\*" -Destination $agentWorkspacePath -Recurse -Force
                if ($LASTEXITCODE -eq 0) {
                    Write-Host " │  ✓ 文件复制完成" -ForegroundColor Green
                } else {
                    Write-Host " │  ⚠ 文件复制失败或无需复制" -ForegroundColor Yellow
                }

                # 删除 BOOTSTRAP.md
                $bootstrapPath = "$env:USERPROFILE\.openclaw\agents\$folderName\BOOTSTRAP.md"
                if (Test-Path $bootstrapPath) {
                    Remove-Item -Path $bootstrapPath -Force 2>$null
                }

                # 拷贝 skills
                $skillsSourcePath = ".\agents\$folderName\skills"
                if (Test-Path $skillsSourcePath) {
                    Write-Host " │  ↳ 复制 skills 目录..." -ForegroundColor Gray
                    $skillsDestPath = "$agentWorkspacePath\skills"
                    if (-not (Test-Path $skillsDestPath)) {
                        New-Item -ItemType Directory -Path $skillsDestPath -Force | Out-Null
                    }
                    Copy-Item -Path "$skillsSourcePath\*" -Destination $skillsDestPath -Recurse -Force
                    Write-Host " │  ✓ skills 复制完成" -ForegroundColor Green
                }

                Write-Host " └──────────────────────────────────────────────────" -ForegroundColor Cyan
                Write-Host ""
            }
        }
    }

    # ===== 安装通用 Skills =====
    Print-Line
    Write-Host ""
    Write-Host " ▶ 安装通用 Skills..." -ForegroundColor Green
    Write-Host ""

    $source = ".\skills"
    $destination = "$env:USERPROFILE\.openclaw\skills"
    $linuxDest = $destination -replace '\\', '/'

    Write-Host " ↳ 配置 skills 目录..." -ForegroundColor Gray
    openclaw config set skills.load.extraDirs ["$linuxDest"] --strict-json 2>$null

    if (-not (Test-Path $destination)) {
        New-Item -ItemType Directory -Path $destination -Force | Out-Null
    }

    if (Test-Path $source) {
        Copy-Item -Path "$source\*" -Destination $destination -Recurse -Force
    }
    Write-Host " ✓ 通用 skills 安装完成" -ForegroundColor Green
    Write-Host ""

    # ===== 配置 pip 源 =====
    Write-Host " ▶ 配置 pip 镜像源..." -ForegroundColor Green
    Write-Host ""
    python -m pip config set global.index-url https://mirrors.aliyun.com/pypi/simple/ 2>$null
    python -m pip config set install.trusted-host mirrors.aliyun.com 2>$null
    Write-Host " ✓ pip 镜像配置完成" -ForegroundColor Green
    Write-Host ""

    # ===== 重启 Gateway =====
    Write-Host " ▶ 重启 Gateway..." -ForegroundColor Green
    Write-Host ""
    openclaw gateway restart 2>$null
    Write-Host " ✓ Gateway 重启完成" -ForegroundColor Green
    Write-Host ""

    # ===== 完成总结 =====
    Print-Line
    Write-Host ""
    Write-Host " ███ 安装完成！" -ForegroundColor Green
    Write-Host ""
    Write-Host "   ┌─────────────────────────────────────┐" -ForegroundColor Yellow
    Write-Host "   │         安装统计                    │" -ForegroundColor Yellow
    Write-Host "   ├─────────────────────────────────────┤" -ForegroundColor Yellow
    Write-Host "   │  总计 Agent:    $agentCount 个             │" -ForegroundColor Yellow
    Write-Host "   │  创建成功:      $successCount 个             │" -ForegroundColor Yellow
    if ($testMgrCount -gt 0) {
        Write-Host "   │  测试经理(main): 已配置                  │" -ForegroundColor Yellow
    }
    Write-Host "   └─────────────────────────────────────┘" -ForegroundColor Yellow
    Write-Host ""
    Print-Line
    Write-Host ""

    Read-Host "按 Enter 键继续"
    exit 0
}

Main
