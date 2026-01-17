# Dify 内网离线部署 - 完整指南

## 当前状态

您现在在内网环境，但是缺少以下内容：

### ❌ 缺少的内容

1. **Dify源代码** - `dify/` 目录
2. **Python依赖包** - `offline/packages/python/` 目录
3. **Node.js依赖包** - `offline/packages/node/` 目录
4. **Docker基础镜像** - `offline/packages/docker/` 目录
5. **构建的镜像** - `offline/images/` 目录

### ✅ 已有的内容

- 完整的部署脚本
- 完整的配置文件
- Dockerfile文件
- 文档说明

## 完整部署流程

### 方案一：在外网环境准备（推荐）

**如果您有外网环境，这是最简单的方法：**

#### 阶段一：外网环境准备（有外网）

**步骤1：克隆项目**

```cmd
git clone https://github.com/langgenius/dify.git
```

**步骤2：下载依赖**

```cmd
cd offline\prepare
download-dependencies.bat
```

这将下载：
- Python依赖包（约500MB+）
- Node.js依赖包（约200MB+）
- Docker基础镜像（约2GB+）

**步骤3：构建镜像**

```cmd
cd offline\prepare
build-offline-images.bat
```

**步骤4：导出镜像**

```cmd
cd offline\prepare
export-images.bat
```

**步骤5：打包所有文件**

```cmd
cd offline
tar -czf dify-offline-package.tar.gz packages/ images/ deploy/
```

#### 阶段二：传输到内网环境

将 `dify-offline-package.tar.gz` 传输到内网环境（U盘、内网文件服务器等）

#### 阶段三：内网环境部署（无外网）

**步骤1：解压文件**

```cmd
tar -xzf dify-offline-package.tar.gz
```

**步骤2：导入镜像**

```cmd
cd offline\deploy
import-images-cmd.bat
```

**步骤3：部署服务**

```cmd
cd offline\deploy
deploy-offline-cmd.bat
```

**步骤4：访问服务**

在浏览器中打开: http://localhost

### 方案二：在内网环境手动准备（复杂）

**如果必须在内网环境准备，您需要：**

1. **获取Dify源代码**
   - 从外网下载并传输到内网
   - 或使用内网代理访问GitHub
   - 下载地址: https://github.com/langgenius/dify/archive/refs/heads/main.zip

2. **获取所有依赖包**
   - Python依赖包：需要在外网下载所有.whl文件
   - Node.js依赖包：需要在外网运行npm install
   - Docker基础镜像：需要在外网下载所有Docker镜像

3. **构建镜像**
   - 在内网环境使用Dockerfile构建镜像
   - 需要确保所有依赖都已准备

## 快速检查

运行环境检查脚本：

```cmd
check-environment.bat
```

这将显示：
- Dify源代码是否存在
- 依赖包是否存在
- 构建的镜像是否存在
- Docker环境是否就绪

## 推荐操作

### 如果您有外网环境

**强烈推荐使用方案一**，因为：

1. 自动化程度高
2. 依赖版本一致
3. 出错概率低
4. 时间成本低

### 如果您只有内网环境

**使用方案二**，但需要注意：

1. 需要手动获取所有依赖
2. 版本一致性难以保证
3. 容易出错
4. 时间成本高

## 常见问题

### Q1: 我没有外网环境，怎么办？

A: 您需要：
1. 在有外网的环境中准备所有依赖和镜像
2. 将准备好的文件传输到内网环境
3. 在内网环境进行部署

### Q2: 我可以只传输部分文件吗？

A: 不建议。所有依赖都是相互关联的，缺少任何一个都可能导致部署失败。

### Q3: 如何验证文件完整性？

A: 使用校验和验证：
```cmd
certutil -hashfile file.tar SHA256
```

### Q4: 部署失败怎么办？

A: 
1. 检查环境: `check-environment.bat`
2. 查看日志: `docker compose logs`
3. 检查配置: 确保所有配置正确

## 下一步

### 运行环境检查

```cmd
check-environment.bat
```

### 根据检查结果操作

**如果所有项目都显示 [OK]：**

您可以直接运行部署：
```cmd
cd offline\deploy
import-images-cmd.bat
deploy-offline-cmd.bat
```

**如果有 [缺失] 项目：**

您需要先在外网环境准备所有依赖和镜像，然后传输到内网环境。

## 详细文档

- [OFFLINE_QUICK_START.md](file:///e:/ai-tools-100/dify-docker/OFFLINE_QUICK_START.md) - 快速开始指南
- [OFFLINE_DEPLOYMENT.md](file:///e:/ai-tools-100/dify-docker/OFFLINE_DEPLOYMENT.md) - 详细部署文档
- [WINDOWS_ENCODING_FIX.md](file:///e:/ai-tools-100/dify-docker/WINDOWS_ENCODING_FIX.md) - 编码问题解决方案