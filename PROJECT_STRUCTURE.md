# Dify 项目结构说明

## 项目概述

本项目提供了完整的Dify AI应用开发平台部署方案，包括镜像构建、Kubernetes分布式部署和单机部署测试。

## 完整目录结构

```
e:\ai-tools-100\dify-docker\
│
├── README.md                          # 项目说明文档
├── DEPLOYMENT.md                      # 详细部署文档
├── TEST_PLAN.md                       # 测试方案文档
├── PROJECT_STRUCTURE.md               # 本文件 - 项目结构说明
│
├── Dockerfile.api                     # API服务Docker镜像构建文件
├── Dockerfile.worker                  # Worker服务Docker镜像构建文件
├── Dockerfile.web                     # Web服务Docker镜像构建文件
├── Dockerfile.infra                   # 基础设施Docker镜像构建文件
│
├── build-images.sh                    # Linux/Mac镜像构建脚本
├── build-images.bat                   # Windows镜像构建脚本
├── deploy-guide.sh                    # Linux/Mac完整部署指南
├── deploy-guide.bat                   # Windows完整部署指南
│
├── docker-compose.yaml                # 单机部署配置文件
├── nginx.conf                         # Nginx反向代理配置
├── squid.conf                         # Squid代理配置
│
├── deploy-standalone.sh               # Linux/Mac单机部署脚本
├── deploy-standalone.bat              # Windows单机部署脚本
├── cleanup.sh                         # Linux/Mac环境清理脚本
├── cleanup.bat                        # Windows环境清理脚本
│
├── k8s/                               # Kubernetes部署配置目录
│   ├── 00-namespace.yaml              # 命名空间配置
│   ├── 01-configmap-secret.yaml       # ConfigMap和Secret配置
│   ├── 02-postgres.yaml               # PostgreSQL数据库配置
│   ├── 03-redis.yaml                  # Redis缓存配置
│   ├── 04-weaviate.yaml               # Weaviate向量数据库配置
│   ├── 05-ssrf-proxy.yaml             # SSRF代理配置
│   ├── 06-sandbox.yaml                # Sandbox代码执行环境配置
│   ├── 07-api.yaml                    # API服务配置
│   ├── 08-worker.yaml                 # Worker服务配置
│   ├── 09-web.yaml                    # Web服务配置
│   ├── 10-nginx.yaml                  # Nginx反向代理配置
│   ├── deploy.sh                      # Linux/Mac K8s部署脚本
│   └── deploy.bat                     # Windows K8s部署脚本
│
├── images/                            # Docker镜像存储目录（构建后生成）
│   ├── dify-infra.tar                 # 基础设施镜像
│   ├── dify-api.tar                   # API服务镜像
│   ├── dify-worker.tar                # Worker服务镜像
│   └── dify-web.tar                   # Web服务镜像
│
├── dify/                              # Dify源代码目录（git clone后生成）
│   ├── api/                           # API服务源代码
│   ├── web/                           # Web前端源代码
│   ├── docker/                        # Docker相关配置
│   └── ...                            # 其他源代码文件
│
└── uos1050eu2_python3.12.7.tar        # 基础Python镜像文件
    └── uos1050eu2_python3.12.7.tar.zip
```

## 核心文件说明

### 1. Docker镜像构建文件

#### Dockerfile.api
构建Dify API服务镜像，包含：
- Python 3.12运行环境
- Flask应用框架
- API服务依赖包
- 端口: 5001

#### Dockerfile.worker
构建Dify Worker服务镜像，包含：
- Python 3.12运行环境
- Celery任务队列
- Worker服务依赖包
- 后台任务处理能力

#### Dockerfile.web
构建Dify Web前端镜像，包含：
- Node.js运行环境
- React前端框架
- Web界面静态资源
- 端口: 3000

#### Dockerfile.infra
构建基础设施镜像，包含：
- PostgreSQL数据库
- Redis缓存
- Weaviate向量数据库
- Nginx反向代理
- SSRF代理
- Sandbox代码执行环境

### 2. 部署脚本

#### build-images.sh / build-images.bat
自动化构建所有Dify镜像的脚本，包括：
- 加载基础镜像
- 构建四个核心镜像
- 保存镜像到本地

#### deploy-standalone.sh / deploy-standalone.bat
单机部署脚本，包括：
- 加载所有镜像
- 启动Docker Compose服务
- 验证服务状态

#### deploy-guide.sh / deploy-guide.bat
完整部署指南脚本，包括：
- 环境检查
- 镜像构建
- 部署方式选择
- 自动化部署

#### cleanup.sh / cleanup.bat
环境清理脚本，包括：
- 停止所有服务
- 删除容器和镜像
- 清理卷和网络

### 3. 配置文件

#### docker-compose.yaml
Docker Compose配置文件，定义：
- 所有服务容器
- 服务依赖关系
- 网络和卷配置
- 环境变量

#### nginx.conf
Nginx配置文件，定义：
- 反向代理规则
- 负载均衡配置
- 静态资源服务

