@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

echo ======================================
echo Dify 离线部署
echo ======================================
echo.

set BASE_DIR=e:\ai-tools-100\dify-docker
set OFFLINE_DIR=%BASE_DIR%\offline
set DEPLOY_DIR=%OFFLINE_DIR%\deploy

echo 步骤1: 检查环境...
echo --------------------------------------

docker --version >nul 2>&1
if %errorlevel% neq 0 (
    echo 错误: Docker未安装
    exit /b 1
)
echo Docker已安装:
docker --version

docker compose version >nul 2>&1
if %errorlevel% neq 0 (
    echo 错误: Docker Compose未安装
    exit /b 1
)
echo Docker Compose已安装:
docker compose version

echo.
echo 步骤2: 检查镜像...
echo --------------------------------------

docker images | findstr "dify-infra" >nul
if %errorlevel% neq 0 (
    echo 错误: 镜像 dify-infra:latest 不存在
    echo 请先运行: offline\deploy\import-images-cmd.bat
    exit /b 1
)
echo dify-infra:latest

docker images | findstr "dify-api" >nul
if %errorlevel% neq 0 (
    echo 错误: 镜像 dify-api:latest 不存在
    echo 请先运行: offline\deploy\import-images-cmd.bat
    exit /b 1
)
echo dify-api:latest

docker images | findstr "dify-worker" >nul
if %errorlevel% neq 0 (
    echo 错误: 镜像 dify-worker:latest 不存在
    echo 请先运行: offline\deploy\import-images-cmd.bat
    exit /b 1
)
echo dify-worker:latest

docker images | findstr "dify-web" >nul
if %errorlevel% neq 0 (
    echo 错误: 镜像 dify-web:latest 不存在
    echo 请先运行: offline\deploy\import-images-cmd.bat
    exit /b 1
)
echo dify-web:latest

echo.
echo 步骤3: 复制配置文件...
echo --------------------------------------

cd /d "%BASE_DIR%"

if not exist "%DEPLOY_DIR%\nginx.conf" (
    copy nginx.conf "%DEPLOY_DIR%\nginx.conf"
    echo nginx.conf 已复制
)

if not exist "%DEPLOY_DIR%\squid.conf" (
    copy squid.conf "%DEPLOY_DIR%\squid.conf"
    echo squid.conf 已复制
)

echo.
echo 步骤4: 启动服务...
echo --------------------------------------

cd /d "%DEPLOY_DIR%"
docker compose -f docker-compose.offline.yaml up -d

if %errorlevel% neq 0 (
    echo 错误: 服务启动失败
    exit /b 1
)

echo.
echo 等待服务启动...
timeout /t 30 /nobreak

echo.
echo 步骤5: 检查服务状态...
echo --------------------------------------

docker compose -f docker-compose.offline.yaml ps

echo.
echo 步骤6: 查看服务日志...
echo --------------------------------------

docker compose -f docker-compose.offline.yaml logs --tail=50

echo.
echo ======================================
echo 离线部署完成!
echo ======================================
echo.
echo 访问地址: http://localhost
echo.
echo 常用命令:
echo 查看所有服务: docker compose -f docker-compose.offline.yaml ps
echo 查看日志: docker compose -f docker-compose.offline.yaml logs -f
echo 停止服务: docker compose -f docker-compose.offline.yaml down
echo 重启服务: docker compose -f docker-compose.offline.yaml restart
echo.

pause