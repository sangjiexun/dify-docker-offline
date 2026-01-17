@echo off
setlocal enabledelayedexpansion

set BASE_DIR=e:\ai-tools-100\dify-docker

echo 开始清理Dify部署...

cd /d "%BASE_DIR%"

echo 停止所有服务...
docker compose down -v

echo 删除所有Dify相关容器...
for /f "tokens=1" %%i in ('docker ps -a ^| findstr dify') do (
    docker rm -f %%i
)

echo 删除所有Dify相关镜像...
for /f "tokens=3" %%i in ('docker images ^| findstr dify') do (
    docker rmi -f %%i
)

echo 删除所有Dify相关卷...
for /f "tokens=2" %%i in ('docker volume ls ^| findstr dify') do (
    docker volume rm -f %%i
)

echo 删除Dify网络...
for /f "tokens=2" %%i in ('docker network ls ^| findstr dify') do (
    docker network rm -f %%i
)

echo 清理完成!

pause