@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

echo ======================================
echo Dify 离线部署 - 环境检查
echo ======================================
echo.

set BASE_DIR=e:\ai-tools-100\dify-docker
set OFFLINE_DIR=%BASE_DIR%\offline

echo 步骤1: 检查Dify源代码...
echo --------------------------------------

if exist "%BASE_DIR%\dify" (
    echo [OK] Dify源代码存在
    echo     路径: %BASE_DIR%\dify
) else (
    echo [缺失] Dify源代码不存在
    echo     需要在外网环境准备
    echo     路径: %BASE_DIR%\dify
)

echo.
echo 步骤2: 检查依赖包...
echo --------------------------------------

if exist "%OFFLINE_DIR%\packages\python" (
    echo [OK] Python依赖包存在
    echo     路径: %OFFLINE_DIR%\packages\python
    dir "%OFFLINE_DIR%\packages\python" | find /c ".whl" >nul
    if %errorlevel% equ 0 (
        echo     包数量: 已下载
    ) else (
        echo     包数量: 空
    )
) else (
    echo [缺失] Python依赖包不存在
    echo     路径: %OFFLINE_DIR%\packages\python
)

if exist "%OFFLINE_DIR%\packages\node" (
    echo [OK] Node.js依赖包存在
    echo     路径: %OFFLINE_DIR%\packages\node
    if exist "%OFFLINE_DIR%\packages\node\node_modules.tar.gz" (
        echo     包状态: 已打包
    ) else (
        echo     包状态: 未打包
    )
) else (
    echo [缺失] Node.js依赖包不存在
    echo     路径: %OFFLINE_DIR%\packages\node
)

if exist "%OFFLINE_DIR%\packages\docker" (
    echo [OK] Docker基础镜像存在
    echo     路径: %OFFLINE_DIR%\packages\docker
    dir "%OFFLINE_DIR%\packages\docker" | find /c ".tar" >nul
    if %errorlevel% equ 0 (
        echo     镜像数量: 已下载
    ) else (
        echo     镜像数量: 空
    )
) else (
    echo [缺失] Docker基础镜像不存在
    echo     路径: %OFFLINE_DIR%\packages\docker
)

echo.
echo 步骤3: 检查构建的镜像...
echo --------------------------------------

if exist "%OFFLINE_DIR%\images\dify-infra.tar" (
    echo [OK] dify-infra.tar 存在
) else (
    echo [缺失] dify-infra.tar 不存在
)

if exist "%OFFLINE_DIR%\images\dify-api.tar" (
    echo [OK] dify-api.tar 存在
) else (
    echo [缺失] dify-api.tar 不存在
)

if exist "%OFFLINE_DIR%\images\dify-worker.tar" (
    echo [OK] dify-worker.tar 存在
) else (
    echo [缺失] dify-worker.tar 不存在
)

if exist "%OFFLINE_DIR%\images\dify-web.tar" (
    echo [OK] dify-web.tar 存在
) else (
    echo [缺失] dify-web.tar 不存在
)

echo.
echo 步骤4: 检查Docker环境...
echo --------------------------------------

docker --version >nul 2>&1
if %errorlevel% equ 0 (
    echo [OK] Docker已安装
    docker --version
) else (
    echo [缺失] Docker未安装
)

docker compose version >nul 2>&1
if %errorlevel% equ 0 (
    echo [OK] Docker Compose已安装
    docker compose version
) else (
    echo [缺失] Docker Compose未安装
)

echo.
echo ======================================
echo 检查完成
echo ======================================
echo.
echo 总结:
echo.
echo 如果所有项目都显示 [OK]，您可以运行:
echo   cd offline\deploy
echo   import-images-cmd.bat
echo   deploy-offline-cmd.bat
echo.
echo 如果有 [缺失] 项目，请先在外网环境准备:
echo   1. 下载Dify源代码
echo   2. 运行 offline\prepare\download-dependencies.bat
echo   3. 运行 offline\prepare\build-offline-images.bat
echo   4. 运行 offline\prepare\export-images.bat
echo   5. 打包并传输到内网环境
echo.

pause