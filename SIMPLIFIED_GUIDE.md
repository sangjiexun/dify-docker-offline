# Dify 离线部署 - 简化指南

## 重要提示

**您现在在内网环境（无外网），无法直接运行下载脚本！**

## 完整流程

### 第一步：在外网环境准备（必须有外网）

**在有外网的机器上执行以下操作：**

#### 1.1 下载Dify源代码

```cmd
git clone https://github.com/langgenius/dify.git
```

#### 1.2 下载所有依赖

```cmd
cd e:\ai-tools-100\dify-docker\offline\prepare
download-dependencies.bat
```

这将下载：
- Python依赖包（约500MB+）
- Node.js依赖包（约200MB+）
- Docker基础镜像（约2GB+）

#### 1.3 构建离线镜像

```cmd
cd e:\ai-tools-100\dify-docker\offline\prepare
build-offline-images.bat
```

#### 1.4 导出镜像

```cmd
cd e:\ai-tools-100\dify-docker\offline\prepare
export-images.bat
```

#### 1.5 打包所有文件

```cmd
cd e:\ai-tools-100\dify-docker\offline
tar -czf dify-offline-package.tar.gz packages/ images/ deploy/
```

### 第二步：传输到内网环境

将 `dify-offline-package.tar.gz` 传输到内网环境（U盘、移动硬盘、内网文件服务器等）

### 第三步：在内网环境部署（无外网）

**在内网环境中执行以下操作：**

#### 3.1 解压文件

```cmd
cd e:\ai-tools-100\dify-docker
tar -xzf dify-offline-package.tar.gz
```

#### 3.2 导入镜像

```cmd
cd e:\ai-tools-100\dify-docker\offline\deploy
import-images-cmd.bat
```

#### 3.3 部署服务

```cmd
cd e:\ai-tools-100\dify-docker\offline\deploy
deploy-offline-cmd.bat
```

#### 3.4 访问服务

在浏览器中打开: http://localhost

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

## 常见错误

### 错误1：在内网环境运行下载脚本

**错误信息**：`The term 'download-dependencies.bat' is not recognized`

**原因**：在内网环境无法下载依赖

**解决**：必须先在外网环境准备所有依赖

### 错误2：目录路径错误

**错误信息**：`'deploy\offline\prepare' because it does not exist`

**原因**：当前目录不对

**解决**：使用完整路径或先切换到正确目录

```cmd
# 使用完整路径
e:\ai-tools-100\dify-docker\offline\prepare\download-dependencies.bat

# 或先切换目录
cd e:\ai-tools-100\dify-docker\offline\prepare
download-dependencies.bat
```

### 错误3：镜像不存在

**错误信息**：`错误: 镜像 dify-infra:latest 不存在`

**原因**：还没有构建镜像

**解决**：必须先在外网环境构建镜像

## 检查环境状态

运行环境检查：

```cmd
check-environment.bat
```

这将显示：
- Dify源代码是否存在
- 依赖包是否存在
- 构建的镜像是否存在
- Docker环境是否就绪

## 重要提示

1. **必须在外网环境准备**
   - 下载依赖需要外网连接
   - 构建镜像需要Docker Hub访问

2. **使用CMD脚本**
   - 避免PowerShell编码问题
   - 错误提示更清晰

3. **验证文件完整性**
   - 传输后检查校验和
   - 确保所有文件都完整

4. **按顺序执行**
   - 不要跳过任何步骤
   - 确保每一步都成功

## 下一步

### 如果您有外网环境

1. 在外网机器上执行"第一步"的所有操作
2. 将打包好的文件传输到内网环境
3. 在内网环境执行"第三步"的所有操作

### 如果您只有内网环境

1. 需要手动获取所有依赖和镜像
2. 这非常复杂且容易出错
3. 强烈建议在有外网的环境中准备

## 详细文档

- [OFFLINE_COMPLETE_GUIDE.md](file:///e:/ai-tools-100/dify-docker/OFFLINE_COMPLETE_GUIDE.md) - 完整指南
- [WINDOWS_ENCODING_FIX.md](file:///e:/ai-tools-100/dify-docker/WINDOWS_ENCODING_FIX.md) - 编码问题解决
- [check-environment.bat](file:///e:/ai-tools-100/dify-docker/check-environment.bat) - 环境检查脚本