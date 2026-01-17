@echo off
setlocal enabledelayedexpansion

echo ======================================
echo Dify 离线K8s部署
echo ======================================
echo.

set K8S_DIR=e:\ai-tools-100\dify-docker\offline\k8s

echo 步骤1: 检查环境...
echo --------------------------------------

kubectl version --client >nul 2>&1
if %errorlevel% neq 0 (
    echo 错误: kubectl未安装
    exit /b 1
)
echo kubectl已安装:
kubectl version --client --short

echo.
echo 步骤2: 检查K8s集群...
echo --------------------------------------

kubectl cluster-info
if %errorlevel% neq 0 (
    echo 错误: 无法连接到K8s集群
    exit /b 1
)
echo K8s集群连接正常

echo.
echo 步骤3: 检查镜像...
echo --------------------------------------

docker images | findstr "dify-infra" >nul
if %errorlevel% neq 0 (
    echo 错误: 镜像 dify-infra:latest 不存在
    echo 请先运行: offline\deploy\import-images.bat
    exit /b 1
)
echo dify-infra:latest

docker images | findstr "dify-api" >nul
if %errorlevel% neq 0 (
    echo 错误: 镜像 dify-api:latest 不存在
    echo 请先运行: offline\deploy\import-images.bat
    exit /b 1
)
echo dify-api:latest

docker images | findstr "dify-worker" >nul
if %errorlevel% neq 0 (
    echo 错误: 镜像 dify-worker:latest 不存在
    echo 请先运行: offline\deploy\import-images.bat
    exit /b 1
)
echo dify-worker:latest

docker images | findstr "dify-web" >nul
if %errorlevel% neq 0 (
    echo 错误: 镜像 dify-web:latest 不存在
    echo 请先运行: offline\deploy\import-images.bat
    exit /b 1
)
echo dify-web:latest

docker images | findstr "postgres:15-alpine" >nul
if %errorlevel% neq 0 (
    echo 错误: 镜像 postgres:15-alpine 不存在
    echo 请先运行: offline\deploy\import-images.bat
    exit /b 1
)
echo postgres:15-alpine

docker images | findstr "redis:7-alpine" >nul
if %errorlevel% neq 0 (
    echo 错误: 镜像 redis:7-alpine 不存在
    echo 请先运行: offline\deploy\import-images.bat
    exit /b 1
)
echo redis:7-alpine

docker images | findstr "weaviate/weaviate" >nul
if %errorlevel% neq 0 (
    echo 错误: 镜像 weaviate/weaviate:latest 不存在
    echo 请先运行: offline\deploy\import-images.bat
    exit /b 1
)
echo weaviate/weaviate:latest

docker images | findstr "nginx:alpine" >nul
if %errorlevel% neq 0 (
    echo 错误: 镜像 nginx:alpine 不存在
    echo 请先运行: offline\deploy\import-images.bat
    exit /b 1
)
echo nginx:alpine

docker images | findstr "ubuntu/squid" >nul
if %errorlevel% neq 0 (
    echo 错误: 镜像 ubuntu/squid:latest 不存在
    echo 请先运行: offline\deploy\import-images.bat
    exit /b 1
)
echo ubuntu/squid:latest

docker images | findstr "langgenius/dify-sandbox" >nul
if %errorlevel% neq 0 (
    echo 错误: 镜像 langgenius/dify-sandbox:latest 不存在
    echo 请先运行: offline\deploy\import-images.bat
    exit /b 1
)
echo langgenius/dify-sandbox:latest

echo.
echo 步骤4: 创建命名空间...
echo --------------------------------------

kubectl apply -f "%K8S_DIR%\00-namespace.yaml"
echo 命名空间创建完成

echo.
echo 步骤5: 创建配置和密钥...
echo --------------------------------------

kubectl apply -f "%K8S_DIR%\01-configmap-secret.yaml"
echo 配置和密钥创建完成

echo.
echo 步骤6: 部署数据库...
echo --------------------------------------

kubectl apply -f "%K8S_DIR%\02-postgres.yaml"
echo 等待数据库就绪...
kubectl wait --for=condition=ready pod -l app=dify-db -n dify-system --timeout=300s
echo 数据库部署完成

echo.
echo 步骤7: 部署Redis...
echo --------------------------------------

kubectl apply -f "%K8S_DIR%\03-redis.yaml"
echo 等待Redis就绪...
kubectl wait --for=condition=ready pod -l app=dify-redis -n dify-system --timeout=300s
echo Redis部署完成

echo.
echo 步骤8: 部署Weaviate...
echo --------------------------------------

kubectl apply -f "%K8S_DIR%\04-weaviate.yaml"
echo 等待Weaviate就绪...
kubectl wait --for=condition=ready pod -l app=dify-weaviate -n dify-system --timeout=300s
echo Weaviate部署完成

echo.
echo 步骤9: 部署SSRF代理...
echo --------------------------------------

kubectl apply -f "%K8S_DIR%\05-ssrf-proxy.yaml"
echo 等待SSRF代理就绪...
kubectl wait --for=condition=ready pod -l app=dify-ssrf-proxy -n dify-system --timeout=300s
echo SSRF代理部署完成

echo.
echo 步骤10: 部署Sandbox...
echo --------------------------------------

kubectl apply -f "%K8S_DIR%\06-sandbox.yaml"
echo 等待Sandbox就绪...
kubectl wait --for=condition=ready pod -l app=dify-sandbox -n dify-system --timeout=300s
echo Sandbox部署完成

echo.
echo 步骤11: 部署API服务...
echo --------------------------------------

kubectl apply -f "%K8S_DIR%\07-api.yaml"
echo 等待API服务就绪...
kubectl wait --for=condition=ready pod -l app=dify-api -n dify-system --timeout=300s
echo API服务部署完成

echo.
echo 步骤12: 部署Worker服务...
echo --------------------------------------

kubectl apply -f "%K8S_DIR%\08-worker.yaml"
echo 等待Worker服务就绪...
kubectl wait --for=condition=ready pod -l app=dify-worker -n dify-system --timeout=300s
echo Worker服务部署完成

echo.
echo 步骤13: 部署Web服务...
echo --------------------------------------

kubectl apply -f "%K8S_DIR%\09-web.yaml"
echo 等待Web服务就绪...
kubectl wait --for=condition=ready pod -l app=dify-web -n dify-system --timeout=300s
echo Web服务部署完成

echo.
echo 步骤14: 部署Nginx...
echo --------------------------------------

kubectl apply -f "%K8S_DIR%\10-nginx.yaml"
echo 等待Nginx就绪...
kubectl wait --for=condition=ready pod -l app=dify-nginx -n dify-system --timeout=300s
echo Nginx部署完成

echo.
echo 步骤15: 检查服务状态...
echo --------------------------------------

kubectl get pods -n dify-system
kubectl get svc -n dify-system

echo.
echo ======================================
echo 离线K8s部署完成!
echo ======================================
echo.
echo 使用端口转发访问:
echo kubectl port-forward svc/dify-nginx 8080:80 -n dify-system
echo 然后访问: http://localhost:8080
echo.
echo 查看日志:
echo kubectl logs -f deployment/dify-api -n dify-system
echo kubectl logs -f deployment/dify-worker -n dify-system
echo kubectl logs -f deployment/dify-web -n dify-system
echo.

pause