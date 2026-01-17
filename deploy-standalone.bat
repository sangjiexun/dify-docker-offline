@echo off
setlocal enabledelayedexpansion

set BASE_DIR=e:\ai-tools-100\dify-docker

echo 开始单机部署Dify...

echo 步骤1: 加载基础镜像...
if exist "%BASE_DIR%\uos1050eu2_python3.12.7.tar" (
    docker load -i "%BASE_DIR%\uos1050eu2_python3.12.7.tar"
    echo 基础镜像加载完成
) else (
    echo 错误: 基础镜像文件不存在
    exit /b 1
)

echo.
echo 步骤2: 加载Dify镜像...
if exist "%BASE_DIR%\images" (
    for %%i in ("%BASE_DIR%\images\*.tar") do (
        docker load -i "%%i"
        echo 加载镜像: %%i
    )
    echo Dify镜像加载完成
) else (
    echo 警告: 未找到images目录，跳过镜像加载
)

echo.
echo 步骤3: 启动服务...
cd /d "%BASE_DIR%"
docker compose up -d

echo.
echo 等待服务启动...
timeout /t 30 /nobreak

echo.
echo 检查服务状态...
docker compose ps

echo.
echo 查看日志...
docker compose logs --tail=50

echo.
echo 部署完成!
echo.
echo 访问地址: http://localhost
echo.
echo 常用命令:
echo 查看所有服务: docker compose ps
echo 查看日志: docker compose logs -f [service_name]
echo 停止服务: docker compose down
echo 重启服务: docker compose restart [service_name]

pause