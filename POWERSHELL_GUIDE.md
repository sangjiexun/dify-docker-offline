# PowerShell运行脚本说明

## 问题说明

在PowerShell中，直接运行脚本文件名（如 `deploy-offline.bat`）不会自动在当前目录查找，需要使用 `.\` 前缀。

## 正确的运行方式

### 在PowerShell中运行脚本

```powershell
# 进入目录
cd offline\prepare

# 运行脚本（使用 .\ 前缀）
.\download-dependencies.bat
.\build-offline-images.bat
.\export-images.bat
```

### 在CMD中运行脚本

```cmd
# 进入目录
cd offline\prepare

# 运行脚本（不需要 .\ 前缀）
download-dependencies.bat
build-offline-images.bat
export-images.bat
```

## 推荐使用CMD

对于Windows用户，推荐使用CMD而不是PowerShell来运行这些脚本，因为：

1. CMD对.bat文件的支持更好
2. 不需要 `.\` 前缀
3. 错误提示更清晰

## 如果必须使用PowerShell

如果必须在PowerShell中运行，请确保：

1. 使用 `.\` 前缀：`.\script-name.bat`
2. 或者使用完整路径：`e:\ai-tools-100\dify-docker\offline\prepare\script-name.bat`
3. 或者使用 `&` 操作符：`& .\script-name.bat`

## 示例

### PowerShell运行示例

```powershell
# 外网环境准备
cd e:\ai-tools-100\dify-docker\offline\prepare
.\download-dependencies.bat
.\build-offline-images.bat
.\export-images.bat

# 内网环境部署 - 单机
cd e:\ai-tools-100\dify-docker\offline\deploy
.\import-images.bat
.\deploy-offline.bat

# 内网环境部署 - K8s
cd e:\ai-tools-100\dify-docker\offline\k8s
.\deploy-offline-k8s.bat
```

### CMD运行示例

```cmd
# 外网环境准备
cd e:\ai-tools-100\dify-docker\offline\prepare
download-dependencies.bat
build-offline-images.bat
export-images.bat

# 内网环境部署 - 单机
cd e:\ai-tools-100\dify-docker\offline\deploy
import-images.bat
deploy-offline.bat

# 内网环境部署 - K8s
cd e:\ai-tools-100\dify-docker\offline\k8s
deploy-offline-k8s.bat
```

## 常见错误

### 错误1: The term 'xxx.bat' is not recognized

**原因**: PowerShell不会自动在当前目录查找脚本

**解决**: 使用 `.\xxx.bat` 或切换到CMD

### 错误2: 无法找到指定文件

**原因**: 当前目录不正确

**解决**: 使用 `cd` 命令切换到正确的目录

### 错误3: 执行策略错误

**原因**: PowerShell执行策略限制

**解决**: 
```powershell
# 临时解决（仅当前会话）
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass

# 永久解决（需要管理员权限）
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
```

## 快速参考

| 操作 | CMD | PowerShell |
|------|------|-----------|
| 运行脚本 | `script.bat` | `.\script.bat` |
| 切换目录 | `cd path` | `cd path` |
| 查看目录 | `dir` | `ls` 或 `dir` |
| 清屏 | `cls` | `clear` 或 `cls` |

## 建议

1. **推荐使用CMD**: 对于.bat文件，CMD是更好的选择
2. **使用绝对路径**: 如果目录切换有问题，使用绝对路径
3. **检查执行策略**: 如果遇到执行策略错误，调整PowerShell设置
4. **查看错误信息**: 仔细阅读错误信息，通常会有解决建议