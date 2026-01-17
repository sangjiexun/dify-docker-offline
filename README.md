# Dify 核心镜像构建方案

## 四个核心镜像架构

基于Dify的蜂巢架构，将系统划分为四个核心镜像：

### 1. dify-api
- **功能**: API服务，处理所有HTTP请求和API调用
- **端口**: 5001
- **依赖**: PostgreSQL, Redis, Weaviate

### 2. dify-worker  
- **功能**: 后台任务处理器，处理异步任务
- **端口**: 无
- **依赖**: PostgreSQL, Redis, Weaviate

### 3. dify-web
- **功能**: 前端Web界面
- **端口**: 3000
- **依赖**: API服务

### 4. dify-infra
- **功能**: 基础设施服务集合
- **包含组件**:
  - PostgreSQL (db) - 端口 5432
  - Redis - 端口 6379
  - Weaviate - 端口 8080
  - Nginx - 端口 80
  - SSRF Proxy - 端口 3128
  - Sandbox - 端口 8194

## 基础镜像
所有镜像基于: `e:\ai-tools-100\dify-docker\uos1050eu2_python3.12.7.tar`

## 镜像构建顺序
1. dify-infra (基础设施)
2. dify-api (API服务)
3. dify-worker (后台任务)
4. dify-web (前端界面)

## 网络架构
- 所有服务在同一个Docker网络中通信
- 使用内部DNS进行服务发现
- Nginx作为反向代理和负载均衡器