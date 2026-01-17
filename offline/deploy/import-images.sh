#!/bin/bash

set -e

echo "======================================"
echo "Dify 离线部署 - 导入镜像"
echo "======================================"
echo ""

BASE_DIR="e:/ai-tools-100/dify-docker"
OFFLINE_DIR="$BASE_DIR/offline"
IMAGES_DIR="$OFFLINE_DIR/images"

echo "步骤1: 检查镜像文件..."
echo "--------------------------------------"

if [ ! -d "$IMAGES_DIR" ]; then
    echo "错误: 镜像目录不存在"
    echo "请确保已传输镜像文件到: $IMAGES_DIR"
    exit 1
fi

echo "检查镜像文件..."
for image in dify-infra.tar dify-api.tar dify-worker.tar dify-web.tar; do
    if [ ! -f "$IMAGES_DIR/$image" ]; then
        echo "错误: 缺少镜像文件 $image"
        exit 1
    fi
    echo "✓ $image"
done

for image in postgres.tar redis.tar weaviate.tar nginx.tar squid.tar sandbox.tar; do
    if [ ! -f "$IMAGES_DIR/$image" ]; then
        echo "警告: 缺少基础镜像文件 $image"
    else
        echo "✓ $image"
    fi
done

echo ""
echo "步骤2: 验证镜像文件..."
echo "--------------------------------------"

cd "$IMAGES_DIR"
for file in *.tar; do
    if [ -f "$file" ]; then
        if [ -f "$file.sha256" ]; then
            echo "验证 $file..."
            sha256sum -c "$file.sha256"
            if [ $? -eq 0 ]; then
                echo "✓ $file 校验通过"
            else
                echo "✗ $file 校验失败"
                exit 1
            fi
        else
            echo "警告: $file 没有校验文件，跳过验证"
        fi
    fi
done

echo ""
echo "步骤3: 导入Dify核心镜像..."
echo "--------------------------------------"

echo "导入 dify-infra:latest..."
docker load -i "$IMAGES_DIR/dify-infra.tar"
echo "✓ dify-infra:latest 导入完成"

echo "导入 dify-api:latest..."
docker load -i "$IMAGES_DIR/dify-api.tar"
echo "✓ dify-api:latest 导入完成"

echo "导入 dify-worker:latest..."
docker load -i "$IMAGES_DIR/dify-worker.tar"
echo "✓ dify-worker:latest 导入完成"

echo "导入 dify-web:latest..."
docker load -i "$IMAGES_DIR/dify-web.tar"
echo "✓ dify-web:latest 导入完成"

echo ""
echo "步骤4: 导入基础镜像..."
echo "--------------------------------------"

if [ -f "$IMAGES_DIR/postgres.tar" ]; then
    echo "导入 postgres:15-alpine..."
    docker load -i "$IMAGES_DIR/postgres.tar"
    echo "✓ postgres:15-alpine 导入完成"
fi

if [ -f "$IMAGES_DIR/redis.tar" ]; then
    echo "导入 redis:7-alpine..."
    docker load -i "$IMAGES_DIR/redis.tar"
    echo "✓ redis:7-alpine 导入完成"
fi

if [ -f "$IMAGES_DIR/weaviate.tar" ]; then
    echo "导入 weaviate/weaviate:latest..."
    docker load -i "$IMAGES_DIR/weaviate.tar"
    echo "✓ weaviate/weaviate:latest 导入完成"
fi

if [ -f "$IMAGES_DIR/nginx.tar" ]; then
    echo "导入 nginx:alpine..."
    docker load -i "$IMAGES_DIR/nginx.tar"
    echo "✓ nginx:alpine 导入完成"
fi

if [ -f "$IMAGES_DIR/squid.tar" ]; then
    echo "导入 ubuntu/squid:latest..."
    docker load -i "$IMAGES_DIR/squid.tar"
    echo "✓ ubuntu/squid:latest 导入完成"
fi

if [ -f "$IMAGES_DIR/sandbox.tar" ]; then
    echo "导入 langgenius/dify-sandbox:latest..."
    docker load -i "$IMAGES_DIR/sandbox.tar"
    echo "✓ langgenius/dify-sandbox:latest 导入完成"
fi

echo ""
echo "步骤5: 验证导入的镜像..."
echo "--------------------------------------"

echo "已导入的镜像:"
docker images | grep -E "dify|postgres|redis|weaviate|nginx|squid|sandbox"

echo ""
echo "======================================"
echo "镜像导入完成!"
echo "======================================"
echo ""
echo "下一步: 运行离线部署脚本"
echo "  ./offline/deploy/deploy-offline.sh"
echo ""