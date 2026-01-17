@echo off
setlocal enabledelayedexpansion

set BASE_DIR=e:\ai-tools-100\dify-docker
set BASE_IMAGE=uos1050eu2_python3.12.7.tar

echo 开始构建Dify核心镜像...

echo 步骤1: 加载基础镜像...
if exist "%BASE_DIR%\%BASE_IMAGE%" (
    docker load -i "%BASE_DIR%\%BASE_IMAGE%"
    echo 基础镜像加载完成
) else (
    echo 错误: 基础镜像文件不存在: %BASE_DIR%\%BASE_IMAGE%
    exit /b 1
)

echo.
echo 步骤2: 构建dify-infra镜像...
cd /d "%BASE_DIR%"
docker build -f Dockerfile.infra -t dify-infra:latest .
echo dify-infra镜像构建完成

echo.
echo 步骤3: 构建dify-api镜像...
docker build -f Dockerfile.api -t dify-api:latest .
echo dify-api镜像构建完成

echo.
echo 步骤4: 构建dify-worker镜像...
docker build -f Dockerfile.worker -t dify-worker:latest .
echo dify-worker镜像构建完成

echo.
echo 步骤5: 构建dify-web镜像...
docker build -f Dockerfile.web -t dify-web:latest .
echo dify-web镜像构建完成

echo.
echo 所有镜像构建完成!
echo.
echo 镜像列表:
docker images | findstr dify

echo.
echo 保存镜像到本地...
if not exist "%BASE_DIR%\images" mkdir "%BASE_DIR%\images"
docker save dify-infra:latest -o "%BASE_DIR%\images\dify-infra.tar"
docker save dify-api:latest -o "%BASE_DIR%\images\dify-api.tar"
docker save dify-worker:latest -o "%BASE_DIR%\images\dify-worker.tar"
docker save dify-web:latest -o "%BASE_DIR%\images\dify-web.tar"

echo.
echo 镜像已保存到: %BASE_DIR%\images\
dir "%BASE_DIR%\images\"

pause