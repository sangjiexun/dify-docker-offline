# Windows编码问题解决方案

## 问题描述

在Windows PowerShell中运行脚本时，中文显示为乱码，如：
- "Dify 离线部署" 显示为 "Dify 绂荤嚎閮ㄧ讲"
- `'ho' 不是内部或外部命令（实际是 `echo` 命令）

## 原因

PowerShell的默认输出编码（通常是GBK）与UTF-8编码的脚本文件不兼容，导致中文字符显示错误。

## 解决方案

### 方案一：使用CMD（最简单，推荐）

直接使用CMD运行脚本，完全避免编码问题：

```cmd
# 导入镜像
cd e:\ai-tools-100\dify-docker\offline\deploy
import-images-cmd.bat

# 部署服务
deploy-offline-cmd.bat
```

### 方案二：设置PowerShell编码

在运行脚本前设置正确的编码：

```powershell
# 设置输出编码为UTF-8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
chcp 65001

# 然后运行脚本
cd e:\ai-tools-100\dify-docker\offline\deploy
.\deploy-offline.bat
```

### 方案三：使用PowerShell 7+的UTF-8模式

```powershell
# 使用UTF-8模式启动PowerShell
pwsh -NoProfile -Command "[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; cd e:\ai-tools-100\dify-docker\offline\deploy; .\deploy-offline.bat"
```

### 方案四：修改PowerShell配置文件

永久解决编码问题：

```powershell
# 查看当前配置文件位置
echo $PROFILE

# 编辑配置文件，添加以下内容：
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
```

## 推荐操作

### 使用CMD脚本（已提供）

我已创建了两个CMD版本的脚本，避免编码问题：

1. **import-images-cmd.bat** - 导入镜像（CMD版本）
2. **deploy-offline-cmd.bat** - 部署服务（CMD版本）

### 完整部署流程（使用CMD）

```cmd
# 1. 导入镜像
cd e:\ai-tools-100\dify-docker\offline\deploy
import-images-cmd.bat

# 2. 部署服务
deploy-offline-cmd.bat

# 3. 访问服务
# 浏览器打开: http://localhost
```

## 脚本对比

| 脚本 | 版本 | 编码问题 | 推荐度 |
|------|------|----------|---------|
| import-images.bat | PowerShell | 有 | ⭐⭐ |
| import-images-cmd.bat | CMD | 无 | ⭐⭐⭐⭐⭐⭐ |
| deploy-offline.bat | PowerShell | 有 | ⭐⭐ |
| deploy-offline-cmd.bat | CMD | 无 | ⭐⭐⭐⭐⭐⭐ |

## 快速参考

| 操作 | CMD | PowerShell |
|------|------|-----------|
| 运行脚本 | `script.bat` | `.\script.bat` |
| 设置编码 | `chcp 65001` | `[Console]::OutputEncoding = [System.Text.Encoding]::UTF8` |
| 查看目录 | `dir` | `ls` 或 `dir` |
| 清屏 | `cls` | `clear` 或 `cls` |

## 常见问题

### Q1: CMD脚本找不到

A: 确保在正确的目录下，使用完整路径或先cd到目标目录

### Q2: PowerShell仍然有乱码

A: 尝试使用CMD脚本，或者设置PowerShell编码后再运行

### Q3: 如何永久解决编码问题

A: 修改PowerShell配置文件，添加UTF-8编码设置

## 建议

1. **推荐使用CMD脚本**: 完全避免编码问题
2. **使用绝对路径**: 如果目录切换有问题，使用绝对路径
3. **检查执行策略**: 如果遇到执行策略错误，调整设置
4. **查看错误信息**: 仔细阅读错误信息，通常会有解决建议

## 文件位置

- `offline\deploy\import-images-cmd.bat` - CMD版本的镜像导入脚本
- `offline\deploy\deploy-offline-cmd.bat` - CMD版本的部署脚本