# Dify 内网离线部署方案

## 概述

本方案适用于内网环境部署Dify，无需外网连接。所有依赖和镜像都需要提前在有外网的环境中准备，然后传输到内网环境。

## 离线部署流程

### 阶段一：外网环境准备（有外网）

1. 下载Dify源代码
2. 下载所有依赖包
3. 构建Docker镜像
4. 导出镜像文件
5. 打包所有文件

### 阶段二：内网环境部署（无外网）

1. 导入镜像文件
2. 部署服务
3. 验证部署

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
│   └── deploy/                        # 内网部署目录
│       ├── import-images.sh            # 导入镜像脚本
│       ├── import-images.bat           # 导入镜像脚本(Windows)
│       ├── deploy-offline.sh           # 离线部署脚本
│       └── deploy-offline.bat          # 离线部署脚本(Windows)
│
├── Dockerfile.api.offline             # 离线API镜像构建文件
├── Dockerfile.worker.offline          # 离线Worker镜像构建文件
├── Dockerfile.web.offline             # 离线Web镜像构建文件
└── Dockerfile.infra.offline           # 离线Infra镜像构建文件
```

## 详细步骤

### 步骤1：外网环境准备

#### 1.1 下载Dify源代码

```bash
git clone https://github.com/langgenius/dify.git
```

#### 1.2 下载Python依赖

```bash
cd dify/api
pip download -r requirements.txt -d ../offline/packages/python/
```

#### 1.3 下载Node.js依赖

```bash
cd dify/web
npm install
# 将node_modules打包
tar -czf ../../offline/packages/node/node_modules.tar.gz node_modules/
```

#### 1.4 下载Docker基础镜像

```bash
# 下载所有需要的基础镜像
docker pull postgres:15-alpine
docker pull redis:7-alpine
docker pull weaviate/weaviate:latest
docker pull nginx:alpine
docker pull ubuntu/squid:latest
docker pull langgenius/dify-sandbox:latest

# 导出基础镜像
docker save postgres:15-alpine -o offline/packages/docker/postgres.tar
docker save redis:7-alpine -o offline/packages/docker/redis.tar
docker save weaviate/weaviate:latest -o offline/packages/docker/weaviate.tar
docker save nginx:alpine -o offline/packages/docker/nginx.tar
docker save ubuntu/squid:latest -o offline/packages/docker/squid.tar
docker save langgenius/dify-sandbox:latest -o offline/packages/docker/sandbox.tar
```

#### 1.5 构建离线镜像

使用离线Dockerfile构建镜像（详见后续章节）

#### 1.6 导出镜像

```bash
cd offline/images
docker save dify-infra:latest -o dify-infra.tar
docker save dify-api:latest -o dify-api.tar
docker save dify-worker:latest -o dify-worker.tar
docker save dify-web:latest -o dify-web.tar
```

#### 1.7 打包所有文件

```bash
cd offline
tar -czf dify-offline-package.tar.gz packages/ images/ deploy/
```

### 步骤2：传输到内网环境

将 `dify-offline-package.tar.gz` 传输到内网环境

### 步骤3：内网环境部署

#### 3.1 解压文件

```bash
tar -xzf dify-offline-package.tar.gz
```

#### 3.2 导入镜像

```bash
cd offline/deploy
./import-images.sh  # Linux/Mac
# 或
import-images.bat    # Windows
```

#### 3.3 部署服务

```bash
./deploy-offline.sh  # Linux/Mac
# 或
deploy-offline.bat    # Windows
```

## 离线镜像构建说明

### Dockerfile.api.offline

使用本地Python包，不从网络下载：

```dockerfile
FROM uos1050eu2_python3.12.7:latest

WORKDIR /app

COPY offline/packages/python/ /tmp/python-packages/
COPY dify/api/ /app/api/

RUN pip install --no-index --find-links=/tmp/python-packages/ -r /app/api/requirements.txt

EXPOSE 5001

