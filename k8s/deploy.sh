#!/bin/bash

set -e

K8S_DIR="e:/ai-tools-100/dify-docker/k8s"

echo "开始部署Dify到Kubernetes..."

echo "步骤1: 创建命名空间..."
kubectl apply -f "$K8S_DIR/00-namespace.yaml"
echo "命名空间创建完成"

echo ""
echo "步骤2: 创建配置和密钥..."
kubectl apply -f "$K8S_DIR/01-configmap-secret.yaml"
echo "配置和密钥创建完成"

echo ""
echo "步骤3: 部署数据库..."
kubectl apply -f "$K8S_DIR/02-postgres.yaml"
kubectl wait --for=condition=ready pod -l app=dify-db -n dify-system --timeout=300s
echo "数据库部署完成"

echo ""
echo "步骤4: 部署Redis..."
kubectl apply -f "$K8S_DIR/03-redis.yaml"
kubectl wait --for=condition=ready pod -l app=dify-redis -n dify-system --timeout=300s
echo "Redis部署完成"

echo ""
echo "步骤5: 部署Weaviate..."
kubectl apply -f "$K8S_DIR/04-weaviate.yaml"
kubectl wait --for=condition=ready pod -l app=dify-weaviate -n dify-system --timeout=300s
echo "Weaviate部署完成"

echo ""
echo "步骤6: 部署SSRF代理..."
kubectl apply -f "$K8S_DIR/05-ssrf-proxy.yaml"
kubectl wait --for=condition=ready pod -l app=dify-ssrf-proxy -n dify-system --timeout=300s
echo "SSRF代理部署完成"

echo ""
echo "步骤7: 部署Sandbox..."
kubectl apply -f "$K8S_DIR/06-sandbox.yaml"
kubectl wait --for=condition=ready pod -l app=dify-sandbox -n dify-system --timeout=300s
echo "Sandbox部署完成"

echo ""
echo "步骤8: 部署API服务..."
kubectl apply -f "$K8S_DIR/07-api.yaml"
kubectl wait --for=condition=ready pod -l app=dify-api -n dify-system --timeout=300s
echo "API服务部署完成"

echo ""
echo "步骤9: 部署Worker服务..."
kubectl apply -f "$K8S_DIR/08-worker.yaml"
kubectl wait --for=condition=ready pod -l app=dify-worker -n dify-system --timeout=300s
echo "Worker服务部署完成"

echo ""
echo "步骤10: 部署Web服务..."
kubectl apply -f "$K8S_DIR/09-web.yaml"
kubectl wait --for=condition=ready pod -l app=dify-web -n dify-system --timeout=300s
echo "Web服务部署完成"

echo ""
echo "步骤11: 部署Nginx..."
kubectl apply -f "$K8S_DIR/10-nginx.yaml"
kubectl wait --for=condition=ready pod -l app=dify-nginx -n dify-system --timeout=300s
echo "Nginx部署完成"

echo ""
echo "所有服务部署完成!"
echo ""
echo "获取服务状态..."
kubectl get pods -n dify-system
kubectl get svc -n dify-system

echo ""
echo "获取Nginx服务的外部访问地址..."
EXTERNAL_IP=$(kubectl get svc dify-nginx -n dify-system -o jsonpath='{.status.loadBalancer.ingress[0].ip}')
if [ -z "$EXTERNAL_IP" ]; then
    EXTERNAL_IP=$(kubectl get svc dify-nginx -n dify-system -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')
fi

if [ -n "$EXTERNAL_IP" ]; then
    echo "访问地址: http://$EXTERNAL_IP"
else
    echo "使用端口转发访问:"
    echo "kubectl port-forward svc/dify-nginx 8080:80 -n dify-system"
    echo "然后访问: http://localhost:8080"
fi

echo ""
echo "查看日志:"
echo "kubectl logs -f deployment/dify-api -n dify-system"
echo "kubectl logs -f deployment/dify-worker -n dify-system"
echo "kubectl logs -f deployment/dify-web -n dify-system"