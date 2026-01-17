@echo off
setlocal enabledelayedexpansion

echo ======================================
echo Dify 项目部署完整指南
echo ======================================
echo.

set BASE_DIR=e:\ai-tools-100\dify-docker

echo 1. 环境检查...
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
echo 2. 检查基础镜像...
echo --------------------------------------

if not exist "%BASE_DIR%\uos1050eu2_python3.12.7.tar" (
    echo 警告: 基础镜像文件不存在
    echo 请确保基础镜像文件位于: %BASE_DIR%\uos1050eu2_python3.12.7.tar
    set /p continue="是否继续? (y/n): "
    if /i not "!continue!"=="y" (
        exit /b 1
    )
) else (
    echo 基础镜像文件存在
)

echo.
echo 3. 加载基础镜像...
echo --------------------------------------

if exist "%BASE_DIR%\uos1050eu2_python3.12.7.tar" (
    docker load -i "%BASE_DIR%\uos1050eu2_python3.12.7.tar"
    echo 基础镜像加载完成
)

echo.
echo 4. 检查Dify源代码...
echo --------------------------------------

if not exist "%BASE_DIR%\dify" (
    echo 警告: Dify源代码不存在
    echo 正在下载Dify源代码...
    cd /d "%BASE_DIR%"
    git clone https://github.com/langgenius/dify.git
    echo Dify源代码下载完成
) else (
    echo Dify源代码已存在
)

echo.
echo 5. 构建Dify镜像...
echo --------------------------------------

cd /d "%BASE_DIR%"
call build-images.bat

echo.
echo 6. 部署方式选择...
echo --------------------------------------
echo 请选择部署方式:
echo 1. 单机部署 (推荐用于测试)
echo 2. Kubernetes分布式部署 (推荐用于生产)
echo.
set /p choice="请输入选项 (1/2): "

if "%choice%"=="1" (
    echo.
    echo 7. 单机部署...
    echo --------------------------------------
    call deploy-standalone.bat
) else if "%choice%"=="2" (
    echo.
    echo 7. Kubernetes部署...
    echo --------------------------------------
    
    kubectl version --client >nul 2>&1
    if %errorlevel% neq 0 (
        echo 错误: kubectl未安装
        exit /b 1
    )
    echo kubectl已安装:
    kubectl version --client --short
    
    cd /d "%BASE_DIR%\k8s"
    call deploy.bat
) else (
    echo 无效选项
    exit /b 1
)

echo.
echo ======================================
echo 部署完成!
echo ======================================
echo.
echo 访问地址:
if "%choice%"=="1" (
    echo http://localhost
) else (
    echo 使用端口转发访问:
    echo kubectl port-forward svc/dify-nginx 8080:80 -n dify-system
    echo 然后访问: http://localhost:8080
)
echo.
echo 常用命令:
echo 查看日志: docker compose logs -f
echo 停止服务: docker compose down
echo 重启服务: docker compose restart
echo.
echo 详细文档请查看:
echo - 部署文档: %BASE_DIR%\DEPLOYMENT.md
echo - 测试方案: %BASE_DIR%\TEST_PLAN.md
echo.

pause