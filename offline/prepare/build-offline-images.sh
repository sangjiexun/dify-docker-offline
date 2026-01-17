#!/bin/bash

set -e

echo "======================================"
echo "Dify 离线镜像构建脚本"
echo "======================================"
echo ""

BASE_DIR="e:/ai-tools-100/dify-docker"
OFFLINE_DIR="$BASE_DIR/offline"

echo "步骤1: 检查依赖..."
echo "--------------------------------------"

if [ ! -d "$OFFLINE_DIR/packages/python" ]; then
    echo "错误: Python依赖包目录不存在"
    echo "请先运行: ./offline/prepare/download-dependencies.sh"
    exit 1
fi
echo "✓ Python依赖包存在"

if [ ! -f "$OFFLINE_DIR/packages/node/node_modules.tar.gz" ]; then
    echo "错误: Node.js依赖包不存在"
    echo "请先运行: ./offline/prepare/download-dependencies.sh"
    exit 1
fi
echo "✓ Node.js依赖包存在"

if [ ! -d "$OFFLINE_DIR/packages/docker" ]; then
    echo "错误: Docker基础镜像目录不存在"
    echo "请先运行: ./offline/prepare/download-dependencies.sh"
    exit 1
fi
echo "✓ Docker基础镜像存在"

if [ ! -d "$BASE_DIR/dify" ]; then
    echo "错误: Dify源代码不存在"
    echo "请先下载Dify源代码"
    exit 1
fi
echo "✓ Dify源代码存在"

echo ""
echo "步骤2: 导入Docker基础镜像..."
echo "--------------------------------------"

cd "$OFFLINE_DIR/packages/docker"
for image in *.tar; do
    echo "导入镜像: $image"
    docker load -i "$image"
done
echo "✓ Docker基础镜像导入完成"

echo ""
echo "步骤3: 构建dify-infra镜像..."
echo "--------------------------------------"

cd "$BASE_DIR"
docker build -f Dockerfile.infra.offline -t dify-infra:latest .
echo "✓ dify-infra镜像构建完成"

echo ""
echo "步骤4: 构建dify-api镜像..."
echo "--------------------------------------"

docker build -f Dockerfile.api.offline -t dify-api:latest .
echo "✓ dify-api镜像构建完成"

echo ""
echo "步骤5: 构建dify-worker镜像..."
echo "--------------------------------------"

docker build -f Dockerfile.worker.offline -t dify-worker:latest .
echo "✓ dify-worker镜像构建完成"

echo ""
echo "步骤6: 构建dify-web镜像..."
echo "--------------------------------------"

docker build -f Dockerfile.web.offline -t dify-web:latest .
echo "✓ dify-web镜像构建完成"

echo ""
echo "步骤7: 导出镜像..."
echo "--------------------------------------"

mkdir -p "$OFFLINE_DIR/images"

docker save dify-infra:latest -o "$OFFLINE_DIR/images/dify-infra.tar"
echo "✓ dify-infra.tar导出完成"

docker save dify-api:latest -o "$OFFLINE_DIR/images/dify-api.tar"
echo "✓ dify-api.tar导出完成"

docker save dify-worker:latest -o "$OFFLINE_DIR/images/dify-worker.tar"
echo "✓ dify-worker.tar导出完成"

docker save dify-web:latest -o "$OFFLINE_DIR/images/dify-web.tar"
echo "✓ dify-web.tar导出完成"

echo ""
echo "步骤8: 统计镜像大小..."
echo "--------------------------------------"

ls -lh "$OFFLINE_DIR/images/"

echo ""
echo "======================================"
echo "离线镜像构建完成!"
echo "======================================"
echo ""
echo "镜像已保存到: $OFFLINE_DIR/images/"
echo ""
echo "下一步: 运行镜像导出脚本"
echo "  ./offline/prepare/export-images.sh"
echo ""