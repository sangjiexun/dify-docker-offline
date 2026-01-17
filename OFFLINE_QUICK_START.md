# Dify 内网离线部署快速指南

## 概述

本指南帮助您在内网环境（无外网）中部署Dify。所有依赖和镜像都需要提前在有外网的环境中准备，然后传输到内网环境。

## 部署流程

### 阶段一：外网环境准备（有外网）

#### 1. 下载Dify源代码

```bash
git clone https://github.com/langgenius/dify.git
```

#### 2. 下载所有依赖

**CMD (推荐)**:
```cmd
cd offline\prepare
download-dependencies.bat
```

**PowerShell**:
```powershell
cd offline\prepare
.\download-dependencies.bat
```

Linux/Mac:
```bash
cd offline/prepare
chmod +x download-dependencies.sh
./download-dependencies.sh
```

#### 3. 构建离线镜像

**CMD (推荐)**:
```cmd
cd offline\prepare
build-offline-images.bat
```

**PowerShell**:
```powershell
cd offline\prepare
.\build-offline-images.bat
```

Linux/Mac:
```bash
cd offline/prepare
chmod +x build-offline-images.sh
./build-offline-images.sh
```

#### 4. 导出镜像

**CMD (推荐)**:
```cmd
cd offline\prepare
export-images.bat
```

**PowerShell**:
```powershell
cd offline\prepare
.\export-images.bat
```

Linux/Mac:
```bash
cd offline/prepare
chmod +x export-images.sh
./export-images.sh
```

#### 5. 打包所有文件

```bash
cd offline
tar -czf dify-offline-package.tar.gz packages/ images/ deploy/
```

### 阶段二：传输到内网环境

将 `dify-offline-package.tar.gz` 传输到内网环境（U盘、内网文件服务器等）

### 阶段三：内网环境部署（无外网）

#### 1. 解压文件

```bash
tar -xzf dify-offline-package.tar.gz
```

#### 2. 导入镜像

**CMD (推荐，避免编码问题)**:
```cmd
cd offline\deploy
import-images-cmd.bat
```

**PowerShell**:
```powershell
cd offline\deploy
.\import-images.bat
```

Linux/Mac:
```bash
cd offline/deploy
chmod +x import-images.sh
./import-images.sh
```

#### 3. 部署服务

##### 方式一：单机部署（Docker Compose）

**CMD (推荐，避免编码问题)**:
```cmd
cd offline\deploy
deploy-offline-cmd.bat
```

**PowerShell**:
```powershell
cd offline\deploy
.\deploy-offline.bat
```

Linux/Mac:
```bash
cd offline/deploy
chmod +x deploy-offline.sh
./deploy-offline.sh
```

访问: http://localhost

##### 方式二：Kubernetes分布式部署

**CMD (推荐，避免编码问题)**:
```cmd
cd offline\k8s
deploy-offline-k8s.bat
```

**PowerShell**:
```powershell
cd offline\k8s
.\deploy-offline-k8s.bat
```

Linux/Mac:
```bash
cd offline/k8s
chmod +x deploy-offline-k8s.sh
./deploy-offline-k8s.sh
```

使用端口转发访问:
```bash
kubectl port-forward svc/dify-nginx 8080:80 -n dify-system
```

访问: http://localhost:8080

## 目录结构

