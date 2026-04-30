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
    Write-Host " ⚠ 警告：此操作将删除所有 agent 并清理相关文件夹！" -ForegroundColor Red
    Write-Host ""

    $continue = Read-Host "  确认卸载 (Y/N)"
    if ($continue -ine "Y") {
        Write-Host ""
        Write-Host " [取消] 卸载已取消" -ForegroundColor Yellow
        Write-Host ""
        Read-Host "按 Enter 键继续"
        exit 0
    }

    # ===== 开始卸载 =====
    Write-Host ""
    Print-Line
    Write-Host ""
    Write-Host " ▶ 开始卸载 Agent..." -ForegroundColor Green
    Write-Host ""

    $current = 0
    $successCount = 0
    $failCount = 0

    if (Test-Path $agentsPath) {
        $agentFolders = Get-ChildItem -Path $agentsPath -Directory
        foreach ($folder in $agentFolders) {
            $current++
            $folderName = $folder.Name

            Write-Host " ┌[ $current/$agentCount ]──────────────────────────────────" -ForegroundColor Cyan
            Write-Host " │  ▶ 卸载 Agent: $folderName" -ForegroundColor White

            # 删除 agent
            openclaw agents delete $folderName --force 2>$null
            if ($LASTEXITCODE -eq 0) {
                Write-Host " │  ✓ Agent 删除成功" -ForegroundColor Green
                $successCount++
            } else {
                Write-Host " │  ⚠ Agent 不存在或删除失败" -ForegroundColor Yellow
                $failCount++
            }

            # 清理文件夹
            $agentPath = "$env:USERPROFILE\.openclaw\agents\$folderName"
            if (Test-Path $agentPath) {
                Write-Host " │  ↳ 删除文件夹..." -ForegroundColor Gray
                Remove-Item -Path $agentPath -Recurse -Force 2>$null
                if (Test-Path $agentPath) {
                    Write-Host " │  ⚠ 文件夹删除失败" -ForegroundColor Red
                } else {
                    Write-Host " │  ✓ 文件夹已删除" -ForegroundColor Green
                }
            } else {
                Write-Host " │  ↳ 文件夹不存在，跳过" -ForegroundColor Gray
            }

            Write-Host " └──────────────────────────────────────────────────" -ForegroundColor Cyan
            Write-Host ""
        }
    }

    # ===== 重启 Gateway =====
    Write-Host " ▶ 重启 Gateway..." -ForegroundColor Green
    openclaw gateway restart 2>$null
    Write-Host " ✓ Gateway 重启完成" -ForegroundColor Green
    Write-Host ""

    # ===== 完成总结 =====
    Print-Line
    Write-Host ""
    Write-Host " ███ 卸载完成！" -ForegroundColor Green
    Write-Host ""
    Write-Host "   ┌─────────────────────────────────────┐" -ForegroundColor Yellow
    Write-Host "   │         卸载统计                    │" -ForegroundColor Yellow
    Write-Host "   ├─────────────────────────────────────┤" -ForegroundColor Yellow
    Write-Host "   │  总计 Agent:    $agentCount 个             │" -ForegroundColor Yellow
    Write-Host "   │  删除成功:      $successCount 个             │" -ForegroundColor Yellow
    Write-Host "   │  删除失败:      $failCount 个               │" -ForegroundColor Yellow
    Write-Host "   └─────────────────────────────────────┘" -ForegroundColor Yellow
    Write-Host ""
    Print-Line
    Write-Host ""

    Read-Host "按 Enter 键继续"
    exit 0
}

Main
