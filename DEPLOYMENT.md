# Dify 项目部署文档

## 项目概述

本项目提供了Dify AI应用开发平台的完整部署方案，包括：
- 四个核心Docker镜像的构建
- Kubernetes分布式部署配置
- 单机部署测试方案

## 目录结构

```
e:\ai-tools-100\dify-docker\
├── README.md                    # 项目说明文档
├── TEST_PLAN.md                 # 测试方案文档
├── Dockerfile.api               # API服务镜像构建文件
├── Dockerfile.worker            # Worker服务镜像构建文件
├── Dockerfile.web               # Web服务镜像构建文件
├── Dockerfile.infra             # 基础设施镜像构建文件
├── build-images.sh              # Linux/Mac镜像构建脚本
├── build-images.bat             # Windows镜像构建脚本
├── docker-compose.yaml          # 单机部署配置文件
├── nginx.conf                   # Nginx配置文件
├── squid.conf                   # Squid代理配置文件
├── deploy-standalone.sh         # Linux/Mac单机部署脚本
├── deploy-standalone.bat        # Windows单机部署脚本
├── cleanup.sh                   # Linux/Mac清理脚本
├── cleanup.bat                  # Windows清理脚本
├── k8s/                         # Kubernetes部署配置目录
│   ├── 00-namespace.yaml        # 命名空间配置
│   ├── 01-configmap-secret.yaml # 配置和密钥
│   ├── 02-postgres.yaml         # PostgreSQL配置
│   ├── 03-redis.yaml            # Redis配置
│   ├── 04-weaviate.yaml         # Weaviate配置
│   ├── 05-ssrf-proxy.yaml       # SSRF代理配置
│   ├── 06-sandbox.yaml          # Sandbox配置
│   ├── 07-api.yaml              # API服务配置
│   ├── 08-worker.yaml           # Worker服务配置
│   ├── 09-web.yaml              # Web服务配置
│   ├── 10-nginx.yaml            # Nginx配置
│   ├── deploy.sh                # Linux/Mac K8s部署脚本
│   └── deploy.bat               # Windows K8s部署脚本
└── images/                      # 镜像存储目录（构建后生成）
    ├── dify-infra.tar
    ├── dify-api.tar
    ├── dify-worker.tar
    └── dify-web.tar
```

## 四个核心镜像说明

### 1. dify-infra
基础设施服务集合，包含：
- PostgreSQL (数据库)
- Redis (缓存)
- Weaviate (向量数据库)
- Nginx (反向代理)
- SSRF Proxy (安全代理)
- Sandbox (代码执行环境)

### 2. dify-api
API服务，处理所有HTTP请求和API调用。

### 3. dify-worker
后台任务处理器，处理异步任务。

### 4. dify-web
前端Web界面，提供用户交互界面。

## 快速开始

### 方式一：单机部署（推荐用于测试）

1. **构建镜像**
   ```bash
   # Windows
   build-images.bat
   
   # Linux/Mac
   chmod +x build-images.sh
   ./build-images.sh
   ```

2. **部署服务**
   ```bash
   # Windows
   deploy-standalone.bat
   
   # Linux/Mac
   chmod +x deploy-standalone.sh
   ./deploy-standalone.sh
   ```

3. **访问服务**
   ```
   http://localhost
   ```

### 方式二：Kubernetes分布式部署（推荐用于生产）

1. **构建镜像**
   ```bash
   # Windows
   build-images.bat
   
   # Linux/Mac
   chmod +x build-images.sh
   ./build-images.sh
   ```

2. **加载镜像到K8s集群**
   ```bash
   # 将镜像保存到本地
   docker save dify-infra:latest -o dify-infra.tar
   docker save dify-api:latest -o dify-api.tar
   docker save dify-worker:latest -o dify-worker.tar
   docker save dify-web:latest -o dify-web.tar
   
   # 在每个K8s节点上加载镜像
   docker load -i dify-infra.tar
   docker load -i dify-api.tar
   docker load -i dify-worker.tar
   docker load -i dify-web.tar
   ```

3. **部署到K8s**
   ```bash
   # Windows
   cd k8s
   deploy.bat
   
   # Linux/Mac
   cd k8s
   chmod +x deploy.sh
   ./deploy.sh
   ```

4. **访问服务**
   ```bash
   # 使用端口转发
   kubectl port-forward svc/dify-nginx 8080:80 -n dify-system
   
   # 访问
   http://localhost:8080
   ```

## 配置说明

### 环境变量

主要环境变量配置在 `k8s/01-configmap-secret.yaml` 中：

