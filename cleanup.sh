#!/bin/bash

set -e

BASE_DIR="e:/ai-tools-100/dify-docker"

echo "开始清理Dify部署..."

cd "$BASE_DIR"

echo "停止所有服务..."
docker-compose down -v

echo "删除所有Dify相关容器..."
docker ps -a | grep dify | awk '{print $1}' | xargs -r docker rm -f

echo "删除所有Dify相关镜像..."
docker images | grep dify | awk '{print $3}' | xargs -r docker rmi -f

echo "删除所有Dify相关卷..."
docker volume ls | grep dify | awk '{print $2}' | xargs -r docker volume rm -f

echo "删除Dify网络..."
docker network ls | grep dify | awk '{print $2}' | xargs -r docker network rm -f

echo "清理完成!"