#### squid.conf
Squid代理配置文件，定义：
- HTTP代理规则
- 访问控制列表
- 安全策略

### 4. Kubernetes配置文件

#### 00-namespace.yaml
创建dify-system命名空间

#### 01-configmap-secret.yaml
配置环境变量和密钥

#### 02-postgres.yaml
PostgreSQL数据库部署配置

#### 03-redis.yaml
Redis缓存部署配置

#### 04-weaviate.yaml
Weaviate向量数据库部署配置

#### 05-ssrf-proxy.yaml
SSRF代理部署配置

#### 06-sandbox.yaml
Sandbox代码执行环境部署配置

#### 07-api.yaml
API服务部署配置（2个副本）

#### 08-worker.yaml
Worker服务部署配置（2个副本）

#### 09-web.yaml
Web服务部署配置（2个副本）

#### 10-nginx.yaml
Nginx反向代理部署配置

### 5. 文档文件

#### README.md
项目概述和快速开始指南

#### DEPLOYMENT.md
详细的部署文档，包括：
- 部署方式说明
- 配置说明
- 监控和日志
- 故障排查
- 安全建议
- 备份和恢复

#### TEST_PLAN.md
测试方案文档，包括：
- 测试环境要求
- 测试步骤
- 功能测试
- 性能测试
- 故障排查
- 测试报告模板

#### PROJECT_STRUCTURE.md
本文件，详细说明项目结构

## 部署流程

### 单机部署流程

1. **环境准备**
   - 安装Docker和Docker Compose
   - 准备基础镜像文件

2. **构建镜像**
   ```bash
   build-images.bat  # Windows
   ./build-images.sh  # Linux/Mac
   ```

3. **部署服务**
   ```bash
   deploy-standalone.bat  # Windows
   ./deploy-standalone.sh  # Linux/Mac
   ```

4. **访问服务**
   - 浏览器访问: http://localhost

### Kubernetes部署流程

1. **环境准备**
   - 安装Docker和Docker Compose
   - 安装kubectl
   - 准备Kubernetes集群
   - 准备基础镜像文件

2. **构建镜像**
   ```bash
   build-images.bat  # Windows
   ./build-images.sh  # Linux/Mac
   ```

3. **分发镜像**
   - 将镜像保存为tar文件
   - 在每个K8s节点加载镜像

4. **部署服务**
   ```bash
   cd k8s
   deploy.bat  # Windows
   ./deploy.sh  # Linux/Mac
   ```

5. **访问服务**
   - 使用端口转发: `kubectl port-forward svc/dify-nginx 8080:80 -n dify-system`
   - 浏览器访问: http://localhost:8080

## 服务架构

### 单机部署架构

```
┌─────────────────────────────────────────┐
│           Nginx (Port 80)               │
│         反向代理和负载均衡               │
└─────────────────┬───────────────────────┘
                  │
        ┌─────────┴─────────┐
        │                   │
┌───────▼───────┐   ┌───────▼───────┐
│  Web (3000)   │   │  API (5001)   │
│  前端界面     │   │  API服务      │
└───────────────┘   └───────┬───────┘
                           │
              ┌────────────┼────────────┐
              │            │            │
    ┌─────────▼───┐  ┌────▼────┐  ┌───▼────────┐
    │ PostgreSQL  │  │ Redis   │  │ Weaviate   │
    │   数据库    │  │  缓存   │  │  向量数据库 │
    └─────────────┘  └─────────┘  └────────────┘
```

### Kubernetes部署架构

```
┌─────────────────────────────────────────────────┐
│              Kubernetes Cluster                 │
│                                                 │
│  ┌───────────────────────────────────────────┐ │
│  │  dify-system Namespace                    │ │
│  │                                           │ │
│  │  ┌─────────────────────────────────────┐  │ │
│  │  │  Nginx Deployment (1 replica)      │  │ │
│  │  │  ┌─────────────────────────────┐    │  │ │
│  │  │  │  Nginx Pod                │    │  │ │
│  │  │  └─────────────────────────────┘    │  │ │
│  │  └─────────────────────────────────────┘  │ │
│  │                                           │ │
│  │  ┌─────────────────────────────────────┐  │ │
│  │  │  API Deployment (2 replicas)       │  │ │
│  │  │  ┌─────────┐  ┌─────────┐        │  │ │
│  │  │  │ API Pod │  │ API Pod │        │  │ │
│  │  │  └─────────┘  └─────────┘        │  │ │
│  │  └─────────────────────────────────────┘  │ │
│  │                                           │ │
│  │  ┌─────────────────────────────────────┐  │ │
│  │  │  Worker Deployment (2 replicas)     │  │ │
│  │  │  ┌─────────┐  ┌─────────┐        │  │ │
│  │  │  │Worker   │  │Worker   │        │  │ │
│  │  │  │  Pod    │  │  Pod    │        │  │ │
│  │  │  └─────────┘  └─────────┘        │  │ │
│  │  └─────────────────────────────────────┘  │ │
│  │                                           │ │
│  │  ┌─────────────────────────────────────┐  │ │
│  │  │  Web Deployment (2 replicas)       │  │ │
│  │  │  ┌─────────┐  ┌─────────┐        │  │ │
│  │  │  │ Web Pod │  │ Web Pod │        │  │ │
│  │  │  └─────────┘  └─────────┘        │  │ │
│  │  └─────────────────────────────────────┘  │ │
│  │                                           │ │
│  │  ┌─────────────────────────────────────┐  │ │
│  │  │  StatefulSets                       │  │ │
│  │  │  ┌─────────┐  ┌─────────┐        │  │ │
│  │  │  │Postgres │  │ Redis   │        │  │ │
│  │  │  │   Pod   │  │   Pod   │        │  │ │
│  │  │  └─────────┘  └─────────┘        │  │ │
│  │  │  ┌─────────┐  ┌─────────┐        │  │ │
│  │  │  │Weaviate │  │Sandbox  │        │  │ │
│  │  │  │   Pod   │  │   Pod   │        │  │ │
│  │  │  └─────────┘  └─────────┘        │  │ │
│  │  └─────────────────────────────────────┘  │ │
│  └───────────────────────────────────────────┘ │
└─────────────────────────────────────────────────┘
```