- `LOG_LEVEL`: 日志级别 (INFO/DEBUG)
- `MODE`: 运行模式 (production/development)
- `SECRET_KEY`: 密钥（生产环境请修改）
- `DATABASE_HOST`: 数据库主机
- `DATABASE_PORT`: 数据库端口
- `DATABASE_USER`: 数据库用户
- `DATABASE_PASSWORD`: 数据库密码（生产环境请修改）
- `DATABASE_DB`: 数据库名称
- `REDIS_HOST`: Redis主机
- `REDIS_PORT`: Redis端口
- `REDIS_PASSWORD`: Redis密码（生产环境请修改）
- `WEAVIATE_ENDPOINT`: Weaviate地址
- `WEAVIATE_API_KEY`: Weaviate密钥（生产环境请修改）

### 资源配置

每个服务的资源配置在对应的K8s配置文件中：

- **API服务**: 512Mi-2Gi 内存, 250m-1000m CPU
- **Worker服务**: 512Mi-2Gi 内存, 250m-1000m CPU
- **Web服务**: 256Mi-512Mi 内存, 100m-500m CPU
- **PostgreSQL**: 512Mi-2Gi 内存, 250m-1000m CPU
- **Redis**: 256Mi-1Gi 内存, 100m-500m CPU
- **Weaviate**: 512Mi-2Gi 内存, 250m-1000m CPU

## 监控和日志

### 单机部署

```bash
# 查看所有服务状态
docker compose ps

# 查看服务日志
docker compose logs -f

# 查看特定服务日志
docker compose logs -f api
docker compose logs -f worker
docker compose logs -f web

# 查看资源使用
docker stats
```

### Kubernetes部署

```bash
# 查看Pod状态
kubectl get pods -n dify-system

# 查看服务状态
kubectl get svc -n dify-system

# 查看日志
kubectl logs -f deployment/dify-api -n dify-system
kubectl logs -f deployment/dify-worker -n dify-system
kubectl logs -f deployment/dify-web -n dify-system

# 查看资源使用
kubectl top pods -n dify-system
```

## 故障排查

### 常见问题

1. **服务无法启动**
   - 检查日志: `docker compose logs [service_name]`
   - 检查资源使用: `docker stats`

2. **数据库连接失败**
   - 检查数据库状态: `docker compose ps db`
   - 检查数据库日志: `docker compose logs db`

3. **API调用失败**
   - 检查API服务状态: `docker compose ps api`
   - 检查API服务日志: `docker compose logs api`

4. **K8s部署失败**
   - 检查Pod状态: `kubectl get pods -n dify-system`
   - 检查Pod日志: `kubectl logs [pod_name] -n dify-system`
   - 检查事件: `kubectl describe pod [pod_name] -n dify-system`

## 清理环境

### 单机部署

```bash
# Windows
cleanup.bat

# Linux/Mac
chmod +x cleanup.sh
./cleanup.sh
```

### Kubernetes部署

```bash
# 删除所有资源
kubectl delete namespace dify-system

# 删除PVC
kubectl delete pvc -n dify-system --all
```

## 安全建议

1. **修改默认密码**
   - 修改数据库密码
   - 修改Redis密码
   - 修改Weaviate密钥
   - 修改SECRET_KEY

2. **网络隔离**
   - 使用网络策略限制Pod间通信
   - 配置防火墙规则

3. **访问控制**
   - 配置RBAC权限
   - 使用ServiceAccount限制权限

4. **数据加密**
   - 启用TLS加密
   - 加密敏感数据

5. **定期更新**
   - 及时更新镜像版本
   - 定期检查安全漏洞

## 备份和恢复

### 备份数据库

```bash
# 单机部署
docker compose exec db pg_dump -U postgres dify > backup.sql

# Kubernetes部署
kubectl exec -n dify-system [pod_name] -- pg_dump -U postgres dify > backup.sql
```

### 恢复数据库

```bash
# 单机部署
docker compose exec -T db psql -U postgres dify < backup.sql

# Kubernetes部署
kubectl exec -n dify-system -i [pod_name] -- psql -U postgres dify < backup.sql
```

## 性能优化

1. **增加副本数量**
   - 修改K8s配置中的replicas字段
   - 使用HPA自动扩缩容

2. **资源配置**
   - 根据实际负载调整资源限制
   - 使用资源配额限制资源使用

3. **缓存优化**
   - 增加Redis内存
   - 配置适当的缓存策略

4. **数据库优化**
   - 增加PostgreSQL内存
   - 配置连接池
   - 创建适当的索引

## 技术支持

- Dify官方文档: https://docs.dify.ai
- Dify GitHub: https://github.com/langgenius/dify
- 问题反馈: https://github.com/langgenius/dify/issues

## 许可证

本项目遵循Dify项目的开源许可证。

## 更新日志

### v1.0.0 (2025-01-16)
- 初始版本发布
- 支持四个核心镜像构建
- 支持Kubernetes分布式部署
- 支持单机部署测试
- 完整的文档和测试方案