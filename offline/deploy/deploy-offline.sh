#!/bin/bash

set -e

echo "======================================"
echo "Dify 离线部署"
echo "======================================"
echo ""

BASE_DIR="e:/ai-tools-100/dify-docker"
OFFLINE_DIR="$BASE_DIR/offline"
DEPLOY_DIR="$OFFLINE_DIR/deploy"

echo "步骤1: 检查环境..."
echo "--------------------------------------"

if ! command -v docker &> /dev/null; then
    echo "错误: Docker未安装"
    exit 1
fi
echo "✓ Docker已安装: $(docker --version)"

if ! command -v docker compose &> /dev/null; then
    echo "错误: Docker Compose未安装"
    exit 1
fi
echo "✓ Docker Compose已安装: $(docker compose version)"

echo ""
echo "步骤2: 检查镜像..."
echo "--------------------------------------"

REQUIRED_IMAGES=("dify-infra:latest" "dify-api:latest" "dify-worker:latest" "dify-web:latest")

for image in "${REQUIRED_IMAGES[@]}"; do
    if ! docker images | grep -q "$image"; then
        echo "错误: 镜像 $image 不存在"
        echo "请先运行: ./offline/deploy/import-images.sh"
        exit 1
    fi
    echo "✓ $image"
done

echo ""
echo "步骤3: 复制配置文件..."
echo "--------------------------------------"

cd "$BASE_DIR"

if [ ! -f "$DEPLOY_DIR/nginx.conf" ]; then
    cp nginx.conf "$DEPLOY_DIR/nginx.conf"
    echo "✓ nginx.conf 已复制"
fi

if [ ! -f "$DEPLOY_DIR/squid.conf" ]; then
    cp squid.conf "$DEPLOY_DIR/squid.conf"
    echo "✓ squid.conf 已复制"
fi

echo ""
echo "步骤4: 启动服务..."
echo "--------------------------------------"

cd "$DEPLOY_DIR"
docker compose -f docker-compose.offline.yaml up -d

echo ""
echo "等待服务启动..."
sleep 30

echo ""
echo "步骤5: 检查服务状态..."
echo "--------------------------------------"

docker compose -f docker-compose.offline.yaml ps

echo ""
echo "步骤6: 查看服务日志..."
echo "--------------------------------------"

docker compose -f docker-compose.offline.yaml logs --tail=50

echo ""
echo "======================================"
echo "离线部署完成!"
echo "======================================"
echo ""
echo "访问地址: http://localhost"
echo ""
echo "常用命令:"
echo "查看所有服务: docker compose -f docker-compose.offline.yaml ps"
echo "查看日志: docker compose -f docker-compose.offline.yaml logs -f"
echo "停止服务: docker compose -f docker-compose.offline.yaml down"
echo "重启服务: docker compose -f docker-compose.offline.yaml restart"
echo ""