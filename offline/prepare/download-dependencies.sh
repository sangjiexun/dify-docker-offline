#!/bin/bash

set -e

echo "======================================"
echo "Dify 离线依赖下载脚本"
echo "======================================"
echo ""

BASE_DIR="e:/ai-tools-100/dify-docker"
OFFLINE_DIR="$BASE_DIR/offline"
PACKAGES_DIR="$OFFLINE_DIR/packages"

echo "步骤1: 创建目录结构..."
echo "--------------------------------------"
mkdir -p "$PACKAGES_DIR/python"
mkdir -p "$PACKAGES_DIR/node"
mkdir -p "$PACKAGES_DIR/docker"
echo "✓ 目录结构创建完成"

echo ""
echo "步骤2: 下载Python依赖..."
echo "--------------------------------------"

if [ -d "$BASE_DIR/dify/api" ]; then
    cd "$BASE_DIR/dify/api"
    echo "下载API Python依赖..."
    pip download -r requirements.txt -d "$PACKAGES_DIR/python/"
    echo "✓ Python依赖下载完成"
else
    echo "警告: dify/api目录不存在，跳过Python依赖下载"
fi

echo ""
echo "步骤3: 下载Node.js依赖..."
echo "--------------------------------------"

if [ -d "$BASE_DIR/dify/web" ]; then
    cd "$BASE_DIR/dify/web"
    echo "下载Node.js依赖..."
    npm install
    echo "✓ Node.js依赖下载完成"
    
    echo "打包node_modules..."
    tar -czf "$PACKAGES_DIR/node/node_modules.tar.gz" node_modules/
    echo "✓ node_modules打包完成"
else
    echo "警告: dify/web目录不存在，跳过Node.js依赖下载"
fi

echo ""
echo "步骤4: 下载Docker基础镜像..."
echo "--------------------------------------"

echo "下载postgres:15-alpine..."
docker pull postgres:15-alpine
echo "✓ postgres:15-alpine下载完成"

echo "下载redis:7-alpine..."
docker pull redis:7-alpine
echo "✓ redis:7-alpine下载完成"

echo "下载weaviate/weaviate:latest..."
docker pull weaviate/weaviate:latest
echo "✓ weaviate/weaviate:latest下载完成"

echo "下载nginx:alpine..."
docker pull nginx:alpine
echo "✓ nginx:alpine下载完成"

echo "下载ubuntu/squid:latest..."
docker pull ubuntu/squid:latest
echo "✓ ubuntu/squid:latest下载完成"

echo "下载langgenius/dify-sandbox:latest..."
docker pull langgenius/dify-sandbox:latest
echo "✓ langgenius/dify-sandbox:latest下载完成"

echo ""
echo "步骤5: 导出Docker基础镜像..."
echo "--------------------------------------"

docker save postgres:15-alpine -o "$PACKAGES_DIR/docker/postgres.tar"
echo "✓ postgres.tar导出完成"

docker save redis:7-alpine -o "$PACKAGES_DIR/docker/redis.tar"
echo "✓ redis.tar导出完成"

docker save weaviate/weaviate:latest -o "$PACKAGES_DIR/docker/weaviate.tar"
echo "✓ weaviate.tar导出完成"

docker save nginx:alpine -o "$PACKAGES_DIR/docker/nginx.tar"
echo "✓ nginx.tar导出完成"

docker save ubuntu/squid:latest -o "$PACKAGES_DIR/docker/squid.tar"
echo "✓ squid.tar导出完成"

docker save langgenius/dify-sandbox:latest -o "$PACKAGES_DIR/docker/sandbox.tar"
echo "✓ sandbox.tar导出完成"

echo ""
echo "步骤6: 统计下载内容..."
echo "--------------------------------------"

echo "Python依赖包数量: $(ls -1 $PACKAGES_DIR/python/ | wc -l)"
echo "Python依赖包大小: $(du -sh $PACKAGES_DIR/python/ | cut -f1)"
echo ""
echo "Node.js依赖包: $(ls -lh $PACKAGES_DIR/node/node_modules.tar.gz | awk '{print $5}')"
echo ""
echo "Docker镜像数量: $(ls -1 $PACKAGES_DIR/docker/ | wc -l)"
echo "Docker镜像大小: $(du -sh $PACKAGES_DIR/docker/ | cut -f1)"

echo ""
echo "======================================"
echo "依赖下载完成!"
echo "======================================"
echo ""
echo "所有依赖已下载到: $PACKAGES_DIR"
echo ""
echo "下一步: 运行离线镜像构建脚本"
echo "  ./offline/prepare/build-offline-images.sh"
echo ""