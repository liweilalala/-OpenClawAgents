@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

REM ===== 清除屏幕 =====
cls

REM ===== 打印装饰线 =====
goto :main

:print_line
echo  ════════════════════════════════════════════════════════════
exit /b

:main
call :print_line
echo.
echo   _____         _     ____  _       _ _        _
echo   ^|_   _^|__  ___^| ^|_  ^|  _ \^) __ _(_^) ^|_ ^__ _^| ^|
echo    ^| ^|/ _ \/ __^| __^| ^| ^|^| ^| ^| ^| ^|/ _` ^| ^| __/ _` ^| ^|
echo    ^| ^|  __/\__ \ ^|_  ^| ^|_^| ^| ^| ^|(^|_^| ^| ^| ^|^| ^(_^| ^| ^|
echo    ^|_^\__^\___^|___/\__^| ^|____/^|_^\__,_^|_^\__\__,_^|_^|
echo                               ^|___/
echo    _   _
echo   ^| ^| ^| ^|_   _ _ __ ___   __ _ _ __
echo   ^| ^|_^| ^| ^| ^| ^| '_ ` _ \ / _` ^| '_ \
echo   ^|  _  ^| ^|_^| ^| ^| ^| ^| ^| ^| (_^) ^| ^| ^| ^|
echo   ^|_^| ^|_^\__,^|_^| ^|_^| ^|_^\__,^|_^| ^|_^|
echo.
echo                  Test Digital Human
echo.
call :print_line
echo.

REM ===== 统计信息 =====
set "agent_count=0"
for /d %%d in (".\agents\*") do (
    set /a agent_count+=1
)

echo(  ┌─────────────────────────────────────────────────────────┐
echo(  │                   检测到 %agent_count% 个 Agent 目录                   │
echo(  └─────────────────────────────────────────────────────────┘
echo(

REM ===== 交互提示 =====
echo( ⚠ 警告：此操作将删除所有 agent 并清理相关文件夹！
echo(
set /p CONTINUE="  确认卸载 (Y/N): "

if /i not "%CONTINUE%"=="Y" (
    echo(
    echo( [取消] 卸载已取消
    echo(
    pause
    exit /b 0
)

REM ===== 开始卸载 =====
echo(
call :print_line
echo(
echo( ▶ 开始卸载 Agent...
echo(

set "current=0"
set "success_count=0"
set "fail_count=0"

for /d %%d in (".\agents\*") do (
    set /a current+=1
    set "folder=%%~nxd"

    echo( ┌[ !current!/!agent_count! ]──────────────────────────────────
    echo( │  ▶ 卸载 Agent: !folder!

    REM 删除 agent
    call openclaw agents delete !folder! --force >nul 2>&1
    if !errorlevel! equ 0 (
        echo( │  ✓ Agent 删除成功
        set /a success_count+=1
    ) else (
        echo( │  ⚠ Agent 不存在或删除失败
        set /a fail_count+=1
    )

    REM 清理文件夹
    if exist "%USERPROFILE%\.openclaw\agents\!folder!" (
        echo( │  ↳ 删除文件夹...
        rd /s /q "%USERPROFILE%\.openclaw\agents\!folder!" >nul 2>&1
        if exist "%USERPROFILE%\.openclaw\agents\!folder!" (
            echo( │  ⚠ 文件夹删除失败
        ) else (
            echo( │  ✓ 文件夹已删除
        )
    ) else (
        echo( │  ↳ 文件夹不存在，跳过
    )

    echo( └──────────────────────────────────────────────────
    echo(
)

REM ===== 重启 Gateway =====
echo( ▶ 重启 Gateway...
call openclaw gateway restart >nul 2>&1
echo( ✓ Gateway 重启完成
echo(

REM ===== 完成总结 =====
call :print_line
echo(
echo( ███ 卸载完成！
echo(
echo(   ┌─────────────────────────────────────┐
echo(   │         卸载统计                    │
echo(   ├─────────────────────────────────────┤
echo(   │  总计 Agent:    !agent_count! 个             │
echo(   │  删除成功:      !success_count! 个             │
echo(   │  删除失败:      !fail_count! 个               │
echo(   └─────────────────────────────────────┘
echo(
call :print_line
echo(

pause
exit /b 0
