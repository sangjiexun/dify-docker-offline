@echo off
setlocal enabledelayedexpansion

set K8S_DIR=e:\ai-tools-100\dify-docker\k8s

echo 开始部署Dify到Kubernetes...

echo 步骤1: 创建命名空间...
kubectl apply -f "%K8S_DIR%\00-namespace.yaml"
echo 命名空间创建完成

echo.
echo 步骤2: 创建配置和密钥...
kubectl apply -f "%K8S_DIR%\01-configmap-secret.yaml"
echo 配置和密钥创建完成

echo.
echo 步骤3: 部署数据库...
kubectl apply -f "%K8S_DIR%\02-postgres.yaml"
echo 等待数据库就绪...
kubectl wait --for=condition=ready pod -l app=dify-db -n dify-system --timeout=300s
echo 数据库部署完成

echo.
echo 步骤4: 部署Redis...
kubectl apply -f "%K8S_DIR%\03-redis.yaml"
echo 等待Redis就绪...
kubectl wait --for=condition=ready pod -l app=dify-redis -n dify-system --timeout=300s
echo Redis部署完成

echo.
echo 步骤5: 部署Weaviate...
kubectl apply -f "%K8S_DIR%\04-weaviate.yaml"
echo 等待Weaviate就绪...
kubectl wait --for=condition=ready pod -l app=dify-weaviate -n dify-system --timeout=300s
echo Weaviate部署完成

echo.
echo 步骤6: 部署SSRF代理...
kubectl apply -f "%K8S_DIR%\05-ssrf-proxy.yaml"
echo 等待SSRF代理就绪...
kubectl wait --for=condition=ready pod -l app=dify-ssrf-proxy -n dify-system --timeout=300s
echo SSRF代理部署完成

echo.
echo 步骤7: 部署Sandbox...
kubectl apply -f "%K8S_DIR%\06-sandbox.yaml"
echo 等待Sandbox就绪...
kubectl wait --for=condition=ready pod -l app=dify-sandbox -n dify-system --timeout=300s
echo Sandbox部署完成

echo.
echo 步骤8: 部署API服务...
kubectl apply -f "%K8S_DIR%\07-api.yaml"
echo 等待API服务就绪...
kubectl wait --for=condition=ready pod -l app=dify-api -n dify-system --timeout=300s
echo API服务部署完成

echo.
echo 步骤9: 部署Worker服务...
kubectl apply -f "%K8S_DIR%\08-worker.yaml"
echo 等待Worker服务就绪...
kubectl wait --for=condition=ready pod -l app=dify-worker -n dify-system --timeout=300s
echo Worker服务部署完成

echo.
echo 步骤10: 部署Web服务...
kubectl apply -f "%K8S_DIR%\09-web.yaml"
echo 等待Web服务就绪...
kubectl wait --for=condition=ready pod -l app=dify-web -n dify-system --timeout=300s
echo Web服务部署完成

echo.
echo 步骤11: 部署Nginx...
kubectl apply -f "%K8S_DIR%\10-nginx.yaml"
echo 等待Nginx就绪...
kubectl wait --for=condition=ready pod -l app=dify-nginx -n dify-system --timeout=300s
echo Nginx部署完成

echo.
echo 所有服务部署完成!
echo.
echo 获取服务状态...
kubectl get pods -n dify-system
kubectl get svc -n dify-system

echo.
echo 使用端口转发访问:
echo kubectl port-forward svc/dify-nginx 8080:80 -n dify-system
echo 然后访问: http://localhost:8080

echo.
echo 查看日志:
echo kubectl logs -f deployment/dify-api -n dify-system
echo kubectl logs -f deployment/dify-worker -n dify-system
echo kubectl logs -f deployment/dify-web -n dify-system

pause