```
e:\ai-tools-100\dify-docker\
├── offline/                          # 离线部署专用目录
│   ├── prepare/                       # 外网环境准备目录
│   │   ├── download-dependencies.sh     # 下载依赖脚本
│   │   ├── download-dependencies.bat    # 下载依赖脚本(Windows)
│   │   ├── build-offline-images.sh     # 离线镜像构建脚本
│   │   ├── build-offline-images.bat    # 离线镜像构建脚本(Windows)
│   │   ├── export-images.sh           # 导出镜像脚本
│   │   └── export-images.bat          # 导出镜像脚本(Windows)
│   │
│   ├── packages/                      # 依赖包存储目录
│   │   ├── python/                    # Python依赖包
│   │   ├── node/                     # Node.js依赖包
│   │   └── docker/                   # Docker基础镜像
│   │
│   ├── images/                        # 离线镜像目录
│   │   ├── dify-infra.tar
│   │   ├── dify-api.tar
│   │   ├── dify-worker.tar
│   │   └── dify-web.tar
│   │
│   ├── deploy/                        # 内网部署目录
│   │   ├── import-images.sh            # 导入镜像脚本
│   │   ├── import-images.bat           # 导入镜像脚本(Windows)
│   │   ├── deploy-offline.sh           # 离线部署脚本
│   │   ├── deploy-offline.bat          # 离线部署脚本(Windows)
│   │   └── docker-compose.offline.yaml # 离线部署配置
│   │
│   └── k8s/                         # K8s离线部署配置目录
│       ├── 00-namespace.yaml
│       ├── 01-configmap-secret.yaml
│       ├── 02-postgres.yaml
│       ├── 03-redis.yaml
│       ├── 04-weaviate.yaml
│       ├── 05-ssrf-proxy.yaml
│       ├── 06-sandbox.yaml
│       ├── 07-api.yaml
│       ├── 08-worker.yaml
│       ├── 09-web.yaml
│       ├── 10-nginx.yaml
│       ├── deploy-offline-k8s.sh
│       └── deploy-offline-k8s.bat
│
├── Dockerfile.api.offline             # 离线API镜像构建文件
├── Dockerfile.worker.offline          # 离线Worker镜像构建文件
├── Dockerfile.web.offline             # 离线Web镜像构建文件
└── Dockerfile.infra.offline           # 离线Infra镜像构建文件
```

## 关键特性

### 1. 完全离线
- 无需外网连接
- 所有依赖本地化
- 避免网络依赖

### 2. 安全可控
- 避免外网安全风险
- 完全内网隔离
- 数据不出内网

### 3. 稳定可靠
- 不受外网网络影响
- 版本固定
- 依赖版本可控

### 4. 快速部署
- 预先准备
- 一键部署
- 快速恢复

## 常见问题

### Q1: 镜像导入失败

A: 检查镜像文件完整性，验证MD5/SHA256校验和

### Q2: 依赖包安装失败

A: 确保所有必需的依赖包都已下载，检查依赖包版本

### Q3: 服务启动失败

A: 查看服务日志，检查配置是否正确，确保端口未被占用

### Q4: K8s部署失败

A: 检查K8s集群状态，确保所有节点都已导入镜像

## 注意事项

1. **存储空间**: 确保有足够的磁盘空间（至少20GB）
2. **镜像完整性**: 传输镜像文件后验证校验和
3. **版本一致性**: 确保外网和内网环境的基础镜像版本一致
4. **网络配置**: 内网环境可能需要配置DNS
5. **防火墙规则**: 确保容器间网络通信正常

## 安全建议

1. **修改默认密码**: 生产环境请修改所有默认密码和密钥
2. **网络隔离**: 使用网络策略限制Pod间通信
3. **访问控制**: 配置RBAC权限
4. **数据加密**: 启用TLS加密，加密敏感数据

## 技术支持

- Dify官方文档: https://docs.dify.ai
- Dify GitHub: https://github.com/langgenius/dify
- 问题反馈: https://github.com/langgenius/dify/issues

## 详细文档

- [OFFLINE_DEPLOYMENT.md](file:///e:/ai-tools-100/dify-docker/OFFLINE_DEPLOYMENT.md) - 详细离线部署文档
- [DEPLOYMENT.md](file:///e:/ai-tools-100/dify-docker/DEPLOYMENT.md) - 通用部署文档
- [TEST_PLAN.md](file:///e:/ai-tools-100/dify-docker/TEST_PLAN.md) - 测试方案