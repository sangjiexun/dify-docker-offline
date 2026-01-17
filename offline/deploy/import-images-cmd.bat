@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

echo ======================================
echo Dify 离线部署 - 导入镜像
echo ======================================
echo.

set BASE_DIR=e:\ai-tools-100\dify-docker
set OFFLINE_DIR=%BASE_DIR%\offline
set IMAGES_DIR=%OFFLINE_DIR%\images

echo 步骤1: 检查镜像文件...
echo --------------------------------------

if not exist "%IMAGES_DIR%" (
    echo 错误: 镜像目录不存在
    echo 请确保已传输镜像文件到: %IMAGES_DIR%
    exit /b 1
)

echo 检查镜像文件...
if not exist "%IMAGES_DIR%\dify-infra.tar" (
    echo 错误: 缺少镜像文件 dify-infra.tar
    exit /b 1
)
echo dify-infra.tar

if not exist "%IMAGES_DIR%\dify-api.tar" (
    echo 错误: 缺少镜像文件 dify-api.tar
    exit /b 1
)
echo dify-api.tar

if not exist "%IMAGES_DIR%\dify-worker.tar" (
    echo 错误: 缺少镜像文件 dify-worker.tar
    exit /b 1
)
echo dify-worker.tar

if not exist "%IMAGES_DIR%\dify-web.tar" (
    echo 错误: 缺少镜像文件 dify-web.tar
    exit /b 1
)
echo dify-web.tar

echo.
echo 步骤2: 验证镜像文件...
echo --------------------------------------

cd /d "%IMAGES_DIR%"
for %%i in (*.tar) do (
    if exist "%%i.sha256" (
        echo 验证 %%i...
        certutil -hashfile "%%i" SHA256 | findstr /C:"%%i.sha256"
        if %errorlevel% equ 0 (
            echo %%i 校验通过
        ) else (
            echo %%i 校验失败
            exit /b 1
        )
    ) else (
        echo 警告: %%i 没有校验文件，跳过验证
    )
)

echo.
echo 步骤3: 导入Dify核心镜像...
echo --------------------------------------

echo 导入 dify-infra:latest...
docker load -i "%IMAGES_DIR%\dify-infra.tar"
if %errorlevel% equ 0 (
    echo dify-infra:latest 导入完成
) else (
    echo dify-infra:latest 导入失败
    exit /b 1
)

echo 导入 dify-api:latest...
docker load -i "%IMAGES_DIR%\dify-api.tar"
if %errorlevel% equ 0 (
    echo dify-api:latest 导入完成
) else (
    echo dify-api:latest 导入失败
    exit /b 1
)

echo 导入 dify-worker:latest...
docker load -i "%IMAGES_DIR%\dify-worker.tar"
if %errorlevel% equ 0 (
    echo dify-worker:latest 导入完成
) else (
    echo dify-worker:latest 导入失败
    exit /b 1
)

echo 导入 dify-web:latest...
docker load -i "%IMAGES_DIR%\dify-web.tar"
if %errorlevel% equ 0 (
    echo dify-web:latest 导入完成
) else (
    echo dify-web:latest 导入失败
    exit /b 1
)

echo.
echo 步骤4: 导入基础镜像...
echo --------------------------------------

if exist "%IMAGES_DIR%\postgres.tar" (
    echo 导入 postgres:15-alpine...
    docker load -i "%IMAGES_DIR%\postgres.tar"
    if %errorlevel% equ 0 (
        echo postgres:15-alpine 导入完成
    ) else (
        echo postgres:15-alpine 导入失败
    )
)

if exist "%IMAGES_DIR%\redis.tar" (
    echo 导入 redis:7-alpine...
    docker load -i "%IMAGES_DIR%\redis.tar"
    if %errorlevel% equ 0 (
        echo redis:7-alpine 导入完成
    ) else (
        echo redis:7-alpine 导入失败
    )
)

if exist "%IMAGES_DIR%\weaviate.tar" (
    echo 导入 weaviate/weaviate:latest...
    docker load -i "%IMAGES_DIR%\weaviate.tar"
    if %errorlevel% equ 0 (
        echo weaviate/weaviate:latest 导入完成
    ) else (
        echo weaviate/weaviate:latest 导入失败
    )
)

if exist "%IMAGES_DIR%\nginx.tar" (
    echo 导入 nginx:alpine...
    docker load -i "%IMAGES_DIR%\nginx.tar"
    if %errorlevel% equ 0 (
        echo nginx:alpine 导入完成
    ) else (
        echo nginx:alpine 导入失败
    )
)

if exist "%IMAGES_DIR%\squid.tar" (
    echo 导入 ubuntu/squid:latest...
    docker load -i "%IMAGES_DIR%\squid.tar"
    if %errorlevel% equ 0 (
        echo ubuntu/squid:latest 导入完成
    ) else (
        echo ubuntu/squid:latest 导入失败
    )
)

if exist "%IMAGES_DIR%\sandbox.tar" (
    echo 导入 langgenius/dify-sandbox:latest...
    docker load -i "%IMAGES_DIR%\sandbox.tar"
    if %errorlevel% equ 0 (
        echo langgenius/dify-sandbox:latest 导入完成
    ) else (
        echo langgenius/dify-sandbox:latest 导入失败
    )
)

echo.
echo 步骤5: 验证导入的镜像...
echo --------------------------------------

echo 已导入的镜像:
docker images | findstr /I "dify postgres redis weaviate nginx squid sandbox"

echo.
echo ======================================
echo 镜像导入完成!
echo ======================================
echo.
echo 下一步: 运行离线部署脚本
echo   offline\deploy\deploy-offline.bat
echo.

pause