## 端口映射

### 单机部署

| 服务 | 内部端口 | 外部端口 | 说明 |
|------|---------|---------|------|
| Nginx | 80 | 80 | Web入口 |
| API | 5001 | - | API服务 |
| Web | 3000 | - | 前端界面 |
| PostgreSQL | 5432 | - | 数据库 |
| Redis | 6379 | - | 缓存 |
| Weaviate | 8080 | - | 向量数据库 |
| SSRF Proxy | 3128 | - | 代理服务 |
| Sandbox | 8194 | - | 代码执行 |

### Kubernetes部署

| 服务 | 内部端口 | 服务端口 | 说明 |
|------|---------|---------|------|
| Nginx | 80 | 80 | LoadBalancer |
| API | 5001 | 5001 | ClusterIP |
| Worker | 5001 | 5001 | ClusterIP |
| Web | 3000 | 3000 | ClusterIP |
| PostgreSQL | 5432 | 5432 | ClusterIP |
| Redis | 6379 | 6379 | ClusterIP |
| Weaviate | 8080 | 8080 | ClusterIP |
| SSRF Proxy | 3128 | 3128 | ClusterIP |
| Sandbox | 8194 | 8194 | ClusterIP |

## 数据持久化

### 单机部署

使用Docker Volumes进行数据持久化：
- postgres_data: PostgreSQL数据
- redis_data: Redis数据
- weaviate_data: Weaviate数据

### Kubernetes部署

使用PersistentVolumeClaims进行数据持久化：
- postgres-data: 10Gi
- redis-data: 5Gi
- weaviate-data: 20Gi

## 网络配置

### 单机部署

使用Docker网络：
- 网络名称: dify-network
- 网络类型: bridge
- 服务发现: 内部DNS

### Kubernetes部署

使用Kubernetes网络：
- 网络类型: Cluster Network
- 服务发现: Kubernetes Service DNS
- 网络策略: 可选配置

## 安全配置

### 认证和授权

- 数据库密码: difyai123456（生产环境请修改）
- Redis密码: difyai123456（生产环境请修改）
- Weaviate密钥: WVE5hcAmLtbN5uUUEp7NBuV4T（生产环境请修改）
- SECRET_KEY: sk-9f73s3ljTXVcMT3Blb3ljTqtsKiGHXQcR7Q2XZ9kqVY5T8b（生产环境请修改）

### 网络安全

- SSRF代理限制外部访问
- Nginx配置安全头
- Kubernetes网络策略（可选）

## 监控和日志

### 单机部署

- 日志: Docker logs
- 监控: Docker stats
- 健康检查: Docker healthcheck

### Kubernetes部署

- 日志: kubectl logs
- 监控: kubectl top
- 健康检查: Kubernetes probes

## 扩展和升级

### 水平扩展

- 单机部署: 修改docker-compose.yaml中的replicas
- Kubernetes部署: 修改Deployment中的replicas

### 垂直扩展

- 单机部署: 修改docker-compose.yaml中的资源限制
- Kubernetes部署: 修改Deployment中的资源请求和限制

### 版本升级

1. 拉取最新代码
2. 重新构建镜像
3. 滚动更新服务
4. 验证升级结果

## 故障恢复

### 备份策略

- 定期备份数据库
- 备份配置文件
- 备份镜像文件

### 恢复策略

- 从备份恢复数据库
- 重新部署服务
- 验证数据完整性

## 常见问题

### 镜像构建失败

检查：
- 基础镜像是否存在
- Dockerfile语法是否正确
- 网络连接是否正常

### 服务启动失败

检查：
- 端口是否被占用
- 资源是否充足
- 配置是否正确

### 性能问题

检查：
- 资源使用情况
- 日志中的错误
- 网络延迟

## 技术支持

- Dify官方文档: https://docs.dify.ai
- Dify GitHub: https://github.com/langgenius/dify
- 问题反馈: https://github.com/langgenius/dify/issues