#!/bin/bash

set -e

BASE_DIR="e:/ai-tools-100/dify-docker"

echo "开始单机部署Dify..."

echo "步骤1: 加载基础镜像..."
if [ -f "$BASE_DIR/uos1050eu2_python3.12.7.tar" ]; then
    docker load -i "$BASE_DIR/uos1050eu2_python3.12.7.tar"
    echo "基础镜像加载完成"
else
    echo "错误: 基础镜像文件不存在"
    exit 1
fi

echo ""
echo "步骤2: 加载Dify镜像..."
if [ -d "$BASE_DIR/images" ]; then
    for image in "$BASE_DIR/images"/*.tar; do
        if [ -f "$image" ]; then
            docker load -i "$image"
            echo "加载镜像: $image"
        fi
    done
    echo "Dify镜像加载完成"
else
    echo "警告: 未找到images目录，跳过镜像加载"
fi

echo ""
echo "步骤3: 启动服务..."
cd "$BASE_DIR"
docker-compose up -d

echo ""
echo "等待服务启动..."
sleep 30

echo ""
echo "检查服务状态..."
docker-compose ps

echo ""
echo "查看日志..."
docker-compose logs --tail=50

echo ""
echo "部署完成!"
echo ""
echo "访问地址: http://localhost"
echo ""
echo "常用命令:"
echo "查看所有服务: docker-compose ps"
echo "查看日志: docker-compose logs -f [service_name]"
echo "停止服务: docker-compose down"
echo "重启服务: docker-compose restart [service_name]"