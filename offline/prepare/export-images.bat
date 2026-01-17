@echo off
setlocal enabledelayedexpansion

echo ======================================
echo Dify 镜像导出脚本
echo ======================================
echo.

set BASE_DIR=e:\ai-tools-100\dify-docker
set OFFLINE_DIR=%BASE_DIR%\offline
set IMAGES_DIR=%OFFLINE_DIR%\images

echo 步骤1: 检查镜像...
echo --------------------------------------

if not exist "%IMAGES_DIR%" (
    echo 错误: 镜像目录不存在
    echo 请先运行: offline\prepare\build-offline-images.bat
    exit /b 1
)

echo 检查已构建的镜像...
docker images | findstr dify

echo.
echo 步骤2: 导出镜像...
echo --------------------------------------

docker save dify-infra:latest -o "%IMAGES_DIR%\dify-infra.tar"
echo dify-infra.tar导出完成

docker save dify-api:latest -o "%IMAGES_DIR%\dify-api.tar"
echo dify-api.tar导出完成

docker save dify-worker:latest -o "%IMAGES_DIR%\dify-worker.tar"
echo dify-worker.tar导出完成

docker save dify-web:latest -o "%IMAGES_DIR%\dify-web.tar"
echo dify-web.tar导出完成

echo.
echo 步骤3: 导出基础镜像...
echo --------------------------------------

docker save postgres:15-alpine -o "%IMAGES_DIR%\postgres.tar"
echo postgres.tar导出完成

docker save redis:7-alpine -o "%IMAGES_DIR%\redis.tar"
echo redis.tar导出完成

docker save weaviate/weaviate:latest -o "%IMAGES_DIR%\weaviate.tar"
echo weaviate.tar导出完成

docker save nginx:alpine -o "%IMAGES_DIR%\nginx.tar"
echo nginx.tar导出完成

docker save ubuntu/squid:latest -o "%IMAGES_DIR%\squid.tar"
echo squid.tar导出完成

docker save langgenius/dify-sandbox:latest -o "%IMAGES_DIR%\sandbox.tar"
echo sandbox.tar导出完成

echo.
echo 步骤4: 统计导出内容...
echo --------------------------------------

dir "%IMAGES_DIR%\"

echo.
echo 步骤5: 计算校验和...
echo --------------------------------------

cd /d "%IMAGES_DIR%"
for %%i in (*.tar) do (
    certutil -hashfile "%%i" SHA256 > "%%i.sha256"
    echo %%i.sha256
)

echo.
echo ======================================
echo 镜像导出完成!
echo ======================================
echo.
echo 所有镜像已导出到: %IMAGES_DIR%
echo.
echo 下一步: 打包所有文件
echo   cd %OFFLINE_DIR%
echo   tar -czf dify-offline-package.tar.gz packages\ images\ deploy\
echo.

pause