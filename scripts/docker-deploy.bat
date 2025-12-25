@echo off
REM Docker 部署助手脚本（Windows 版本）
REM 提供常见的部署操作

setlocal enabledelayedexpansion

set DOCKER_COMPOSE_FILE=docker-compose.prod.yml
set APP_NAME=Polymarket Safe Trader

cls
echo.
echo ========================================
echo Docker 部署助手脚本
echo ========================================
echo.

if "%1"=="" (
    call :show_help
    exit /b 0
)

set COMMAND=%1
set SERVICE=%2

if "%COMMAND%"=="start" goto start_service
if "%COMMAND%"=="stop" goto stop_service
if "%COMMAND%"=="restart" goto restart_service
if "%COMMAND%"=="logs" goto view_logs
if "%COMMAND%"=="status" goto status_service
if "%COMMAND%"=="build" goto build_image
if "%COMMAND%"=="rebuild" goto rebuild_image
if "%COMMAND%"=="clean" goto clean_service
if "%COMMAND%"=="shell" goto enter_shell
if "%COMMAND%"=="config" goto check_config
if "%COMMAND%"=="health" goto health_check
if "%COMMAND%"=="help" goto show_help

echo [错误] 未知命令: %COMMAND%
echo.
call :show_help
exit /b 1

REM ===== 命令实现 =====

:start_service
echo [信息] 启动 %APP_NAME%...
docker-compose -f %DOCKER_COMPOSE_FILE% up -d
if errorlevel 1 goto error_exit

echo.
echo [信息] 等待服务就绪（30 秒）...
timeout /t 30 /nobreak

echo.
call :status_service
echo [成功] %APP_NAME% 已启动
exit /b 0

:stop_service
echo [信息] 停止 %APP_NAME%...
docker-compose -f %DOCKER_COMPOSE_FILE% stop
if errorlevel 1 goto error_exit
echo [成功] %APP_NAME% 已停止
exit /b 0

:restart_service
if "%SERVICE%"=="" (
    echo [信息] 重启所有服务...
    docker-compose -f %DOCKER_COMPOSE_FILE% restart
    echo [成功] 所有服务已重启
) else (
    echo [信息] 重启服务：%SERVICE%...
    docker-compose -f %DOCKER_COMPOSE_FILE% restart %SERVICE%
    echo [成功] %SERVICE% 已重启
)
exit /b 0

:view_logs
if "%SERVICE%"=="" (
    echo [信息] 显示所有日志（按 Ctrl+C 退出）...
    docker-compose -f %DOCKER_COMPOSE_FILE% logs -f
) else (
    echo [信息] 显示 %SERVICE% 日志（按 Ctrl+C 退出）...
    docker-compose -f %DOCKER_COMPOSE_FILE% logs -f %SERVICE%
)
exit /b 0

:status_service
echo [信息] 服务状态:
echo.
docker-compose -f %DOCKER_COMPOSE_FILE% ps
exit /b 0

:build_image
echo [信息] 构建镜像...
docker-compose -f %DOCKER_COMPOSE_FILE% build
if errorlevel 1 goto error_exit
echo [成功] 镜像构建完成
exit /b 0

:rebuild_image
echo [信息] 重新构建镜像（清除缓存）...
docker-compose -f %DOCKER_COMPOSE_FILE% build --no-cache
if errorlevel 1 goto error_exit
echo [成功] 镜像重建完成
exit /b 0

:clean_service
echo [警告] 此操作将停止并删除所有容器
set /p confirm="确认继续？(y/N): "
if /i "!confirm!"=="y" (
    echo [信息] 删除容器...
    docker-compose -f %DOCKER_COMPOSE_FILE% down
    echo [成功] 清理完成
) else (
    echo [信息] 已取消
)
exit /b 0

:enter_shell
if "%SERVICE%"=="" set SERVICE=app
echo [信息] 进入 %SERVICE% 容器（输入 exit 退出）...
docker-compose -f %DOCKER_COMPOSE_FILE% exec %SERVICE% sh
exit /b 0

:check_config
echo.
echo [信息] Docker Compose 配置检查...
docker-compose -f %DOCKER_COMPOSE_FILE% config > nul
if errorlevel 1 goto error_exit
echo [成功] 配置有效
echo.

echo [信息] 环境变量:
if exist ".env.local" (
    for /f "tokens=1* delims==" %%A in (.env.local) do (
        if not "%%A"=="" (
            if not "%%A:~0,1%"=="#" (
                echo   %%A=***
            )
        )
    )
) else (
    echo   .env.local 不存在
)
exit /b 0

:health_check
echo [信息] 执行健康检查...
echo.

echo [信息] 检查容器状态...
docker-compose -f %DOCKER_COMPOSE_FILE% ps
echo.

echo [信息] 检查 HTTP 连接...
curl -s -o nul -w "HTTP 状态码: %%{http_code}\n" http://localhost
echo.

echo [成功] 健康检查完成
exit /b 0

:show_help
echo 用法: %0 ^<命令^> [选项]
echo.
echo 命令:
echo   start       启动服务
echo   stop        停止服务
echo   restart     重启服务 [^<service^>]
echo   logs        查看日志 [^<service^>]
echo   status      查看服务状态
echo   build       构建镜像
echo   rebuild     重新构建镜像（清除缓存）
echo   clean       停止并删除容器
echo   shell       进入容器 shell [^<service^>]
echo   config      检查配置
echo   health      检查健康状态
echo   help        显示此帮助信息
echo.
echo 示例:
echo   %0 start
echo   %0 logs app
echo   %0 restart nginx
echo   %0 shell app
echo.
echo 注意:
echo   - 需要 Docker 和 Docker Compose 已安装
echo   - 需要 .env.local 文件配置
echo   - 默认使用 %DOCKER_COMPOSE_FILE%
echo.
exit /b 0

:error_exit
echo.
echo [错误] 操作失败，请检查错误信息
pause
exit /b 1
