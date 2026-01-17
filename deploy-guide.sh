#!/bin/bash

set -e

echo "======================================"
echo "Dify 项目部署完整指南"
echo "======================================"
echo ""

BASE_DIR="e:/ai-tools-100/dify-docker"

echo "1. 环境检查..."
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
echo "2. 检查基础镜像..."
echo "--------------------------------------"

if [ ! -f "$BASE_DIR/uos1050eu2_python3.12.7.tar" ]; then
    echo "警告: 基础镜像文件不存在"
    echo "请确保基础镜像文件位于: $BASE_DIR/uos1050eu2_python3.12.7.tar"
    read -p "是否继续? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
else
    echo "✓ 基础镜像文件存在"
fi

echo ""
echo "3. 加载基础镜像..."
echo "--------------------------------------"

if [ -f "$BASE_DIR/uos1050eu2_python3.12.7.tar" ]; then
    docker load -i "$BASE_DIR/uos1050eu2_python3.12.7.tar"
    echo "✓ 基础镜像加载完成"
fi

echo ""
echo "4. 检查Dify源代码..."
echo "--------------------------------------"

if [ ! -d "$BASE_DIR/dify" ]; then
    echo "警告: Dify源代码不存在"
    echo "正在下载Dify源代码..."
    cd "$BASE_DIR"
    git clone https://github.com/langgenius/dify.git
    echo "✓ Dify源代码下载完成"
else
    echo "✓ Dify源代码已存在"
fi

echo ""
echo "5. 构建Dify镜像..."
echo "--------------------------------------"

cd "$BASE_DIR"
chmod +x build-images.sh
./build-images.sh

echo ""
echo "6. 部署方式选择..."
echo "--------------------------------------"
echo "请选择部署方式:"
echo "1. 单机部署 (推荐用于测试)"
echo "2. Kubernetes分布式部署 (推荐用于生产)"
echo ""
read -p "请输入选项 (1/2): " choice

case $choice in
    1)
        echo ""
        echo "7. 单机部署..."
        echo "--------------------------------------"
        chmod +x deploy-standalone.sh
        ./deploy-standalone.sh
        ;;
    2)
        echo ""
        echo "7. Kubernetes部署..."
        echo "--------------------------------------"
        
        if ! command -v kubectl &> /dev/null; then
            echo "错误: kubectl未安装"
            exit 1
        fi
        echo "✓ kubectl已安装: $(kubectl version --client --short)"
        
        cd "$BASE_DIR/k8s"
        chmod +x deploy.sh
        ./deploy.sh
        ;;
    *)
        echo "无效选项"
        exit 1
        ;;
esac

echo ""
echo "======================================"
echo "部署完成!"
echo "======================================"
echo ""
echo "访问地址:"
if [ "$choice" == "1" ]; then
    echo "http://localhost"
else
    echo "使用端口转发访问:"
    echo "kubectl port-forward svc/dify-nginx 8080:80 -n dify-system"
    echo "然后访问: http://localhost:8080"
fi
echo ""
echo "常用命令:"
echo "查看日志: docker compose logs -f"
echo "停止服务: docker compose down"
echo "重启服务: docker compose restart"
echo ""
echo "详细文档请查看:"
echo "- 部署文档: $BASE_DIR/DEPLOYMENT.md"
echo "- 测试方案: $BASE_DIR/TEST_PLAN.md"
echo ""