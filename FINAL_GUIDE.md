# Dify 离线部署 - 最终指南

## 核心问题

**您现在在内网环境（无外网），但缺少所有必要的文件。**

## 当前状态

### ❌ 缺少的内容

1. Dify源代码
2. Python依赖包（约500MB+）
3. Node.js依赖包（约200MB+）
4. Docker基础镜像（约2GB+）
5. 构建的Dify镜像

### ✅ 已有的内容

- 完整的部署脚本
- 完整的配置文件
- Dockerfile文件
- 文档说明

## 唯一可行的方案

### 在外网环境准备

**这是唯一可行的方案，必须在外网环境执行：**

#### 步骤1：在外网机器上准备

```cmd
# 1. 下载Dify源代码
git clone https://github.com/langgenius/dify.git

# 2. 下载所有依赖
cd e:\ai-tools-100\dify-docker\offline\prepare
download-dependencies.bat

# 3. 构建离线镜像
build-offline-images.bat

# 4. 导出镜像
export-images.bat

# 5. 打包所有文件
cd e:\ai-tools-100\dify-docker\offline
tar -czf dify-offline-package.tar.gz packages/ images/ deploy/
```

#### 步骤2：传输到内网环境

将 `dify-offline-package.tar.gz` 传输到内网环境（U盘、移动硬盘、内网文件服务器等）

#### 步骤3：在内网环境部署

```cmd
# 1. 解压文件
cd e:\ai-tools-100\dify-docker
tar -xzf dify-offline-package.tar.gz

# 2. 导入镜像（使用CMD，避免编码问题）
cd offline\deploy
import-images-cmd.bat

# 3. 部署服务（使用CMD，避免编码问题）
deploy-offline-cmd.bat

# 4. 访问服务
# 浏览器打开: http://localhost
```

## PowerShell运行脚本问题

### 问题

```powershell
deploy-offline-cmd.bat
```

错误：`The term 'deploy-offline-cmd.bat' is not recognized`

### 解决方案

#### 方案一：使用 .\ 前缀

```powershell
.\deploy-offline-cmd.bat
```

#### 方案二：切换到CMD（推荐）

```cmd
deploy-offline-cmd.bat
```

## 为什么必须在外网环境准备

### 原因1：下载依赖需要外网

- Python依赖包需要从PyPI下载
- Node.js依赖包需要从npm registry下载
- Docker基础镜像需要从Docker Hub下载

### 原因2：构建镜像需要外网

- Docker构建过程中可能需要下载额外的依赖
- 需要访问GitHub等外部资源

### 原因3：版本一致性

- 在外网环境构建可以确保所有依赖版本一致
- 避免手动下载导致的版本冲突

## 如果只有内网环境

### 需要手动获取的文件

1. **Dify源代码**（约500MB）
   - 从外网下载并传输
   - 或使用内网代理访问GitHub

2. **Python依赖包**（约500MB+）
   - 需要在外网运行 `pip download`
   - 传输所有.whl文件

3. **Node.js依赖包**（约200MB+）
   - 需要在外网运行 `npm install`
   - 传输node_modules目录

4. **Docker基础镜像**（约2GB+）
   - 需要在外网下载并导出
   - 传输所有.tar文件

5. **构建的Dify镜像**
   - 需要在内网环境使用Dockerfile构建
   - 需要确保所有依赖都已准备

### 为什么不推荐

- 非常复杂（需要手动获取约3GB+的文件）
- 容易出错（版本不一致、文件缺失等）
- 耗时极长（手动下载和传输）
- 难以维护（更新困难）

## 快速参考

| 步骤 | 环境 | 命令 | 说明 |
|------|------|------|------|
| 1 | 外网 | `git clone` | 下载源代码 |
| 2 | 外网 | `download-dependencies.bat` | 下载依赖 |
| 3 | 外网 | `build-offline-images.bat` | 构建镜像 |
| 4 | 外网 | `export-images.bat` | 导出镜像 |
| 5 | 外网 | `tar -czf` | 打包文件 |
| 6 | 传输 | - | 传输到内网 |
| 7 | 内网 | `tar -xzf` | 解压文件 |
| 8 | 内网 | `import-images-cmd.bat` | 导入镜像 |
| 9 | 内网 | `deploy-offline-cmd.bat` | 部署服务 |

## 重要提示

1. **必须在外网环境准备**
   - 下载依赖需要外网连接
   - 构建镜像需要Docker Hub访问

2. **使用CMD脚本**
   - 避免PowerShell编码问题
   - 错误提示更清晰

3. **验证文件完整性**
   - 传输后检查文件大小
   - 验证校验和（如果有）

4. **按顺序执行**
   - 不要跳过任何步骤
   - 确保每一步都成功

## 常见问题

### Q1: 我只有内网环境，怎么办？

A: 您需要先在外网环境准备所有依赖和镜像，然后传输到内网环境。

### Q2: 可以部分传输吗？

A: 不建议。所有依赖都是相互关联的，缺少任何一个都可能导致部署失败。

### Q3: 为什么不推荐在内网准备？

A: 
- 非常复杂（需要手动获取约3GB+的文件）
- 容易出错（版本不一致、文件缺失等）
- 耗时极长（手动下载和传输）
- 难以维护（更新困难）

### Q4: PowerShell脚本怎么运行？

A: 
- 使用 `.\` 前缀：`.\script-name.bat`
- 或切换到CMD：`script-name.bat`

## 下一步

### 如果您有外网环境

1. 在外网机器上执行"步骤1"的所有操作
2. 将打包好的文件传输到内网环境
3. 在内网环境执行"步骤3"的所有操作

### 如果您只有内网环境

1. 需要手动获取约3GB+的文件
2. 这非常复杂且容易出错
3. 强烈建议在有外网的环境中准备

## 详细文档

- [SIMPLIFIED_GUIDE.md](file:///e:/ai-tools-100/dify-docker/SIMPLIFIED_GUIDE.md) - 简化指南
- [OFFLINE_COMPLETE_GUIDE.md](file:///e:/ai-tools-100/dify-docker/OFFLINE_COMPLETE_GUIDE.md) - 完整指南
- [WINDOWS_ENCODING_FIX.md](file:///e:/ai-tools-100/dify-docker/WINDOWS_ENCODING_FIX.md) - 编码问题解决

## 总结

**您现在在内网环境，无法直接部署Dify。**

**唯一可行的方案：**
1. 在有外网的环境中准备所有依赖和镜像
2. 将准备好的文件传输到内网环境
3. 在内网环境进行部署

**强烈建议在外网环境准备，因为：**
- 自动化程度高
- 依赖版本一致
- 出错概率低
- 时间成本低