CMD ["flask", "run", "--host", "0.0.0.0", "--port", "5001"]
```

### Dockerfile.worker.offline

```dockerfile
FROM uos1050eu2_python3.12.7:latest

WORKDIR /app

COPY offline/packages/python/ /tmp/python-packages/
COPY dify/api/ /app/api/

RUN pip install --no-index --find-links=/tmp/python-packages/ -r /app/api/requirements.txt

CMD ["celery", "-A", "app.celery", "worker", "--loglevel=info"]
```

### Dockerfile.web.offline

```dockerfile
FROM node:18-alpine

WORKDIR /app

COPY offline/packages/node/node_modules.tar.gz /tmp/
COPY dify/web/ /app/web/

RUN cd /app/web && \
    tar -xzf /tmp/node_modules.tar.gz && \
    npm run build

EXPOSE 3000

CMD ["npm", "run", "start"]
```

### Dockerfile.infra.offline

```dockerfile
FROM uos1050eu2_python3.12.7:latest

LABEL maintainer="dify-docker"
LABEL description="Dify Infrastructure Services - Offline version"

COPY offline/packages/docker/ /tmp/docker-images/

# 导入基础镜像
RUN for image in /tmp/docker-images/*.tar; do \
        docker load -i "$image"; \
    done

# 使用supervisord管理多个服务
COPY offline/supervisord.conf /etc/supervisord.conf

CMD ["supervisord", "-c", "/etc/supervisord.conf"]
```

## 配置文件调整

### docker-compose.offline.yaml

修改为使用本地镜像：

```yaml
version: '3.8'

services:
  db:
    image: postgres:15-alpine
    imagePullPolicy: Never
    # ... 其他配置

  redis:
    image: redis:7-alpine
    imagePullPolicy: Never
    # ... 其他配置

  weaviate:
    image: weaviate/weaviate:latest
    imagePullPolicy: Never
    # ... 其他配置

  api:
    image: dify-api:latest
    imagePullPolicy: Never
    # ... 其他配置

  worker:
    image: dify-worker:latest
    imagePullPolicy: Never
    # ... 其他配置

  web:
    image: dify-web:latest
    imagePullPolicy: Never
    # ... 其他配置
```

## 注意事项

### 1. 镜像传输

- 确保所有镜像文件完整传输
- 验证镜像文件的MD5/SHA256校验和
- 使用可靠的传输方式（U盘、内网文件服务器等）

### 2. 依赖包完整性

- 验证Python依赖包的完整性
- 验证Node.js依赖包的完整性
- 确保所有必需的包都已下载

### 3. 网络配置

- 内网环境可能需要配置DNS
- 确保容器间网络通信正常
- 检查防火墙规则

### 4. 存储空间

- 确保有足够的磁盘空间存储镜像和依赖
- 预留空间用于数据持久化

### 5. 版本一致性

- 确保外网和内网环境的基础镜像版本一致
- 确保依赖包版本一致

## 故障排查

### 镜像导入失败

```bash
# 检查镜像文件完整性
docker load -i dify-api.tar

# 查看导入的镜像
docker images
```

### 依赖包安装失败

```bash
# 检查依赖包是否存在
ls -la offline/packages/python/

# 手动测试安装
pip install --no-index --find-links=/tmp/python-packages/ package-name
```

### 服务启动失败

```bash
# 查看服务日志
docker compose logs [service_name]

# 检查网络连接
docker network ls
docker network inspect dify-network
```

## 优势

1. **完全离线**: 无需外网连接
2. **安全可控**: 避免外网安全风险
3. **稳定可靠**: 不受外网网络影响
4. **快速部署**: 预先准备，快速部署
5. **版本固定**: 使用固定版本，避免版本冲突

## 后续更新

当需要更新Dify版本时：

1. 在外网环境下载新版本
2. 重新构建镜像
3. 导出新的镜像文件
4. 传输到内网环境
5. 滚动更新服务

## 技术支持

- Dify官方文档: https://docs.dify.ai
- Dify GitHub: https://github.com/langgenius/dify
- 问题反馈: https://github.com/langgenius/dify/issues